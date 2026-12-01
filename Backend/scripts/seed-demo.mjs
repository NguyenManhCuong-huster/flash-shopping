/**
 * Tạo dữ liệu mẫu cho demo: 2 người dùng cùng một gia đình, thực phẩm, tủ lạnh (theo lô), phiên đi chợ,
 * công thức (có bước làm), kế hoạch bữa ăn, chế độ ăn đặc biệt và lịch sử mua/dùng (cho thống kê).
 * Đi qua API thật nên dữ liệu đúng nghiệp vụ. Chạy lại an toàn: bỏ qua nếu tài khoản demo đã tồn tại.
 *
 *   node scripts/seed-demo.mjs
 */
import pg from 'pg';

const API = process.env.API_URL || 'http://localhost:3001';
const DB = process.env.DATABASE_URL || 'postgres://dicho:dicho@localhost:5433/dicho';
const PASSWORD = 'Demo@123';
const USERS = [
  { email: 'demo@dicho.local', name: 'Nguyễn Văn Minh', username: 'minh' },
  { email: 'lan@dicho.local', name: 'Trần Thị Lan', username: 'lan_tran' },
];

async function call(method, path, body, token, headers = {}) {
  const res = await fetch(API + path, {
    method,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}), ...headers },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const j = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(`${method} ${path} -> ${j.code} ${j.message}`);
  return j.data;
}

const day = (n) => new Date(Date.now() + n * 86400_000).toISOString().slice(0, 10);
let keySeq = 0;
const idem = () => ({ 'Idempotency-Key': `seed-${Date.now()}-${++keySeq}` });

const db = new pg.Client({ connectionString: DB });
await db.connect();

const exists = await db.query('SELECT 1 FROM users WHERE lower(email) = $1', [USERS[0].email]);
if (exists.rowCount) {
  console.log('Dữ liệu demo đã có sẵn.');
  await db.end();
  process.exit(0);
}

// ---------- Tài khoản ----------
const tokens = [];
for (const u of USERS) {
  await call('POST', '/user', { username: u.username, email: u.email, password: PASSWORD, name: u.name, language: 'vi', timezone: 'Asia/Ho_Chi_Minh' });
  await db.query('UPDATE users SET email_verified_at = now() WHERE lower(email) = $1', [u.email]);
  const login = await call('POST', '/user/login', { username: u.username, password: PASSWORD });
  tokens.push(login.accessToken);
}
const [minh, lan] = tokens;

// ---------- Nhóm ----------
await call('POST', '/user/group', { name: 'Gia đình nhà Minh' }, minh);
await call('POST', '/user/group/add', { username: 'lan_tran' }, minh);

// ---------- Thực phẩm ----------
const foods = [
  ['Thịt bò', 'Thịt', 'kg'], ['Thịt lợn', 'Thịt', 'kg'], ['Ức gà', 'Thịt', 'kg'], ['Cá hồi', 'Cá & hải sản', 'kg'], ['Tôm', 'Cá & hải sản', 'kg'],
  ['Trứng gà', 'Trứng & sữa', 'quả'], ['Sữa tươi', 'Trứng & sữa', 'lít'], ['Cà chua', 'Rau củ', 'kg'], ['Cà rốt', 'Rau củ', 'củ'],
  ['Hành lá', 'Rau củ', 'bó'], ['Rau muống', 'Rau củ', 'bó'], ['Khoai tây', 'Rau củ', 'kg'], ['Hành tây', 'Rau củ', 'củ'],
  ['Táo', 'Trái cây', 'kg'], ['Chuối', 'Trái cây', 'quả'], ['Nước mắm', 'Gia vị', 'chai'], ['Gạo', 'Đồ khô', 'kg'], ['Đậu phụ', 'Khác', 'cái'],
];
for (const [name, cat, unit] of foods) await call('POST', '/food', { name, foodCategoryName: cat, unitName: unit }, minh);
const foodId = Object.fromEntries((await call('GET', '/food?limit=100', undefined, minh)).foods.map((f) => [f.name, f.id]));

