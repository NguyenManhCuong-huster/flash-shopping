import assert from 'node:assert/strict';
import { test } from 'node:test';
import { pool } from '../src/db/pool.js';
import { addPurchasedItemsToFridge } from '../src/modules/shopping/shopping.service.js';

test('adding a purchased item is validated and idempotent', async (t) => {
  const keys = new Map();
  const item = {
    id: 21, food_id: 31, food_name: 'Carrot', unit_name: 'kg', category_name: 'Vegetable',
    status: 'bought', quantity: 3, purchased_quantity: 2.5, purchased_at: new Date('2026-01-01T00:00:00Z'),
  };
  let inserted;
  let stockEvents = 0;
  let claimedKey;
  const client = {
    release() {},
    async query(sql, params = []) {
      if (sql === 'BEGIN') return {};
      if (sql === 'COMMIT') { claimedKey = undefined; return {}; }
      if (sql === 'ROLLBACK') { if (claimedKey) keys.delete(claimedKey); claimedKey = undefined; return {}; }
      if (sql.includes('INSERT INTO idempotency_keys')) {
        const [userId, key, requestHash] = params;
        if (keys.has(key)) return { rowCount: 0 };
        keys.set(key, { user_id: userId, endpoint: 'fridge.from-purchase', request_hash: requestHash });
        claimedKey = key;
        return { rowCount: 1 };
      }
      if (sql.includes('SELECT * FROM idempotency_keys')) return { rows: [keys.get(params[1])] };
      if (sql.includes('FROM shopping_items si')) {
        return { rows: params[2] === item.id ? [item] : [{ ...item, id: params[2], status: 'pending' }] };
      }
      if (sql.includes('INSERT INTO fridge_items')) {
        assert.equal(inserted, undefined, 'must not insert a duplicate fridge item');
        inserted = params;
        return { rows: [{ id: 41, quantity: params[4], use_within: params[5] }] };
      }
      if (sql.includes('UPDATE shopping_items')) { item.status = 'in_fridge'; return {}; }
      if (sql.includes('INSERT INTO stock_events')) { stockEvents += 1; return {}; }
      if (sql.includes('UPDATE idempotency_keys')) {
        keys.get(params[1]).response = JSON.parse(params[2]);
        return {};
      }
      throw new Error(`Unexpected SQL: ${sql}`);
    },
  };
  t.mock.method(pool, 'connect', async () => client);
  t.mock.method(pool, 'query', async (sql) => {
    assert.match(sql, /FROM shopping_sessions ss/);
    return { rows: [] };
  });
  t.mock.method(globalThis, 'setTimeout', () => 0);
  let now = Date.parse('2026-01-01T00:00:00Z');
  t.mock.method(Date, 'now', () => now);

  const ctx = { userId: 1, groupId: 2, timezone: 'Asia/Ho_Chi_Minh' };
  const body = { sessionId: 11, itemId: 21, useWithin: '7', location: 'cool', note: '  fresh  ' };
  const key = 'fridge-key-1';

  const first = await addPurchasedItemsToFridge(ctx, body, key);
  assert.equal(first.code, '00202');
  assert.equal(first.data.replayed, false);
  assert.equal(first.data.item.quantity, 2.5);
  assert.equal(first.data.item.fridgeItemId, 41);
  assert.deepEqual(inserted.slice(0, 5), [2, 31, 21, 'shopping-session:11', 2.5]);
  assert.equal(inserted[5].toISOString(), '2026-01-08T00:00:00.000Z');
  assert.equal(inserted[6], 'cool');
  assert.equal(inserted[7], 'fresh');
  assert.equal(item.status, 'in_fridge');
  assert.equal(stockEvents, 1);

  now += 60_000;
  const replay = await addPurchasedItemsToFridge(ctx, body, key);
  assert.equal(replay.data.replayed, true);
  assert.equal(replay.data.item.fridgeItemId, 41);
  assert.equal(stockEvents, 1);

  await assert.rejects(addPurchasedItemsToFridge(ctx, { ...body, useWithin: '8' }, key), { code: '00512' });
  await assert.rejects(addPurchasedItemsToFridge(ctx, body, 'fridge-key-2'), { code: '00514' });
  await assert.rejects(addPurchasedItemsToFridge(ctx, { ...body, itemId: 22 }, 'fridge-key-3'), { code: '00514' });
  await assert.rejects(addPurchasedItemsToFridge(ctx, { ...body, useWithin: 'invalid' }, 'fridge-key-4'), { code: '00513' });
});
