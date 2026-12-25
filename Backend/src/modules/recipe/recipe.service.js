import { query, withTx } from '../../db/pool.js';
import { AppError, result } from '../../common/errors.js';
import { cleanString, ensure, isPresent, maybeJson, pageMeta, parsePage, positiveNumber, toId } from '../../common/validate.js';
import { requireMember } from '../../common/permissions.js';
import { audit } from '../../common/audit.js';
import { findFoodById } from '../food/food.repo.js';
import { compareWithStock, loadFridgeStock, loadRecipeRequirements } from './ingredients.js';

const RECIPE_SELECT = `
  SELECT r.id, r.group_id, r.name, r.description, r.cooking_time_minutes, r.servings, r.created_at, r.updated_at, r.created_by,
         cu.name AS created_by_name
    FROM recipes r
    LEFT JOIN users cu ON cu.id = r.created_by`;

function mapRecipeToDto(recipe, ingredients = [], steps = []) {
  return {
    id: Number(recipe.id),
    name: recipe.name,
    description: recipe.description,
    cookingTimeMinutes: recipe.cooking_time_minutes,
    servings: recipe.servings,
    createdById: recipe.created_by ? Number(recipe.created_by) : 0,
    createdByName: recipe.created_by_name ?? '',
    createdAt: recipe.created_at ? new Date(recipe.created_at) : new Date(),
    updatedAt: recipe.updated_at ? new Date(recipe.updated_at) : new Date(),
    ingredients: ingredients ?? [],
    steps: steps ?? [],
  };
}

async function loadIngredients(db, recipeIds) {
  const map = new Map(recipeIds.map((id) => [id, []]));
  if (!recipeIds.length) return map;
  const { rows } = await db.query(
    `SELECT ri.recipe_id, ri.quantity, ri.is_main_ingredient, f.id AS food_id, f.name AS food_name, un.name AS unit_name
       FROM recipe_ingredients ri JOIN foods f ON f.id = ri.food_id JOIN units un ON un.id = f.unit_id
      WHERE ri.recipe_id = ANY($1::bigint[]) ORDER BY ri.is_main_ingredient DESC, f.name`,
    [recipeIds],
  );
  for (const r of rows) {
    map.get(r.recipe_id).push({
      foodId: r.food_id, foodName: r.food_name, unit: r.unit_name, quantity: r.quantity, isMainIngredient: r.is_main_ingredient,
    });
  }
  return map;
}

async function loadSteps(db, recipeIds) {
  const map = new Map(recipeIds.map((id) => [id, []]));
  if (!recipeIds.length) return map;
  const { rows } = await db.query(
    `SELECT recipe_id, step_number, title, description
       FROM recipe_steps
      WHERE recipe_id = ANY($1::bigint[])
      ORDER BY recipe_id, step_number ASC`,
    [recipeIds],
  );
  for (const r of rows) {
    map.get(r.recipe_id).push({ stepNumber: r.step_number, title: r.title, description: r.description });
  }
  return map;
}

async function loadRecipe(db, groupId, id) {
  const r = (await db.query(`${RECIPE_SELECT} WHERE r.id = $1 AND r.group_id = $2`, [id, groupId])).rows[0];
  if (!r) return null;
  const [ings, steps] = await Promise.all([loadIngredients(db, [id]), loadSteps(db, [id])]);
  return mapRecipeToDto(r, ings.get(id), steps.get(id));
}

/** ingredients: [{foodId, quantity?}] -> [{foodId, quantity|null}] (thực phẩm phải thuộc nhóm) */
async function resolveIngredients(db, groupId, raw) {
  const list = maybeJson(raw);
  ensure(Array.isArray(list) && list.length <= 50, '00532');
  const out = [];
  const seen = new Set();
  for (const [index, it] of list.entries()) {
    const foodId = toId(it?.foodId);
    ensure(foodId, '00532', { index, reason: 'Thiếu foodId' });
    let quantity = null;
    if (it.quantity !== undefined && it.quantity !== null && it.quantity !== '') {
      quantity = positiveNumber(it.quantity);
      ensure(quantity, '00532', { index, foodId, reason: 'Số lượng không hợp lệ' });
    }
    const food = await findFoodById(db, groupId, foodId);
    ensure(food, '00532', { index, foodId, reason: 'Thực phẩm không tồn tại trong nhóm' });
    ensure(!seen.has(food.id), '00532', { index, foodId, reason: 'Nguyên liệu bị trùng' });
    seen.add(food.id);
    out.push({ foodId: food.id, quantity, isMainIngredient: it.isMainIngredient === true });
  }
  return out;
}

async function saveIngredients(db, groupId, recipeId, ingredients) {
  await db.query('DELETE FROM recipe_ingredients WHERE recipe_id = $1', [recipeId]);
  for (const ing of ingredients) {
    await db.query(
      'INSERT INTO recipe_ingredients (recipe_id, group_id, food_id, quantity, is_main_ingredient) VALUES ($1, $2, $3, $4, $5)',
      [recipeId, groupId, ing.foodId, ing.quantity, ing.isMainIngredient],
    );
  }
}

