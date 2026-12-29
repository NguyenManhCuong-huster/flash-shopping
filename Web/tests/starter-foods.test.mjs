import assert from 'node:assert/strict';
import { STARTER_FOODS, importStarterFoods } from '../src/lib/starterFoods.ts';

const names = new Set();
const writes = [];
const deps = {
  categories: async () => [...new Set(STARTER_FOODS.map((x) => x[1]))].map((name) => ({ name })),
  units: async () => [...new Set(STARTER_FOODS.map((x) => x[2]))].map((name) => ({ name })),
  find: async (name) => ({ foods: names.has(name) ? [{ name }] : [], totalPages: 1 }),
  create: async (fields) => {
    names.add(fields.name);
    writes.push(fields);
  },
};

let r = await importStarterFoods(STARTER_FOODS, deps);
assert.equal(r.created.length, 24);
assert.equal(r.failed.length, 0);

r = await importStarterFoods(STARTER_FOODS, deps);
assert.equal(r.skipped.length, 24);
assert.equal(writes.length, 24);
assert.deepEqual(Object.keys(writes[0]).sort(), ['foodCategoryName', 'name', 'unitName']);

r = await importStarterFoods([STARTER_FOODS[0]], {
  ...deps,
  find: async (n, p) => ({ foods: [{ name: p === 2 ? n : 'Gạo lứt' }], totalPages: 2 }),
});
assert.equal(r.skipped.length, 1);

r = await importStarterFoods(STARTER_FOODS.slice(0, 2), {
  ...deps,
  find: async () => ({ foods: [], totalPages: 1 }),
  create: async () => {
    throw { code: '00151' };
  },
});
assert.equal(r.skipped.length, 2);

let attempts = 0;
r = await importStarterFoods(STARTER_FOODS.slice(0, 3), {
  ...deps,
  find: async () => ({ foods: [], totalPages: 1 }),
  create: async () => {
    attempts++;
    throw { network: true, message: 'Disconnected' };
  },
});
assert.equal(attempts, 1);
assert.equal(r.failed.length, 3);

r = await importStarterFoods([STARTER_FOODS[0]], { ...deps, categories: async () => [] });
assert.equal(r.failed.length, 1);
assert.equal(writes.length, 24);

console.log('PASS: create 24, repeat skips, field whitelist, paginated lookup, concurrent duplicate, network stop, missing catalogue');
