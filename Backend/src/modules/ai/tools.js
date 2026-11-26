import { query } from '../../db/pool.js';
import { AppError } from '../../common/errors.js';
import { requireMember } from '../../common/permissions.js';
import * as User from '../user/user.service.js';
import * as Group from '../group/group.service.js';
import { CategoryService, UnitService } from '../admin/catalog.service.js';
import * as Food from '../food/food.service.js';
import { findFoodByName } from '../food/food.repo.js';
import * as Fridge from '../fridge/fridge.service.js';
import * as Shopping from '../shopping/shopping.service.js';
import * as Meal from '../meal/meal.service.js';
import * as Recipe from '../recipe/recipe.service.js';
import * as Stats from '../stats/stats.service.js';
import * as Diet from '../diet/diet.service.js';
import { listProfiles as dietProfiles } from '../diet/diet.skill.js';

/**
 * Tool Registry. Chính sách:
 *  - AI chỉ được XEM và TẠO dữ liệu; không có công cụ sửa/xóa (người dùng tự làm trong ứng dụng).
 *  - AI không thấy ID: tham số tham chiếu bằng TÊN (thực phẩm, danh sách, công thức), kết quả được
 *    rút gọn không kèm id và còn được lọc lần nữa bằng stripHidden() trước khi gửi cho LLM.
 *  - Danh tính và nhóm luôn lấy từ token (ctx); không công cụ nào nhận user_id / group_id.
 *  - Mọi công cụ gọi đúng Service của REST nên chung validation, quyền và mã phản hồi.
 *
 * risk: read | write      requires: user | member | leader (lọc gợi ý chủ động / hiển thị)
 */

// ---------- JSON Schema dùng chung ----------
const str = (max = 150, description) => ({ type: 'string', minLength: 1, maxLength: max, ...(description ? { description } : {}) });
const obj = (properties, required = []) => ({ type: 'object', properties, required, additionalProperties: false });
const qty = { type: 'number', exclusiveMinimum: 0, description: 'Số lượng theo đơn vị của thực phẩm' };
const date = { type: 'string', pattern: '^\\d{4}-\\d{2}-\\d{2}$', description: 'Ngày dạng YYYY-MM-DD' };
const when = { type: 'string', minLength: 10, maxLength: 40, description: 'Thời điểm ISO 8601 có múi giờ hoặc ngày YYYY-MM-DD' };
const useWithin = {
  type: 'string', minLength: 1, maxLength: 40,
  description: 'Hạn sử dụng: ngày YYYY-MM-DD (hết hạn cuối ngày), ISO 8601 có múi giờ, hoặc số ngày kể từ hôm nay, vd "3"',
};
const meal = { type: 'string', enum: ['breakfast', 'lunch', 'dinner'] };
const location = { type: 'string', enum: ['cool', 'freezer', 'other'], description: 'cool = ngăn mát, freezer = ngăn đông, other = khác' };
const note = { type: 'string', maxLength: 500 };
const id = () => ({ type: 'integer', minimum: 1 });
const ref = (description) => ({ type: 'integer', minimum: 1, description });
const taskList = (max = 30) => ({ type: 'array', minItems: 1, maxItems: max, items: obj({ foodName: str(), quantity: qty }, ['foodName', 'quantity']) });

// ---------- Rút gọn dữ liệu trả cho LLM (không id) ----------
const cFridge = (i) => ({
  food: i.food.name, quantity: i.quantity, unit: i.food.unit.name, category: i.food.category.name,
  useWithin: i.useWithin, daysLeft: i.daysLeft, status: i.status, location: i.location, note: i.note,
});
const cShoppingSession = (ss) => ({
  sessionId: ss.id,
  name: ss.name,
  createdAt: ss.createdAt,
  completedAt: ss.completedAt,
  note: ss.note,
  assignedTo: ss.assignedTo?.username ?? null,
  items: ss.items.map((t) => ({ itemId: t.id, food: t.food.name, quantity: t.quantity, unit: t.food.unit.name, status: t.status })),
});
<<<<<<< HEAD
const cPlan = (p) => ({ plannedAt: p.plannedAt, meal: p.mealPeriod, recipe: p.recipe?.name ?? null });
const instructionsFromSteps = (steps = []) => steps.map((s) => `${s.stepNumber}. ${s.title}: ${s.description}`).join('\n');
=======
const cPlan = (p) => ({ date: p.date, meal: p.mealName, recipe: p.recipe?.name ?? null });
/** Ghép các bước nấu thành văn bản cho AI: "1. Tiêu đề: mô tả". */
const instructionsFromSteps = (steps = []) =>
  steps.map((s) => `${s.stepNumber}. ${s.title ? `${s.title}: ` : ''}${s.description}`).join('\n');