async function saveSteps(db, recipeId, steps) {
  await db.query('DELETE FROM recipe_steps WHERE recipe_id = $1', [recipeId]);
  for (const step of steps) {
    await db.query(
      'INSERT INTO recipe_steps (recipe_id, step_number, title, description) VALUES ($1, $2, $3, $4)',
      [recipeId, step.stepNumber, step.title, step.description],
    );
  }
}

function parseSteps(raw) {
  const list = maybeJson(raw);
  ensure(Array.isArray(list) && list.length >= 1 && list.length <= 50, '00539');
  const steps = [];
  const seen = new Set();
  for (const [index, it] of list.entries()) {
    const stepNumber = toId(it?.stepNumber);
    ensure(stepNumber, '00539', { index, reason: 'Thiếu stepNumber' });
    ensure(!seen.has(stepNumber), '00539', { index, reason: 'stepNumber bị trùng' });
    seen.add(stepNumber);
    const title = cleanString(it.title, { min: 1, max: 150 });
    ensure(title, '00539', { index, reason: 'Thiếu title' });
    const description = cleanString(it.description, { min: 1, max: 2000 });
    ensure(description, '00539', { index, reason: 'Thiếu description' });
    steps.push({ stepNumber, title, description });
  }
  return steps;
}

/** Số nguyên trong [min, max]; undefined/null/'' => null (không đổi / dùng mặc định của DB). */
function optionalInt(v, min, max) {
  if (v === undefined || v === null || v === '') return null;
  const n = Number(v);
  ensure(Number.isInteger(n) && n >= min && n <= max, '00005');
  return n;
}

/** POST recipe/ {name, description, cookingTimeMinutes?, servings?, steps, ingredients?} */
export async function createRecipe(ctx, body = {}) {
  const name = cleanString(body.name, { min: 1, max: 150 });
  ensure(name, '00351');
  const description = cleanString(body.description, { min: 1, max: 2000 });
  ensure(description, '00352');
  const cookingTimeMinutes = optionalInt(body.cookingTimeMinutes, 0, 1440) ?? 0;
  const servings = optionalInt(body.servings, 1, 100) ?? 1;
  const groupId = requireMember(ctx, '00096');
  const steps = parseSteps(body.steps);

  const id = await withTx(async (db) => {
    const ingredients = body.ingredients !== undefined ? await resolveIngredients(db, groupId, body.ingredients) : [];
    const { rows } = await db.query(
      `INSERT INTO recipes (group_id, created_by, name, description, cooking_time_minutes, servings)
       VALUES ($1, $2, $3, $4, $5, $6) RETURNING id`,
      [groupId, ctx.userId, name, description, cookingTimeMinutes, servings],
    );
    await saveIngredients(db, groupId, rows[0].id, ingredients);
    await saveSteps(db, rows[0].id, steps);
    await audit(db, ctx, 'recipe.create', 'recipe', rows[0].id, { name });
    return rows[0].id;
  });
  return result('00357', { recipe: await loadRecipe({ query }, groupId, id) });
}

/** Người tạo hoặc trưởng nhóm mới được sửa/xóa (created_by là bổ sung thiết kế của báo cáo). */
function assertCanModify(ctx, recipe) {
  if (recipe.created_by !== ctx.userId && ctx.groupRole !== 'leader') throw new AppError('00533');
}

/**
 * PUT recipe/:recipeId {newName?, newDescription?, newCookingTimeMinutes?, newServings?, newSteps?, newIngredients?}
 */
export async function updateRecipe(ctx, rawRecipeId, body = {}) {
  const recipeId = toId(rawRecipeId);
  ensure(recipeId, '00359');
  const keys = ['newName', 'newDescription', 'newCookingTimeMinutes', 'newServings', 'newSteps', 'newIngredients'];
  ensure(keys.some((k) => body[k] !== undefined), '00163');

  let newDescription = null;
  if (body.newDescription !== undefined) {
    newDescription = cleanString(body.newDescription, { min: 1, max: 2000 });
    ensure(newDescription, '00352');
  }
  let newName = null;
  if (body.newName !== undefined) {
    newName = cleanString(body.newName, { min: 1, max: 150 });
    ensure(newName, '00351');
  }
  const newCookingTimeMinutes = optionalInt(body.newCookingTimeMinutes, 0, 1440);
  const newServings = optionalInt(body.newServings, 1, 100);
  const newSteps = body.newSteps !== undefined ? parseSteps(body.newSteps) : null;
  const groupId = requireMember(ctx, '00096');

  await withTx(async (db) => {
    const recipe = (await db.query('SELECT * FROM recipes WHERE id = $1 AND group_id = $2 FOR UPDATE', [recipeId, groupId])).rows[0];
    ensure(recipe, '00365');
    assertCanModify(ctx, recipe);
    const sets = ['updated_at = now()'];
    const params = [recipeId];
    const push = (col, v) => {
      params.push(v);
      sets.push(`${col} = $${params.length}`);
    };
    if (newName) push('name', newName);
    if (newDescription) push('description', newDescription);
    if (newCookingTimeMinutes !== null) push('cooking_time_minutes', newCookingTimeMinutes);
    if (newServings !== null) push('servings', newServings);
    await db.query(`UPDATE recipes SET ${sets.join(', ')} WHERE id = $1`, params);
    if (body.newIngredients !== undefined) {
      await saveIngredients(db, groupId, recipeId, await resolveIngredients(db, groupId, body.newIngredients));
    }
    if (newSteps !== null) {
      await saveSteps(db, recipeId, newSteps);
    }
    await audit(db, ctx, 'recipe.update', 'recipe', recipeId, { newName });
  });
  return result('00370', { recipe: await loadRecipe({ query }, groupId, recipeId) });
}