// ---------- Tủ lạnh (mỗi lần thêm là một lô; vài lô sắp hết hạn / đã hết hạn để có thông báo) ----------
const fridge = [
  ['Thịt bò', 0.8, '2', 'freezer'], ['Ức gà', 0.5, '1', 'cool'], ['Cá hồi', 0.4, '4', 'freezer'], ['Trứng gà', 10, '12', 'cool'],
  ['Trứng gà', 6, '3', 'cool'], ['Sữa tươi', 1, '3', 'cool'], ['Cà rốt', 4, '7', 'cool'], ['Khoai tây', 1.5, '14', 'other'],
  ['Hành tây', 3, '20', 'other'], ['Táo', 1, '6', 'cool'], ['Nước mắm', 1, '180', 'other'], ['Gạo', 5, '120', 'other'], ['Đậu phụ', 2, '1', 'cool'],
];
for (const [foodName, quantity, useWithin, location] of fridge) {
  await call('POST', '/fridge', { foodName, quantity, useWithin, location }, lan);
}
await call('POST', '/fridge', { foodName: 'Chuối', quantity: 4, useWithin: '1' }, lan);
await db.query(`UPDATE fridge_items fi SET use_within = now() - interval '1 day'
                  FROM foods f WHERE f.id = fi.food_id AND f.name = 'Chuối'`);

// ---------- Công thức (bước làm + nguyên liệu) ----------
const recipes = [
  { by: minh, name: 'Bò hầm cà rốt', description: 'Món hầm mềm, đậm vị cho bữa tối cả nhà',
    steps: ['Thịt bò cắt miếng vuông, ướp nước mắm, hành tây 20 phút', 'Phi thơm hành, xào săn thịt bò', 'Thêm cà chua, nước, hầm lửa nhỏ 60 phút', 'Cho cà rốt, khoai tây vào hầm thêm 20 phút', 'Rắc hành lá, nêm vừa ăn'],
    ingredients: [['Thịt bò', 0.5], ['Cà rốt', 2], ['Khoai tây', 0.5], ['Cà chua', 0.3], ['Hành lá', 1]] },
  { by: lan, name: 'Trứng chiên cà chua', description: 'Món nhanh 10 phút',
    steps: ['Đánh tan 3 quả trứng với chút nước mắm', 'Xào cà chua cho mềm', 'Đổ trứng vào, đảo nhẹ đến khi chín'],
    ingredients: [['Trứng gà', 3], ['Cà chua', 0.2], ['Hành lá', 1]] },
  { by: minh, name: 'Cá hồi áp chảo', description: 'Giàu omega-3, ăn kèm khoai tây',
    steps: ['Ướp cá với muối tiêu 10 phút', 'Áp chảo mặt da 4 phút, lật mặt 2 phút', 'Khoai tây luộc, dằm cùng bơ'],
    ingredients: [['Cá hồi', 0.3], ['Khoai tây', 0.3]] },
  { by: minh, name: 'Rau muống xào tỏi', description: 'Món rau quen thuộc',
    steps: ['Nhặt rau, rửa sạch, để ráo', 'Phi tỏi thơm, xào rau lửa lớn', 'Nêm nước mắm vừa ăn'],
    ingredients: [['Rau muống', 1], ['Nước mắm', null]] },
  { by: minh, name: 'Đậu phụ sốt cà chua', description: 'Món chay đơn giản',
    steps: ['Cắt đậu miếng vừa, rán vàng', 'Xào cà chua thành sốt, nêm nước mắm', 'Cho đậu vào rim 5 phút, rắc hành lá'],
    ingredients: [['Đậu phụ', 2], ['Cà chua', 0.3], ['Hành lá', 1]] },
  { by: lan, name: 'Ức gà luộc', description: 'Ít dầu mỡ, hợp người ăn kiêng',
    steps: ['Luộc ức gà với gừng 15 phút', 'Để nguội, xé sợi, ăn kèm rau'],
    ingredients: [['Ức gà', 0.3]] },
  { by: minh, name: 'Thịt lợn rang', description: 'Món mặn ăn cơm',
    steps: ['Thái thịt lợn miếng mỏng', 'Rang thịt đến khi xém cạnh, nêm nước mắm, hành tây'],
    ingredients: [['Thịt lợn', 0.4], ['Hành tây', 1], ['Nước mắm', null]] },
];
const recipeIds = {};
for (const r of recipes) {
  const d = await call('POST', '/recipe', {
    name: r.name, description: r.description,
    steps: r.steps.map((s, i) => ({ stepNumber: i + 1, title: `Bước ${i + 1}`, description: s })),
    ingredients: r.ingredients.map(([n, quantity]) => ({ foodId: foodId[n], ...(quantity == null ? {} : { quantity }) })),
  }, r.by);
  recipeIds[r.name] = d.recipe.id;
}