>>>>>>> 1fd313e (Backend: fix post-merge bugs, add diet skill and meal detail route)
const cRecipe = (r) => ({

  name: r.name, description: r.description,
  ingredients: (r.ingredients ?? []).map((i) => ({ food: i.foodName, quantity: i.quantity, unit: i.unit })),
  steps: (r.steps ?? []).map((s) => ({ stepNumber: s.stepNumber, title: s.title, description: s.description })),
});

// ---------- Skill thực đơn đặc biệt ----------
const dietCode = { type: 'string', enum: dietProfiles().map((p) => p.code), description: 'Mã chế độ ăn (xem list_diet_profiles)' };
const dietCodes = { type: 'array', minItems: 1, maxItems: 6, items: dietCode, description: 'Bỏ trống = dùng mọi chế độ ăn đang có trong gia đình' };
const VERDICT = { ok: 'phù hợp', limit: 'dùng hạn chế / cần điều chỉnh', avoid: 'không phù hợp' };
const cDietEval = (r) => ({
  name: r.recipe.name,
  verdict: VERDICT[r.verdict],
  problems: r.byProfile.filter((p) => p.verdict !== 'ok').map((p) => ({
    diet: p.name,
    verdict: VERDICT[p.verdict],
    issues: p.issues.map((i) => ({ food: i.food ?? '(trong cách nấu)', level: VERDICT[i.level], matched: i.keywords, reason: i.reason })),
  })),
  goodIngredients: r.prefers,
  fridge: { ingredientsAvailable: `${r.availability.available}/${r.availability.total}`, canCookNow: r.availability.canCook },
});

// ---------- Tra cứu theo tên trong phạm vi nhóm của người dùng ----------
async function recipeIdByName(ctx, name) {
  const groupId = requireMember(ctx, '00185');
  const { rows } = await query(
    `SELECT id FROM recipes WHERE group_id = $1 AND lower(btrim(name)) = lower(btrim($2)) ORDER BY updated_at DESC LIMIT 1`,
    [groupId, name],
  );
  if (!rows[0]) throw new AppError('00538', { recipeName: name });
  return rows[0].id;
}

/** Phiên mua sắm theo tên (+ ngày nếu có). Trùng tên mà không có ngày => yêu cầu nói rõ ngày. */
async function sessionIdByName(ctx, name, sessionDate) {
  const groupId = requireMember(ctx, '00288');
  const { rows } = await query(
    `SELECT id, shopping_date FROM shopping_sessions
      WHERE group_id = $1 AND lower(btrim(name)) = lower(btrim($2)) AND ($3::date IS NULL OR shopping_date = $3::date)
      ORDER BY shopping_date DESC, id DESC`,
    [groupId, name, sessionDate ?? null],
  );
  if (!rows.length) throw new AppError('00283', { sessionName: name, hint: 'Xem tên chính xác bằng list_shopping_sessions' });
  if (rows.length > 1 && !sessionDate) {
    throw new AppError('00513', { sessionName: name, hint: 'Có nhiều danh sách trùng tên, hãy truyền thêm sessionDate', dates: rows.map((r) => r.shopping_date) });
  }
  return rows[0].id;
}

