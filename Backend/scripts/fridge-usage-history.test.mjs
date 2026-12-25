import assert from 'node:assert/strict';
import { test } from 'node:test';
import { pool } from '../src/db/pool.js';
import { consumeItem, getById } from '../src/modules/fridge/fridge.service.js';

const ctx = { userId: 1, groupId: 2 };
const item = {
  id: 41, group_id: 2, food_id: 31, food_name: 'Carrot',
  category_id: 1, category_name: 'Vegetable', unit_id: 1, unit_name: 'kg',
  quantity: 3, version: 1, use_within: new Date('2030-01-01T00:00:00Z'),
};

test('consumption stores the item and remaining quantity in the stock transaction', async (t) => {
  let stockParams;
  const statements = [];
  const client = {
    release() {},
    async query(sql, params = []) {
      statements.push(sql);
      if (sql.includes('FROM fridge_items fi')) return { rows: [item] };
      if (sql.includes('INSERT INTO stock_events')) stockParams = params;
      return { rows: [] };
    },
  };
  t.mock.method(pool, 'connect', async () => client);
  t.mock.method(pool, 'query', async () => ({ rows: [{ ...item, quantity: 1.75 }] }));

  const partial = await consumeItem(ctx, { itemId: 41, quantity: 1.25, version: 1 });
  assert.equal(partial.data.remaining, 1.75);
  assert.equal(stockParams[5], 'consume');
  assert.equal(stockParams[6], 1.25);
  assert.equal(stockParams[10], 41);
  assert.equal(stockParams[11], 1.75);
  assert.equal(statements.at(-1), 'COMMIT');

  const depleted = await consumeItem(ctx, { itemId: 41, quantity: 3, version: 1 });
  assert.equal(depleted.data.depleted, true);
  assert.equal(stockParams[11], 0);
  assert.ok(statements.some((sql) => sql.includes('DELETE FROM fridge_items')));
});

test('detail returns only this group and item usage in newest-first order', async (t) => {
  const occurredAt = new Date('2026-01-01T12:00:00Z');
  t.mock.method(pool, 'query', async (sql, params) => {
    if (sql.includes('FROM fridge_items fi')) {
      assert.deepEqual(params, [41, 2]);
      return { rows: [item] };
    }
    assert.deepEqual(params, [2, 41]);
    assert.match(sql, /type = 'consume'/);
    assert.match(sql, /ORDER BY occurred_at DESC, id DESC/);
    return { rows: [{ quantity: 1.25, remaining_quantity: 1.75, unit_name: 'kg', occurred_at: occurredAt }] };
  });
  const detail = await getById(ctx, 41);
  assert.deepEqual(detail.data.item.usageHistory, [
    { quantity: 1.25, remainingQuantity: 1.75, unitName: 'kg', occurredAt },
  ]);
});

test('a failed history insert rolls back consumption', async (t) => {
  const statements = [];
  const client = {
    release() {},
    async query(sql) {
      statements.push(sql);
      if (sql.includes('FROM fridge_items fi')) return { rows: [item] };
      if (sql.includes('INSERT INTO stock_events')) throw new Error('history unavailable');
      return { rows: [] };
    },
  };
  t.mock.method(pool, 'connect', async () => client);

  await assert.rejects(consumeItem(ctx, { itemId: 41, quantity: 1, version: 1 }), /history unavailable/);
  assert.ok(statements.some((sql) => sql.includes('UPDATE fridge_items')));
  assert.equal(statements.at(-1), 'ROLLBACK');
});