// ---------- Kế hoạch bữa ăn tuần này (mỗi bữa gắn một công thức) ----------
const plans = [
  [0, 'tối', 'Bò hầm cà rốt'], [0, 'sáng', 'Trứng chiên cà chua'], [1, 'trưa', 'Đậu phụ sốt cà chua'], [1, 'tối', 'Cá hồi áp chảo'],
  [2, 'tối', 'Rau muống xào tỏi'], [3, 'trưa', 'Ức gà luộc'], [-2, 'tối', 'Thịt lợn rang'], [-5, 'tối', 'Thịt lợn rang'],
];
for (const [offset, name, recipe] of plans) await call('POST', '/meal', { recipeId: recipeIds[recipe], timestamp: day(offset), name }, minh);

// ---------- Phiên đi chợ ----------
const S = (id, rest = '') => `/shopping/sessions/${id}${rest}`;
async function newSession(body, items) {
  const s = await call('POST', '/shopping/sessions', body, minh);
  const ids = {};
  for (const [foodName, quantity] of items) {
    const d = await call('POST', S(s.sessionId, '/items'), { sessionId: s.sessionId, foodName, quantity }, minh);
    ids[foodName] = d.item.id;
  }
  return { sessionId: s.sessionId, ids };
}

// 1) Đã đi chợ xong: Lan xác nhận đã mua hết rồi nhập từng món vào tủ lạnh (có lịch sử mua + thông báo hoàn tất)
const done = await newSession(
  { name: 'Đi chợ cuối tuần', assignToUsername: 'lan_tran', note: 'Chợ Hôm' },
  [['Thịt lợn', 1], ['Tôm', 0.5], ['Rau muống', 2], ['Chuối', 6]],
);
await call('POST', S(done.sessionId, '/purchases'), {
  sessionId: done.sessionId, items: Object.values(done.ids).map((itemId) => ({ itemId })),
}, lan, idem());
await call('POST', '/fridge/items/from-purchase', {
  sessionId: done.sessionId,
  items: Object.entries(done.ids).map(([name, itemId]) => ({
    itemId, useWithin: name === 'Rau muống' ? '2' : '5', location: name === 'Tôm' ? 'freezer' : 'cool',
  })),
}, lan, idem());

// 2) Đang mở, giao cho Lan, đã mua táo (mua 1.2 kg) nhưng chưa nhập tủ lạnh
const open = await newSession(
  { name: 'Đi chợ hôm nay', assignToUsername: 'lan_tran', note: 'Mua thêm nguyên liệu bò hầm' },
  [['Cà chua', 0.5], ['Hành lá', 2], ['Sữa tươi', 2], ['Táo', 1]],
);
await call('POST', S(open.sessionId, '/purchases'), {
  sessionId: open.sessionId, items: [{ itemId: open.ids['Táo'], purchasedQuantity: 1.2 }],
}, lan, idem());

// 3) Chưa giao cho ai
await newSession({ name: 'Siêu thị cuối tháng' }, [['Gạo', 5], ['Nước mắm', 1]]);

// ---------- Thực đơn đặc biệt: Minh theo chế độ ăn tiểu đường ----------
await call('PUT', '/diet/me', { profiles: ['tieu_duong'], note: 'Đường huyết hơi cao' }, minh);

// ---------- Tiêu thụ / bỏ đi (cho thống kê) ----------
const items = (await call('GET', '/fridge?limit=100', undefined, lan)).items;
const byName = {};
for (const i of items) byName[i.food.name] ??= i;
const consume = async (name, quantity, type = 'consume') => {
  const it = byName[name];
  if (it) await call('POST', '/fridge/consume', { itemId: it.id, quantity, type }, lan);
};
await consume('Thịt lợn', 0.6);
await consume('Rau muống', 1);
await consume('Trứng gà', 4);
await consume('Gạo', 1);
await consume('Tôm', 0.1, 'discard');

// Lùi thời gian một phần lịch sử để biểu đồ thống kê có nhiều ngày
await db.query(`UPDATE stock_events SET occurred_at = occurred_at - (random() * interval '10 days')
                 WHERE group_id = (SELECT group_id FROM group_members gm JOIN users u ON u.id = gm.user_id WHERE u.email = $1)`, [USERS[0].email]);

// Gợi ý chủ động cho trưởng nhóm
await call('POST', '/ai/suggestion/refresh', undefined, minh);

await db.end();
console.log('Đã tạo dữ liệu demo.');
for (const u of USERS) console.log(`  ${u.username} / ${PASSWORD}  (${u.email})`);
