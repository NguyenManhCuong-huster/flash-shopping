import { query, withTx } from '../../db/pool.js';
import { result } from '../../common/errors.js';
import { ensure, maybeJson, optionalNote, toId } from '../../common/validate.js';
import { requireMember } from '../../common/permissions.js';
import { audit } from '../../common/audit.js';
import { compareWithStock, loadFridgeStock } from '../recipe/ingredients.js';
import { evaluateMany, getProfile, listProfiles, skillInstructions, verdictRank } from './diet.skill.js';

const MAX_PROFILES = 6;
const profileBrief = (p) => ({ code: p.code, name: p.name, kind: p.kind, summary: p.summary });

/** Chuỗi "a,b" hoặc mảng mã -> danh sách profile; mã lạ => 00605. */
function parseCodes(raw) {
  const list = Array.isArray(raw) ? raw : typeof raw === 'string' ? raw.split(',') : [];
  const codes = [...new Set(list.map((c) => String(c).trim()).filter(Boolean))];
  ensure(codes.length <= MAX_PROFILES, '00605');
  const profiles = codes.map(getProfile);
  ensure(profiles.every(Boolean), '00605', { invalid: codes.filter((c) => !getProfile(c)) });
  return profiles;
}

// ===================== Danh mục chế độ ăn (skill) =====================

/** GET diet/profiles */
export async function listDietProfiles() {
  return result('00600', { profiles: listProfiles().map(profileBrief), instructions: skillInstructions() });
}

/** GET diet/profiles/:code - chỉ số + hướng dẫn chi tiết (markdown). */
export async function getDietProfile(code) {
  const p = getProfile(String(code ?? ''));
  ensure(p, '00602');
  return result('00601', { profile: { ...profileBrief(p), indicators: p.indicators, guideline: p.guideline } });
}

// ===================== Chế độ ăn của người dùng =====================

const dietRow = async (userId) => (await query('SELECT profiles, note, updated_at FROM user_diets WHERE user_id = $1', [userId])).rows[0];

/** GET diet/me */
export async function getMyDiet(ctx) {
  const row = await dietRow(ctx.userId);
  return result('00608', { profiles: row?.profiles ?? [], note: row?.note ?? null, updatedAt: row?.updated_at ?? null });
}

/** PUT diet/me {profiles: [code], note?} - mỗi người tự khai báo (dữ liệu sức khỏe: AI không ghi được). */
export async function setMyDiet(ctx, body = {}) {
  const profiles = parseCodes(maybeJson(body.profiles) ?? []).map((p) => p.code);
  const note = optionalNote(body.note, 500);
  ensure(note.ok, '00607');
  await withTx(async (db) => {
    await db.query(
      `INSERT INTO user_diets (user_id, profiles, note, updated_at) VALUES ($1, $2, $3, now())
       ON CONFLICT (user_id) DO UPDATE SET profiles = EXCLUDED.profiles, note = EXCLUDED.note, updated_at = now()`,
      [ctx.userId, profiles, note.value],
    );
    // Không ghi chi tiết bệnh vào nhật ký (dữ liệu nhạy cảm)
    await audit(db, ctx, 'diet.update', 'user', ctx.userId, { count: profiles.length });
  });
  return result('00604', { profiles, note: note.value });
}

/** GET diet/family - chế độ ăn của các thành viên trong nhóm. */
export async function listFamilyDiets(ctx) {
  const groupId = requireMember(ctx, '00096');
  const { rows } = await query(
    `SELECT u.id, u.name, u.username, gm.role, coalesce(d.profiles, '{}') AS profiles, d.note
       FROM group_members gm
       JOIN users u ON u.id = gm.user_id
       LEFT JOIN user_diets d ON d.user_id = u.id
      WHERE gm.group_id = $1
      ORDER BY gm.role, u.name`,
    [groupId],
  );
  const members = rows.map((r) => ({
    userId: r.id, name: r.name, username: r.username, role: r.role,
    profiles: r.profiles.filter((c) => getProfile(c)).map((c) => ({ code: c, name: getProfile(c).name })),
    note: r.note,
  }));
  const inUse = [...new Set(members.flatMap((m) => m.profiles.map((p) => p.code)))];
  return result('00603', { members, profilesInUse: inUse });
}