const TOOLS = [
  // ===================== XEM =====================
  {
    name: 'get_my_profile', risk: 'read', requires: 'user',
    description: 'Xem hồ sơ của chính người dùng (tên, username, nhóm, vai trò trong nhóm, múi giờ).',
    schema: obj({}),
    run: (ctx) => User.getMe(ctx),
    compact: ({ user }) => ({
      name: user.name, username: user.username, timezone: user.timezone,
      group: user.group ? { name: user.group.name, role: user.group.role === 'leader' ? 'trưởng nhóm' : 'thành viên' } : null,
    }),
    summary: () => 'Xem hồ sơ',
  },
  {
    name: 'get_group_members', risk: 'read', requires: 'member',
    description: 'Xem nhóm gia đình của người dùng và danh sách thành viên (tên, username, vai trò).',
    schema: obj({}),
    run: (ctx) => Group.getGroup(ctx),
    compact: ({ group, myRole }) => ({
      groupName: group.name, myRole, members: group.members.map((m) => ({ name: m.name, username: m.username, role: m.role })),
    }),
    summary: () => 'Xem thành viên nhóm',
  },
  {
    name: 'list_categories', risk: 'read', requires: 'user',
    description: 'Danh mục thực phẩm dùng chung (thịt, rau củ, ...).',
    schema: obj({}),
    run: () => CategoryService.list(),
    compact: (d) => d.categories.map((c) => c.name),
    summary: () => 'Xem danh mục thực phẩm',
  },
  {
    name: 'list_units', risk: 'read', requires: 'user',
    description: 'Đơn vị đo dùng chung (kg, g, quả, bó, ...).',
    schema: obj({}),
    run: () => UnitService.list(),
    compact: (d) => d.units.map((u) => u.name),
    summary: () => 'Xem đơn vị đo',
  },
  {
    name: 'list_foods', risk: 'read', requires: 'member',
    description: 'Thực phẩm đã khai báo của gia đình (tìm theo từ khóa). Dùng để biết tên chính xác trước khi thêm vào tủ lạnh/danh sách mua.',
    schema: obj({ keyword: { type: 'string', maxLength: 100 } }),
    run: (ctx, a) => Food.listFoods(ctx, { q: a.keyword, limit: 50 }),
    compact: (d) => ({ total: d.total, foods: d.foods.map((f) => ({ name: f.name, category: f.category.name, unit: f.unit.name })) }),
    summary: (a) => (a.keyword ? `Tìm thực phẩm "${a.keyword}"` : 'Xem danh sách thực phẩm'),
  },
  {
    name: 'list_fridge_items', risk: 'read', requires: 'member',
    description: 'Toàn bộ thực phẩm đang có trong tủ lạnh, sắp xếp theo hạn dùng.',
    schema: obj({}),
    run: (ctx) => Fridge.listItems(ctx, { limit: 50 }),
    compact: (d) => ({ summary: d.summary, items: d.items.map(cFridge) }),
    summary: () => 'Xem tủ lạnh',
  },
  {
    name: 'get_fridge_item', risk: 'read', requires: 'member',
    description: 'Thông tin trong tủ lạnh của một thực phẩm theo tên.',
    schema: obj({ foodName: str() }, ['foodName']),
    run: (ctx, a) => Fridge.getByFoodName(ctx, a.foodName),
    compact: (d) => cFridge(d.item),
    summary: (a) => `Xem ${a.foodName} trong tủ lạnh`,
  },
  {
    name: 'find_expiring_items', risk: 'read', requires: 'member',
    description: 'Thực phẩm trong tủ lạnh sẽ hết hạn trong withinDays ngày tới (gồm cả đã quá hạn).',
    schema: obj({ withinDays: { type: 'integer', minimum: 1, maximum: 30 } }, ['withinDays']),
    run: (ctx, a) => Fridge.listItems(ctx, { expiringDays: a.withinDays, limit: 50 }),
    compact: (d) => d.items.map(cFridge),
    summary: (a) => `Tìm đồ sắp hết hạn trong ${a.withinDays} ngày`,
  },
  {
    name: 'list_shopping_sessions', risk: 'read', requires: 'member',
    description: 'Các phiên mua sắm gần đây kèm món cần mua. status: open (còn món chưa mua) hoặc done.',
    schema: obj({ status: { type: 'string', enum: ['open', 'done'] }, fromDate: date }),
    run: (ctx, a) => Shopping.listShoppingSessions(ctx, { status: a.status, from: a.fromDate, limit: 10 }),
    compact: (d) => d.sessions.map(cShoppingSession),
    summary: () => 'Xem phiên mua sắm',
  },
  {
    name: 'get_meal_plans', risk: 'read', requires: 'member',
    description: 'Kế hoạch bữa ăn theo ngày (date) hoặc theo khoảng (fromDate..toDate, tối đa 31 ngày).',
    schema: obj({ date, fromDate: date, toDate: date }),
    run: (ctx, a) => Meal.listPlans(ctx, a.fromDate ? { from: a.fromDate, to: a.toDate ?? a.fromDate } : { date: a.date }),
    compact: (d) => ({ from: d.from, to: d.to, plans: d.plans.map(cPlan) }),
    summary: (a) => `Xem lịch bữa ăn ${a.date ?? `${a.fromDate}..${a.toDate ?? a.fromDate}`}`,
  },
  {
    name: 'check_meal_ingredients', risk: 'read', requires: 'member',
    description: 'Đối chiếu nguyên liệu cần cho các bữa của một ngày với tủ lạnh: cần gì, đang có, còn thiếu.',
    schema: obj({ date }, ['date']),
    run: (ctx, a) => Meal.checkIngredients(ctx, { date: a.date }),
    compact: (d) => ({
      plans: d.plans.map(cPlan),
      ingredients: d.ingredients.map((i) => ({
        food: i.food.name, unit: i.food.unit, required: i.requiredQuantity, available: i.availableQuantity, missing: i.missingQuantity, enough: i.enough,
      })),
    }),
    summary: (a) => `Kiểm tra nguyên liệu ngày ${a.date}`,
  },
  {
    name: 'get_recipes', risk: 'read', requires: 'member',
    description: 'Tìm công thức của gia đình theo tên thực phẩm (nguyên liệu) hoặc từ khóa.',
    schema: obj({ foodName: str(), keyword: { type: 'string', maxLength: 100 } }),
    run: async (ctx, a) => {
      let foodId;
      if (a.foodName) {
        const food = await findFoodByName(null, requireMember(ctx, '00185'), a.foodName);
        if (!food) return { code: '00378', data: { recipes: [] } };
        foodId = food.id;
      }
      return Recipe.listRecipes(ctx, { foodId, q: a.keyword, limit: 20 });
    },
    compact: (d) => d.recipes.map(cRecipe),
    summary: () => 'Tìm công thức',
  },
  {
    name: 'get_recipe_detail', risk: 'read', requires: 'member',
    description: 'Nội dung đầy đủ (cách nấu) của một công thức theo tên.',
    schema: obj({ recipeName: str() }, ['recipeName']),
    run: async (ctx, a) => Recipe.getRecipe(ctx, await recipeIdByName(ctx, a.recipeName)),
    compact: (d) => ({ ...cRecipe(d.recipe), instructions: instructionsFromSteps(d.recipe.steps).slice(0, 4000) }),
    summary: (a) => `Xem công thức "${a.recipeName}"`,
  },
  {
    name: 'suggest_recipes', risk: 'read', requires: 'member',
    description: 'Gợi ý công thức từ đồ đang có trong tủ lạnh, ưu tiên món nấu được ngay và dùng đồ sắp hết hạn.',
    schema: obj({ onlyCookable: { type: 'boolean' } }),
    run: (ctx, a) => Recipe.suggestRecipes(ctx, { onlyCookable: a.onlyCookable ? 'true' : undefined, limit: 10 }),
    compact: (d) => d.suggestions.map((s) => ({
      name: s.recipe.name, canCook: s.canCook, expiringIngredients: s.expiringIngredients,
      missing: s.missing.map((m) => ({ food: m.food.name, missingQuantity: m.missingQuantity, unit: m.food.unit })),
    })),
    summary: () => 'Gợi ý món từ tủ lạnh',
  },
  {
    name: 'get_stats', risk: 'read', requires: 'member',
    description: 'Thống kê mua sắm và tiêu thụ/bỏ đi trong khoảng ngày (mặc định 30 ngày gần nhất).',
    schema: obj({ fromDate: date, toDate: date }),
    run: (ctx, a) => Stats.summary(ctx, { from: a.fromDate, to: a.toDate }),
    compact: (d) => ({ from: d.from, to: d.to, totals: d.totals, wasteRate: d.wasteRate, shopping: d.shopping, byFood: d.byFood.slice(0, 30) }),
    summary: () => 'Xem thống kê',
  },

  // ----- Skill: thực đơn đặc biệt (ăn chay, bệnh lý) - chỉ XEM; người dùng tự khai báo chế độ ăn trong ứng dụng -----
  {
    name: 'list_diet_profiles', risk: 'read', requires: 'user',
    description: 'Mở skill "Thực đơn đặc biệt": quy trình tư vấn + danh sách chế độ ăn hỗ trợ (ăn chay, thuần chay, tiểu đường, cao huyết áp, gout, mỡ máu cao). Gọi trước khi tư vấn món ăn cho người ăn chay / người bệnh.',
    schema: obj({}),
    run: () => Diet.listDietProfiles(),
    compact: (d) => ({ instructions: d.instructions, profiles: d.profiles }),
    summary: () => 'Mở skill thực đơn đặc biệt',
  },
  {
    name: 'get_diet_guideline', risk: 'read', requires: 'user',
    description: 'Hướng dẫn chi tiết của một chế độ ăn: chỉ số tham khảo (có nguồn), nên ăn / hạn chế / tránh, thực đơn mẫu, khi nào cần đi khám.',
    schema: obj({ profile: dietCode }, ['profile']),
    run: (_ctx, a) => Diet.getDietProfile(a.profile),
    compact: (d) => ({ name: d.profile.name, indicators: d.profile.indicators, guideline: d.profile.guideline }),
    summary: (a) => `Đọc hướng dẫn chế độ ăn ${a.profile}`,
  },
  {
    name: 'get_family_diets', risk: 'read', requires: 'member',
    description: 'Chế độ ăn đặc biệt mà từng thành viên trong gia đình đã khai báo (vd ai ăn chay, ai bị tiểu đường).',
    schema: obj({}),
    run: (ctx) => Diet.listFamilyDiets(ctx),
    compact: (d) => ({
      members: d.members.map((m) => ({ name: m.name, username: m.username, diets: m.profiles.map((p) => `${p.name} [${p.code}]`), note: m.note })),
      dietsInUse: d.profilesInUse,
    }),
    summary: () => 'Xem chế độ ăn của gia đình',
  },
  {
    name: 'check_recipe_diet', risk: 'read', requires: 'member',
    description: 'Kiểm tra một công thức của gia đình có hợp chế độ ăn không: từng nguyên liệu / gia vị cần tránh hoặc hạn chế và lý do.',
    schema: obj({ recipeName: str(), profiles: dietCodes }, ['recipeName']),
    run: async (ctx, a) => Diet.evaluateRecipes(ctx, { recipeId: await recipeIdByName(ctx, a.recipeName), profiles: a.profiles }),
    compact: (d) => ({ diets: d.profiles.map((p) => p.name), result: d.recipes[0] ? cDietEval(d.recipes[0]) : null, note: d.note }),
    summary: (a) => `Kiểm tra "${a.recipeName}" theo chế độ ăn`,
  },
  {
    name: 'suggest_diet_recipes', risk: 'read', requires: 'member',
    description: 'Xếp hạng công thức của gia đình theo chế độ ăn (phù hợp trước, nhiều nguyên liệu tốt, nấu được ngay từ tủ lạnh).',
    schema: obj({ profiles: dietCodes, onlyCompatible: { type: 'boolean', description: 'Chỉ lấy món không có nguyên liệu cần tránh' } }),
    run: async (ctx, a) => {
      const r = await Diet.evaluateRecipes(ctx, { profiles: a.profiles });
      if (a.onlyCompatible) r.data.recipes = r.data.recipes.filter((x) => x.verdict !== 'avoid');
      return r;
    },
    compact: (d) => ({
      diets: d.profiles.map((p) => p.name),
      recipes: d.recipes.slice(0, 15).map(cDietEval),
      note: d.note,
    }),
    summary: () => 'Gợi ý món theo chế độ ăn',
  },

  // ===================== TẠO =====================
  {
    name: 'create_food', risk: 'write', requires: 'member',
    description: 'Khai báo thực phẩm mới cho gia đình (tên chưa trùng; danh mục và đơn vị phải có trong list_categories / list_units).',
    schema: obj({ name: str(), foodCategoryName: str(100), unitName: str(100) }, ['name', 'foodCategoryName', 'unitName']),
    run: (ctx, a) => Food.createFood(ctx, a),
    compact: (d) => ({ name: d.food.name, category: d.food.category.name, unit: d.food.unit.name }),
    summary: (a) => `Thêm thực phẩm "${a.name}" (${a.foodCategoryName}, ${a.unitName})`,
  },
  {
    name: 'create_fridge_item', risk: 'write', requires: 'member',
    description: 'Thêm một thực phẩm đã khai báo vào tủ lạnh. Mỗi thực phẩm chỉ có một mục; nếu đã có thì báo người dùng tự sửa số lượng trong ứng dụng.',
    schema: obj({ foodName: str(), quantity: qty, useWithin, note, location }, ['foodName', 'quantity', 'useWithin']),
    run: (ctx, a) => Fridge.createItem(ctx, a),
    compact: (d) => cFridge(d.item),
    summary: (a) => `Thêm ${a.quantity} ${a.foodName} vào tủ lạnh, hạn ${a.useWithin}`,
  },
  {
    name: 'create_shopping_session', risk: 'write', requires: 'leader',
    description: 'Tạo danh sách mua sắm, có thể giao cho thành viên cùng nhóm (theo username). Chỉ trưởng nhóm.',
    schema: obj({ name: str(), assignToUsername: str(14), note }, ['name']),
    run: (ctx, a) => Shopping.createShoppingSession(ctx, a),
    compact: (d) => cShoppingSession(d.session),
    refs: (d) => ({ sessionId: d.sessionId }),
    summary: (a) => `Tạo danh sách "${a.name}"${a.assignToUsername ? ` giao cho ${a.assignToUsername}` : ''}`,
  },
  {
    name: 'update_shopping_session', risk: 'write', requires: 'leader',
    description: 'Sửa danh sách mua sắm (tên, người được giao, ghi chú). newAssignToUsername rỗng để bỏ giao.',
    schema: obj({ sessionId: id(), newName: str(), newAssignToUsername: { type: 'string', maxLength: 14 }, newNote: note }, ['sessionId']),
    run: (ctx, a) => Shopping.updateShoppingSession(ctx, a.sessionId, a),
    compact: (d) => cShoppingSession(d.session),
    summary: (a) => `Sửa danh sách mua sắm #${a.sessionId}`,
  },
  {
    name: 'add_shopping_items', risk: 'write', requires: 'leader',
    description: 'Thêm các món cần mua (tên thực phẩm đã khai báo + số lượng) vào một danh sách mua sắm.',
    schema: obj(
      {
        sessionId: ref('ID danh sách mua sắm'),
        items: { type: 'array', minItems: 1, maxItems: 30, items: obj({ foodName: str(), quantity: qty }, ['foodName', 'quantity']) },
      },
      ['sessionId', 'items'],
    ),
    run: async (ctx, a) => {
      const created = [];
      const failed = [];
      for (const it of a.items) {
        try {
          const r = await Shopping.createShoppingItem(ctx, a.sessionId, { foodName: it.foodName, quantity: it.quantity });
          created.push(r.data.item);
        } catch (err) {
          if (!(err instanceof AppError)) throw err;
          failed.push({ foodName: it.foodName, code: err.code, message: err.message });
        }
      }
      if (!created.length && failed.length) throw new AppError(failed[0].code, { created, failed });
      return { code: '00287', data: { created, failed } };
    },
    compact: (d) => ({ created: d.created, failed: d.failed }),
    summary: (a) => `Thêm ${a.items.length} món: ${a.items.map((t) => `${t.foodName} ${t.quantity}`).join(', ')}`.slice(0, 300),
  },
  {
    name: 'update_shopping_item', risk: 'write', requires: 'leader',
    description: 'Sửa thực phẩm hoặc số lượng của một mặt hàng mua sắm (chưa mua).',
    schema: obj({ sessionId: id(), itemId: id(), newFoodName: str(), newQuantity: qty }, ['sessionId', 'itemId']),
    run: (ctx, a) => Shopping.updateShoppingItem(ctx, a.sessionId, a.itemId, a),
    compact: (d) => ({ itemId: d.item.id, food: d.item.food.name, quantity: d.item.quantity }),
    summary: (a) => `Sửa mặt hàng mua #${a.itemId}`,
  },
  {
    name: 'create_meal_plan', risk: 'write', requires: 'leader',
    description: 'Lên kế hoạch bữa ăn (sáng/trưa/tối) bằng tên thực phẩm hoặc tên công thức. Không tự trừ tồn kho. Chỉ trưởng nhóm.',
    schema: obj({ foodName: str(), recipeName: str(), timestamp: when, name: meal }, ['timestamp', 'name']),
    run: async (ctx, a) => Meal.createPlan(ctx, {
      recipeId: a.recipeName ? await recipeIdByName(ctx, a.recipeName) : undefined,
      plannedAt: a.timestamp,
      mealPeriod: a.name,
    }),
    compact: (d) => cPlan(d.mealPlan),
    summary: (a) => `Lên bữa ${a.name} ${String(a.timestamp).slice(0, 10)}: ${a.recipeName ?? a.foodName}`,
  },
  {
    name: 'create_recipe', risk: 'write', requires: 'member',
    description: 'Lưu công thức: tên, mô tả, danh sách bước làm và nguyên liệu phụ.',
    schema: obj(
      {
        name: str(), description: str(2000),
        steps: { type: 'array', minItems: 1, maxItems: 50, items: obj({ stepNumber: { type: 'integer', minimum: 1 }, title: str(150), description: str(2000) }, ['stepNumber', 'title', 'description']) },
        ingredients: { type: 'array', maxItems: 30, items: obj({ foodId: { type: 'integer', minimum: 1 }, quantity: qty }, ['foodId']) },
      },
      ['name', 'description', 'steps'],
    ),
    run: (ctx, a) => Recipe.createRecipe(ctx, a),
    compact: (d) => cRecipe(d.recipe),
    summary: (a) => `Lưu công thức "${a.name}"`,
  },
  {
    name: 'update_recipe', risk: 'write', requires: 'member',
    description: 'Sửa công thức (người tạo hoặc trưởng nhóm).',
    schema: obj({ recipeId: id(), newName: str(), newDescription: str(2000), newSteps: { type: 'array', minItems: 1, maxItems: 50, items: obj({ stepNumber: { type: 'integer', minimum: 1 }, title: str(150), description: str(2000) }, ['stepNumber', 'title', 'description']) }, newIngredients: { type: 'array', maxItems: 30, items: obj({ foodId: { type: 'integer', minimum: 1 }, quantity: qty }, ['foodId']) } }, ['recipeId']),
    run: (ctx, a) => Recipe.updateRecipe(ctx, a.recipeId, a),
    compact: (d) => cRecipe(d.recipe),
    summary: (a) => `Sửa công thức #${a.recipeId}`,
  },
  {
    name: 'add_group_member', risk: 'write', requires: 'leader',
    description: 'Thêm người dùng vào nhóm theo username (chỉ trưởng nhóm).',
    schema: obj({ username: str(14) }, ['username']),
    run: (ctx, a) => Group.addMember(ctx, a),
    compact: () => ({ ok: true }),
    summary: (a) => `Thêm ${a.username} vào nhóm`,
  },

  // ===================== destructive (luôn cần xác nhận) =====================
  {
    name: 'delete_food', risk: 'destructive', requires: 'leader',
    description: 'Xóa thực phẩm (kèm mục tủ lạnh, mặt hàng mua sắm, kế hoạch, công thức liên quan).',
    schema: obj({ name: str() }, ['name']),
    run: (ctx, a) => Food.deleteFood(ctx, a),
    summary: (a) => `Xóa thực phẩm "${a.name}"`,
  },
  {
    name: 'delete_fridge_item', risk: 'destructive', requires: 'member',
    description: 'Xóa mục tủ lạnh của một thực phẩm.',
    schema: obj({ foodName: str() }, ['foodName']),
    run: (ctx, a) => Fridge.deleteItem(ctx, a),
    summary: (a) => `Xóa ${a.foodName} khỏi tủ lạnh`,
  },
  {
    name: 'delete_shopping_session', risk: 'destructive', requires: 'leader',
    description: 'Xóa danh sách mua sắm.',
    schema: obj({ sessionId: id() }, ['sessionId']),
    run: (ctx, a) => Shopping.deleteShoppingSession(ctx, a.sessionId),
    summary: (a) => `Xóa danh sách mua sắm #${a.sessionId}`,
  },
  {
    name: 'delete_shopping_item', risk: 'destructive', requires: 'leader',
    description: 'Xóa một mặt hàng mua sắm.',
    schema: obj({ sessionId: id(), itemId: id() }, ['sessionId', 'itemId']),
    run: (ctx, a) => Shopping.deleteShoppingItem(ctx, a.sessionId, a.itemId),
    summary: (a) => `Xóa mặt hàng mua #${a.itemId}`,
  },
  {
    name: 'delete_meal_plan', risk: 'destructive', requires: 'leader',
    description: 'Xóa kế hoạch bữa ăn.',
    schema: obj({ planId: id() }, ['planId']),
    run: (ctx, a) => Meal.deletePlan(ctx, a.planId),
    summary: (a) => `Xóa kế hoạch bữa ăn #${a.planId}`,
  },
  {
    name: 'delete_recipe', risk: 'destructive', requires: 'member',
    description: 'Xóa công thức (người tạo hoặc trưởng nhóm).',
    schema: obj({ recipeId: id() }, ['recipeId']),
    run: (ctx, a) => Recipe.deleteRecipe(ctx, a.recipeId),
    summary: (a) => `Xóa công thức #${a.recipeId}`,
  },
  {
    name: 'remove_group_member', risk: 'destructive', requires: 'leader',
    description: 'Xóa thành viên khỏi nhóm theo username (chỉ trưởng nhóm).',
    schema: obj({ username: str(14) }, ['username']),
    run: (ctx, a) => Group.removeMember(ctx, a),
    summary: (a) => `Xóa ${a.username} khỏi nhóm`,
  },
];