/** DELETE recipe/:recipeId */
export async function deleteRecipe(ctx, rawRecipeId) {
  const recipeId = toId(rawRecipeId);
  ensure(recipeId, '00359');
  const groupId = requireMember(ctx, '00096');
  await withTx(async (db) => {
    const recipe = (await db.query('SELECT * FROM recipes WHERE id = $1 AND group_id = $2 FOR UPDATE', [recipeId, groupId])).rows[0];
    ensure(recipe, '00365');
    assertCanModify(ctx, recipe);
    await db.query('DELETE FROM recipes WHERE id = $1', [recipeId]);
    await audit(db, ctx, 'recipe.delete', 'recipe', recipeId, { name: recipe.name });
  });
  return result('00376');
}

/** GET recipe/?foodId&q&page&limit - Tìm kiếm công thức (theo nguyên liệu hoặc từ khóa). */
export async function listRecipes(ctx, q = {}) {
  const groupId = requireMember(ctx, '00096');
  const p = parsePage(q, { defaultLimit: 20 });
  const params = [groupId];
  const where = ['r.group_id = $1'];
  if (q.foodId !== undefined) {
    const foodId = toId(q.foodId);
    ensure(foodId, '00022');
    params.push(foodId);
    where.push(`EXISTS (SELECT 1 FROM recipe_ingredients ri WHERE ri.recipe_id = r.id AND ri.food_id = $${params.length})`);
  }
  if (isPresent(q.q)) {
    params.push(`%${String(q.q).trim()}%`);
    where.push(`(r.name ILIKE $${params.length} OR r.description ILIKE $${params.length})`);
  }
  const w = where.join(' AND ');
  const total = (await query(`SELECT count(*)::int AS n FROM recipes r WHERE ${w}`, params)).rows[0].n;
  const { rows } = await query(`${RECIPE_SELECT} WHERE ${w} ORDER BY r.updated_at DESC LIMIT ${p.limit} OFFSET ${p.offset}`, params);
  const recipeIds = rows.map((r) => r.id);
  const [ings, steps] = await Promise.all([loadIngredients({ query }, recipeIds), loadSteps({ query }, recipeIds)]);
  return result('00378', {
    recipes: rows.map((r) => mapRecipeToDto(r, ings.get(r.id), steps.get(r.id))),
    ...pageMeta(p, total),
  });
}

/** GET recipe/:recipeId/ */
export async function getRecipe(ctx, rawId) {
  const id = toId(rawId);
  ensure(id, '00359');
  const groupId = requireMember(ctx, '00096');
  const recipe = await loadRecipe({ query }, groupId, id);
  ensure(recipe, '00365');
  return result('00378', { recipe });
}

/**
 * GET recipe/suggest/?onlyCookable=true&limit=20 - Gợi ý món từ tủ lạnh (UC09).
 * Ưu tiên: nấu được ngay > dùng nhiều nguyên liệu sắp hết hạn > tỉ lệ nguyên liệu sẵn có.
 */
export async function suggestRecipes(ctx, q = {}) {
  const groupId = requireMember(ctx, '00096');
  const limit = Math.min(50, Math.max(1, Number.parseInt(q.limit, 10) || 20));
  const db = { query };
  const { rows } = await query(`${RECIPE_SELECT} WHERE r.group_id = $1`, [groupId]);
  const reqs = await loadRecipeRequirements(db, groupId, rows.map((r) => r.id));
  const stock = await loadFridgeStock(db, groupId);

  let suggestions = rows.map((r) => {
    const ingredients = compareWithStock(reqs.get(r.id) ?? [], stock);
    const available = ingredients.filter((i) => i.enough).length;
    const expiring = ingredients.filter((i) => i.enough && i.expiringSoon).map((i) => i.food.name);
    return {
      recipe: mapRecipeToDto(r, [], []),
      totalIngredients: ingredients.length,
      availableIngredients: available,
      canCook: ingredients.length > 0 && available === ingredients.length,
      expiringIngredients: expiring,
      missing: ingredients.filter((i) => !i.enough),
      ingredients,
    };
  });
  if (q.onlyCookable === 'true') suggestions = suggestions.filter((s) => s.canCook);
  suggestions.sort(
    (a, b) =>
      Number(b.canCook) - Number(a.canCook) ||
      b.expiringIngredients.length - a.expiringIngredients.length ||
      b.availableIngredients / (b.totalIngredients || 1) - a.availableIngredients / (a.totalIngredients || 1),
  );
  return result('00530', { suggestions: suggestions.slice(0, limit) });
}