// ===================== Đánh giá công thức =====================

async function loadRecipesForDiet(groupId, recipeId) {
  const recipes = (await query(
    `SELECT id, name, description FROM recipes WHERE group_id = $1 AND ($2::bigint IS NULL OR id = $2) ORDER BY updated_at DESC LIMIT 200`,
    [groupId, recipeId ?? null],
  )).rows;
  const ids = recipes.map((r) => r.id);
  if (!ids.length) return [];
  const [ings, steps] = await Promise.all([
    query(
      `SELECT ri.recipe_id, f.id AS food_id, f.name AS food_name, c.name AS category_name, un.name AS unit_name, ri.quantity
         FROM recipe_ingredients ri
         JOIN foods f ON f.id = ri.food_id
         JOIN categories c ON c.id = f.category_id
         JOIN units un ON un.id = f.unit_id
        WHERE ri.recipe_id = ANY($1::bigint[])`,
      [ids],
    ),
    query('SELECT recipe_id, title, description FROM recipe_steps WHERE recipe_id = ANY($1::bigint[]) ORDER BY step_number', [ids]),
  ]);
  const byId = new Map(recipes.map((r) => [r.id, { ...r, ingredients: [], steps: [] }]));
  for (const i of ings.rows) byId.get(i.recipe_id).ingredients.push(i);
  for (const s of steps.rows) byId.get(s.recipe_id).steps.push(`${s.title}. ${s.description}`);
  return [...byId.values()];
}

/**
 * GET diet/recipes?profiles=a,b&recipeId=
 * Không truyền profiles => dùng mọi chế độ ăn đang có trong gia đình (nấu chung theo luật chặt nhất).
 * Sắp xếp: phù hợp trước, rồi nhiều nguyên liệu khuyến khích, rồi nấu được ngay từ tủ lạnh.
 */
export async function evaluateRecipes(ctx, q = {}) {
  const groupId = requireMember(ctx, '00096');
  let profiles = parseCodes(q.profiles);
  if (!profiles.length) {
    const fam = (await listFamilyDiets(ctx)).data;
    profiles = fam.profilesInUse.map(getProfile);
  }
  const recipeId = q.recipeId !== undefined ? toId(q.recipeId) : null;
  if (q.recipeId !== undefined) ensure(recipeId, '00359');

  const [recipes, stock] = await Promise.all([loadRecipesForDiet(groupId, recipeId), loadFridgeStock({ query }, groupId)]);
  if (recipeId) ensure(recipes.length, '00538');
  const items = recipes.map((r) => {
    const ev = evaluateMany(profiles, r.ingredients.map((i) => ({ name: i.food_name, category: i.category_name })), r.steps);
    const cmp = compareWithStock(
      r.ingredients.map((i) => ({ foodId: i.food_id, foodName: i.food_name, unitName: i.unit_name, quantity: i.quantity })),
      stock,
    );
    const available = cmp.filter((c) => c.enough).length;
    return {
      recipe: { id: r.id, name: r.name, description: r.description },
      ...ev,
      availability: { total: cmp.length, available, canCook: cmp.length > 0 && available === cmp.length },
    };
  });
  items.sort((a, b) => verdictRank(a.verdict) - verdictRank(b.verdict)
    || b.prefers.length - a.prefers.length
    || Number(b.availability.canCook) - Number(a.availability.canCook)
    || b.availability.available - a.availability.available);
  return result('00606', {
    profiles: profiles.map((p) => ({ code: p.code, name: p.name })),
    recipes: items,
    note: 'Đánh giá dựa trên tên/danh mục nguyên liệu và từ khóa trong cách nấu, không tính lượng dinh dưỡng.',
  });
}