const BY_NAME = new Map(TOOLS.map((t) => [t.name, t]));
export const getTool = (name) => BY_NAME.get(name) ?? null;
export const allTools = () => TOOLS;

/** Phiên bản bộ công cụ: hội thoại tạo với bộ cũ không tiếp tục được (lịch sử gọi công cụ cũ). */
export const TOOLSET_VERSION = 2;

export function roleAllows(tool, ctx) {
  if (tool.requires === 'user') return true;
  if (!ctx.groupId) return false;
  return tool.requires === 'member' || ctx.groupRole === 'leader';
}

/** Khóa nội bộ không bao giờ gửi cho LLM. */
const HIDDEN_KEY = /^(id|version|imageUrl|sessionId)$|Ids?$/;

/** Lọc đệ quy mọi khóa id / ...Id khỏi dữ liệu trước khi gửi cho LLM (lớp bảo vệ thứ hai sau compact). */
export function stripHidden(v) {
  if (Array.isArray(v)) return v.map(stripHidden);
  if (v && typeof v === 'object' && !(v instanceof Date)) {
    const out = {};
    for (const [k, val] of Object.entries(v)) if (!HIDDEN_KEY.test(k)) out[k] = stripHidden(val);
    return out;
  }
  return v;
}

/**
 * Định nghĩa gửi cho LLM: cố định, thứ tự cố định cho mọi người dùng (giữ prompt cache);
 * quyền được Guard + Service kiểm tra khi thực thi.
 */
export const llmToolDefinitions = TOOLS.map((t) => ({
  name: t.name,
  description: `${t.description} [${t.risk === 'read' ? 'xem' : 'tạo'}]`,
  input_schema: t.schema,
  eager_input_streaming: true,
}));
