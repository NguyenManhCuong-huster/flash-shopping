/**
 * Kiểm thử end-to-end các nghiệp vụ chính + phân quyền + cách ly dữ liệu nhóm.
 * Chạy khi stack đang chạy:  node scripts/smoke.mjs
 *   API_URL (mặc định http://localhost:3001), MAILPIT_URL (mặc định http://localhost:8025)
 */
const BASE = process.env.API_URL || 'http://localhost:3001';
const MAIL = process.env.MAILPIT_URL || 'http://localhost:8025';
const ADMIN = { username: process.env.ADMIN_USERNAME || 'admin', password: process.env.ADMIN_PASSWORD || 'Admin@123' };

let passed = 0;
let failed = 0;
const sfx = Date.now().toString(36).slice(-5);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function call(method, path, { token, body, headers = {} } = {}) {
  const res = await fetch(BASE + path, {
    method,
    headers: {
      ...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...headers,
    },
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  const j = await res.json().catch(() => null);
  return { status: res.status, code: j?.code, data: j?.data, message: j?.message };
}

function expect(name, r, code, check) {
  const ok = r.code === code && (!check || check(r.data));
  if (ok) {
    passed += 1;
    console.log(`  ✓ ${name} [${code}]`);
  } else {
    failed += 1;
    console.log(`  ✗ ${name}: cần ${code}, nhận ${r.code} (${r.status}) ${r.message ?? ''} ${JSON.stringify(r.data)?.slice(0, 400) ?? ''}`);
  }
  return r;
}
const section = (t) => console.log(`\n== ${t}`);

async function otpFor(email) {
  for (let i = 0; i < 20; i++) {
    const res = await fetch(`${MAIL}/api/v1/search?query=${encodeURIComponent(`to:"${email}"`)}`);
    const j = await res.json();
    const m = j.messages?.[0];
    const code = m?.Subject?.match(/(\d{6})/)?.[1];
    if (code) return code;
    await sleep(300);
  }
  throw new Error(`Không thấy email OTP cho ${email}`);
}

async function newUser(label) {
  const email = `${label}.${sfx}@test.local`;
  const username = `${label}${sfx}`.slice(0, 14);
  const reg = await call('POST', '/user', { body: { username, email, password: 'secret123', name: `Người ${label}`, language: 'vi', timezone: 'Asia/Ho_Chi_Minh' } });
  const code = await otpFor(email);
  await call('POST', '/user/verify-email', { body: { code, token: reg.data.confirmToken } });
  const login = await call('POST', '/user/login', { body: { username, password: 'secret123' } });
  return { email, username, token: login.data.accessToken, refresh: login.data.refreshToken };
}

async function main() {
  console.log(`API ${BASE} | hậu tố ${sfx}`);

  section('UC01 Xác thực');
  const emailA = `lead.${sfx}@test.local`;
  const userA = `lead${sfx}`;
  expect('Đăng ký thiếu username', await call('POST', '/user', { body: { email: emailA, password: 'secret123', name: 'Abcd' } }), '00005');
  expect('Đăng ký username sai định dạng', await call('POST', '/user', { body: { username: 'a b', email: emailA, password: 'secret123', name: 'Abcd' } }), '00029');
  expect('Đăng ký email sai', await call('POST', '/user', { body: { username: userA, email: 'abc', password: 'secret123', name: 'Abcd' } }), '00026');
  expect('Đăng ký mật khẩu ngắn', await call('POST', '/user', { body: { username: userA, email: emailA, password: '123', name: 'Abcd' } }), '00027');
  const regA = expect('Đăng ký', await call('POST', '/user', { body: { username: userA, email: emailA, password: 'secret123', name: 'Trưởng nhóm A' } }), '00035');
  expect('Đăng ký trùng email', await call('POST', '/user', { body: { username: `x${sfx}`, email: emailA.toUpperCase(), password: 'secret123', name: 'Abcd' } }), '00032');
  expect('Đăng ký trùng username', await call('POST', '/user', { body: { username: userA, email: `y.${sfx}@test.local`, password: 'secret123', name: 'Abcd' } }), '00084');
  expect('Đăng nhập khi chưa xác minh', await call('POST', '/user/login', { body: { username: userA, password: 'secret123' } }), '00044');
  expect('Xác minh sai mã', await call('POST', '/user/verify-email', { body: { code: '000000', token: regA.data.confirmToken } }), '00054');
  const otp = await otpFor(emailA);
  expect('Xác minh đúng mã (OTP lấy từ Mailpit)', await call('POST', '/user/verify-email', { body: { code: otp, token: regA.data.confirmToken } }), '00058');
  expect('Đăng nhập sai mật khẩu', await call('POST', '/user/login', { body: { username: userA, password: 'wrongpass' } }), '00045');
  const loginA = expect('Đăng nhập bằng username', await call('POST', '/user/login', { body: { username: userA, password: 'secret123' } }), '00047');
  const A = { token: loginA.data.accessToken, refresh: loginA.data.refreshToken, username: userA };
  expect('Đổi tên hiển thị', await call('PUT', '/user', { token: A.token, body: { name: 'Trưởng nhóm An' } }), '00086');
  expect('Không có token', await call('GET', '/user'), '00006');
  expect('Token giả', await call('GET', '/user', { token: 'abc.def.ghi' }), '00011');
  expect('Làm mới token', await call('POST', '/user/refresh-token', { body: { refreshToken: A.refresh } }), '00065');
  expect('Dùng lại refresh token cũ (phát hiện tái sử dụng)', await call('POST', '/user/refresh-token', { body: { refreshToken: A.refresh } }), '00011');
  expect('Access token cũ bị thu hồi theo phiên', await call('GET', '/user', { token: A.token }), '00011');
  const relogin = await call('POST', '/user/login', { body: { username: userA, password: 'secret123' } });
  A.token = relogin.data.accessToken;
  expect('Đổi mật khẩu sai mật khẩu cũ', await call('POST', '/user/change-password', { token: A.token, body: { oldPassword: 'nopenope', newPassword: 'secret456' } }), '00072');

  section('UC01 Quên mật khẩu');
  const rs = expect('Gửi mã đặt lại mật khẩu', await call('POST', '/user/send-password-reset-code', { body: { email: emailA } }), '00048');
  expect('Gửi lại quá sớm', await call('POST', '/user/send-password-reset-code', { body: { email: emailA } }), '00024');
  expect('Đặt lại khi chưa xác minh mã', await call('POST', '/user/reset-password', { body: { email: emailA, token: rs.data.confirmToken, newPassword: 'secret789' } }), '00585');
  expect('Xác minh sai mã', await call('POST', '/user/verify-password-reset-code', { body: { code: '000000', token: rs.data.confirmToken } }), '00054');
  const rotp = await otpFor(emailA);
  expect('Xác minh đúng mã', await call('POST', '/user/verify-password-reset-code', { body: { code: rotp, token: rs.data.confirmToken } }), '00058');
  expect('Đặt lại mật khẩu', await call('POST', '/user/reset-password', { body: { email: emailA, token: rs.data.confirmToken, newPassword: 'secret789' } }), '00076');
  expect('Dùng lại token đặt lại', await call('POST', '/user/reset-password', { body: { email: emailA, token: rs.data.confirmToken, newPassword: 'secret000' } }), '00585');
  expect('Phiên cũ bị thu hồi sau khi đặt lại', await call('GET', '/user', { token: A.token }), '00011');
  expect('Mật khẩu cũ không dùng được', await call('POST', '/user/login', { body: { username: userA, password: 'secret123' } }), '00045');
  const relogin2 = expect('Đăng nhập bằng mật khẩu mới', await call('POST', '/user/login', { body: { username: userA, password: 'secret789' } }), '00047');
  A.token = relogin2.data.accessToken;

  const B = await newUser('mem');
  const C = await newUser('out');

  section('UC02 Nhóm gia đình');
  expect('B xem nhóm khi chưa có nhóm', await call('GET', '/user/group', { token: B.token }), '00096');
  expect('A tạo nhóm', await call('POST', '/user/group', { token: A.token, body: { name: 'Nhà A' } }), '00095');
  expect('A tạo nhóm lần 2', await call('POST', '/user/group', { token: A.token }), '00093');
  expect('A thêm B', await call('POST', '/user/group/add', { token: A.token, body: { username: B.username } }), '00102');
  expect('A thêm lại B', await call('POST', '/user/group/add', { token: A.token, body: { username: B.username } }), '00099');
  expect('A thêm user không tồn tại', await call('POST', '/user/group/add', { token: A.token, body: { username: 'khongtontai' } }), '00007');
  expect('B (thành viên) thêm C', await call('POST', '/user/group/add', { token: B.token, body: { username: C.username } }), '00104');
  expect('B xóa thành viên', await call('DELETE', '/user/group', { token: B.token, body: { username: A.username } }), '00104');
  expect('B xem nhóm', await call('GET', '/user/group', { token: B.token }), '00097', (d) => d.group.members.length === 2 && d.myRole === 'member');
  expect('C tạo nhóm riêng', await call('POST', '/user/group', { token: C.token }), '00095');
  expect('A rời nhóm khi còn thành viên', await call('POST', '/user/group/leave', { token: A.token }), '00501');

  section('UC11 Quản trị');
  const adm = await call('POST', '/user/login', { body: ADMIN });
  const AD = adm.data.accessToken;
  expect('Thành viên gọi API admin', await call('GET', '/admin/category', { token: A.token }), '00017');
  expect('Admin tạo category', await call('POST', '/admin/category', { token: AD, body: { name: `Test ${sfx}` } }), '00135');
  expect('Admin tạo category trùng', await call('POST', '/admin/category', { token: AD, body: { name: `test ${sfx}` } }), '00132');
  expect('Admin đổi tên category', await call('PUT', '/admin/category', { token: AD, body: { oldName: `Test ${sfx}`, newName: `Test2 ${sfx}` } }), '00141');
  expect('Admin xóa category', await call('DELETE', '/admin/category', { token: AD, body: { name: `Test2 ${sfx}` } }), '00144');
  expect('Admin xem log', await call('GET', '/admin/logs?limit=5', { token: AD }), '00109', (d) => d.logs.length > 0);

  section('Thực phẩm');
  const foods = [['Thịt bò', 'Thịt', 'kg'], ['Cà rốt', 'Rau củ', 'củ'], ['Cà chua', 'Rau củ', 'kg'], ['Hành lá', 'Rau củ', 'bó']];
  for (const [name, cat, unit] of foods) {
    expect(`A tạo ${name}`, await call('POST', '/food', { token: A.token, body: { name, foodCategoryName: cat, unitName: unit } }), '00160');
  }
  expect('Tạo trùng tên (không phân biệt hoa thường)', await call('POST', '/food', { token: A.token, body: { name: 'thịt bò', foodCategoryName: 'Thịt', unitName: 'kg' } }), '00151');
  expect('Danh mục không tồn tại', await call('POST', '/food', { token: A.token, body: { name: 'X', foodCategoryName: 'Không có', unitName: 'kg' } }), '00138');
  expect('B (thành viên) tạo thực phẩm', await call('POST', '/food', { token: B.token, body: { name: 'Trứng gà', foodCategoryName: 'Trứng & sữa', unitName: 'quả' } }), '00160');
  expect('B sửa thực phẩm (chỉ trưởng nhóm)', await call('PUT', '/food', { token: B.token, body: { name: 'Trứng gà', newName: 'Trứng' } }), '00104');
  expect('Danh sách thực phẩm nhóm A', await call('GET', '/food', { token: B.token }), '00146', (d) => d.total === 5);
  expect('C không thấy thực phẩm nhóm A', await call('GET', '/food', { token: C.token }), '00146', (d) => d.total === 0);
  expect('Admin xóa đơn vị đang được dùng', await call('DELETE', '/admin/unit', { token: AD, body: { unitName: 'kg' } }), '00564');
  expect('C tạo "Thịt bò" trong nhóm riêng', await call('POST', '/food', { token: C.token, body: { name: 'Thịt bò', foodCategoryName: 'Thịt', unitName: 'kg' } }), '00160');

  section('UC05 Tủ lạnh & tiêu thụ (theo lô)');
  const fi = expect('B thêm thịt bò', await call('POST', '/fridge', { token: B.token, body: { foodName: 'Thịt bò', quantity: 1, useWithin: '5', location: 'freezer' } }), '00202');
  const itemId = fi.data.item.id;
  const lot2 = expect('Thêm lô thứ hai cùng thực phẩm', await call('POST', '/fridge', { token: B.token, body: { foodName: 'Thịt bò', quantity: 0.5, useWithin: '10' } }), '00202');
  expect('Xem thịt bò: 2 lô', await call('GET', `/fridge/${encodeURIComponent('Thịt bò')}`, { token: B.token }), '00237', (d) => d.items.length === 2);
  expect('Lấy lô thứ hai ra khỏi tủ', await call('POST', '/fridge/remove', { token: B.token, body: { itemId: lot2.data.item.id } }), '00224');
  expect('Hạn dùng sai định dạng', await call('POST', '/fridge', { token: B.token, body: { foodName: 'Cà rốt', quantity: 1, useWithin: '2026-13-45' } }), '00191');
  expect('C xem thịt bò (nhóm C chưa có mục)', await call('GET', `/fridge/${encodeURIComponent('Thịt bò')}`, { token: C.token }), '00221');
  expect('C tiêu thụ mục của nhóm A (cách ly)', await call('POST', '/fridge/consume', { token: C.token, body: { itemId, quantity: 0.1 } }), '00213');
  expect('C xem mục theo id của nhóm A', await call('GET', `/fridge/item/${itemId}`, { token: C.token }), '00221');
  expect('Tiêu thụ 0.3', await call('POST', '/fridge/consume', { token: B.token, body: { itemId, quantity: 0.3, version: 1 } }), '00520', (d) => d.remaining === 0.7);
  expect('Version cũ => yêu cầu tải lại', await call('POST', '/fridge/consume', { token: A.token, body: { itemId, quantity: 0.1, version: 1 } }), '00523');
  expect('Tiêu thụ vượt tồn', await call('POST', '/fridge/consume', { token: A.token, body: { itemId, quantity: 5 } }), '00522');
  expect('Lượng âm', await call('POST', '/fridge/consume', { token: A.token, body: { itemId, quantity: -1 } }), '00521');
  expect('Hủy bỏ 0.2', await call('POST', '/fridge/consume', { token: A.token, body: { itemId, quantity: 0.2, type: 'discard' } }), '00520', (d) => d.remaining === 0.5);
  expect('Cập nhật số lượng', await call('PUT', '/fridge', { token: A.token, body: { itemId, newQuantity: 0.6, newNote: 'Hộp xanh' } }), '00216', (d) => d.item.quantity === 0.6);

  section('UC03 Phiên mua sắm');
  const S = (id, rest = '') => `/shopping/sessions/${id}${rest}`;
  expect('B tạo danh sách (không phải trưởng nhóm)', await call('POST', '/shopping/sessions', { token: B.token, body: { name: 'Đi chợ' } }), '00104');
  expect('Giao cho người nhóm khác', await call('POST', '/shopping/sessions', { token: A.token, body: { name: 'Đi chợ', assignToUsername: C.username } }), '00104');
  expect('Thiếu tên danh sách', await call('POST', '/shopping/sessions', { token: A.token, body: { name: '' } }), '00005');
  expect('Tên danh sách quá dài', await call('POST', '/shopping/sessions', { token: A.token, body: { name: 'x'.repeat(151) } }), '00239');
  const un = expect('Tạo danh sách chưa giao ai', await call('POST', '/shopping/sessions', { token: A.token, body: { name: 'Nháp' } }), '00249', (d) => d.session.assignedTo.id === null);
  expect('Xóa danh sách nháp', await call('DELETE', S(un.data.sessionId), { token: A.token, body: { sessionId: un.data.sessionId } }), '00275');
  const sl = expect('A tạo danh sách giao cho B', await call('POST', '/shopping/sessions', { token: A.token, body: { name: 'Đi chợ sáng', assignToUsername: B.username } }), '00249');
  const sessionId = sl.data.sessionId;
  const addItem = (token, foodName, quantity) => call('POST', S(sessionId, '/items'), { token, body: { sessionId, foodName, quantity } });
  const carrot = expect('Thêm cà rốt', await addItem(A.token, 'Cà rốt', 3), '00287');
  expect('Thêm thực phẩm chưa khai báo (thiếu danh mục)', await addItem(A.token, 'Không tồn tại', 1), '00149');
  expect('Thêm trùng thực phẩm trong phiên', await addItem(A.token, 'cà rốt', 1), '00151');
  const tomato = expect('Thêm cà chua', await addItem(A.token, 'Cà chua', 0.5), '00287');
  const carrotItem = carrot.data.item.id;
  const tomatoItem = tomato.data.item.id;
  expect('B thêm mục (không phải trưởng nhóm)', await addItem(B.token, 'Hành lá', 1), '00104');
  expect('C xem danh sách nhóm A', await call('GET', S(sessionId), { token: C.token }), '00260');
  expect('C không thấy phiên nhóm A', await call('GET', '/shopping/sessions', { token: C.token }), '00292', (d) => d.total === 0);
  expect('B xem danh sách được giao', await call('GET', '/shopping/sessions?assignedToMe=true', { token: B.token }), '00292', (d) => d.total === 1);

  section('UC04 Xác nhận mua, nhập tủ lạnh (giao dịch + khóa chống lặp)');
  const key = `k-${sfx}-0001`;
  const buy = (token, body, k) => call('POST', S(sessionId, '/purchases'), { token, body, headers: k ? { 'Idempotency-Key': k } : {} });
  const purchaseBody = { sessionId, items: [{ itemId: carrotItem, purchasedQuantity: 2.5 }] };
  expect('Thiếu Idempotency-Key', await buy(B.token, purchaseBody), '00511');
  expect('C xác nhận phiên nhóm A', await buy(C.token, purchaseBody, `c-${key}`), '00260');
  expect('B xác nhận đã mua cà rốt', await buy(B.token, purchaseBody, key), '00510', (d) => d.replayed === false && d.results[0].purchasedQuantity === 2.5);
  expect('Gửi lại cùng khóa => trả kết quả cũ', await buy(B.token, purchaseBody, key), '00510', (d) => d.replayed === true);
  expect('Cùng khóa, nội dung khác', await buy(B.token, { ...purchaseBody, items: [{ itemId: carrotItem, purchasedQuantity: 9 }] }, key), '00512');
  expect('Khóa mới, mặt hàng đã mua', await buy(B.token, purchaseBody, `${key}-x`), '00514');
  expect('Mua xong chưa tự vào tủ lạnh', await call('GET', `/fridge/${encodeURIComponent('Cà rốt')}`, { token: B.token }), '00221');
  const toFridge = (token, body, k) => call('POST', '/fridge/items/from-purchase', { token, body, headers: k ? { 'Idempotency-Key': k } : {} });
  const fkey = `f-${sfx}-0001`;
  const fridgeBody = { sessionId, itemId: carrotItem, useWithin: '7', location: 'cool' };
  expect('Nhập mặt hàng chưa mua vào tủ', await toFridge(B.token, { sessionId, itemId: tomatoItem, useWithin: '2' }, `${fkey}-t`), '00514');
  expect('Nhập cà rốt đã mua vào tủ lạnh', await toFridge(B.token, fridgeBody, fkey), '00202', (d) => d.replayed === false && d.item.quantity === 2.5);
  expect('Gửi lại cùng khóa', await toFridge(B.token, fridgeBody, fkey), '00202', (d) => d.replayed === true);
  expect('Khóa mới, mặt hàng đã ở trong tủ', await toFridge(B.token, fridgeBody, `${fkey}-x`), '00514');
  expect('Tồn cà rốt chỉ cộng 1 lần', await call('GET', `/fridge/${encodeURIComponent('Cà rốt')}`, { token: B.token }), '00237', (d) => d.items.length === 1 && d.item.quantity === 2.5);
  // Hai yêu cầu song song cùng khóa: chỉ một lần ghi nhận
  const key2 = `k-${sfx}-0002`;
  const body2 = { sessionId, items: [{ itemId: tomatoItem }] };
  const [p1, p2] = await Promise.all([buy(A.token, body2, key2), buy(A.token, body2, key2)]);
  expect('Song song cùng khóa (yêu cầu 1)', p1, '00510');
  expect('Song song cùng khóa (yêu cầu 2)', p2, '00510', () => [p1, p2].filter((x) => x.data?.replayed).length === 1);
  expect('Phiên hoàn tất khi mua hết', await call('GET', S(sessionId), { token: A.token }), '00570', (d) => !!d.session.completedAt && d.session.progress.done);
  expect('Thành viên nhận thông báo đơn mua hoàn tất', await call('GET', '/notification', { token: B.token }), '00550', (d) => d.notifications.some((n) => n.type === 'shopping_session_complete'));
  expect('Nhập cà chua (hạn 1 ngày)', await toFridge(A.token, { sessionId, itemId: tomatoItem, useWithin: '1' }, `${fkey}-2`), '00202');
  expect('Tồn cà chua = 0.5 (không nhân đôi)', await call('GET', `/fridge/${encodeURIComponent('Cà chua')}`, { token: A.token }), '00237', (d) => d.items.length === 1 && d.item.quantity === 0.5);

  section('UC07/UC09 Công thức & gợi ý');
  const foodList = (await call('GET', '/food?limit=50', { token: A.token })).data.foods;
  const fid = (n) => foodList.find((f) => f.name === n).id;
  const rc = expect(
    'B tạo công thức (bước làm + nguyên liệu)',
    await call('POST', '/recipe', {
      token: B.token,
      body: {
        name: 'Bò hầm cà rốt', description: 'Món hầm cho cả nhà',
        steps: [{ stepNumber: 1, title: 'Sơ chế', description: 'Thái bò, cà rốt' }, { stepNumber: 2, title: 'Hầm', description: 'Hầm bò 2 giờ' }],
        ingredients: [{ foodId: fid('Thịt bò'), quantity: 0.5 }, { foodId: fid('Cà rốt'), quantity: 2 }, { foodId: fid('Cà chua'), quantity: 1 }, { foodId: fid('Hành lá'), quantity: 1 }],
      },
    }),
    '00357',
    (d) => d.recipe.steps.length === 2 && d.recipe.ingredients.length === 4,
  );
  expect('Công thức thiếu bước làm', await call('POST', '/recipe', { token: B.token, body: { name: 'Thiếu bước', description: 'abc', steps: [] } }), '00539');
  const recipeId = rc.data.recipe.id;
  expect('C sửa công thức nhóm A', await call('PUT', '/recipe', { token: C.token, body: { recipeId, newName: 'Hack' } }), '00365');
  expect('A (trưởng nhóm) sửa công thức của B', await call('PUT', '/recipe', { token: A.token, body: { recipeId, newDescription: 'Món hầm mềm' } }), '00370');
  expect('Gợi ý món từ tủ lạnh', await call('GET', '/recipe/suggest', { token: B.token }), '00530', (d) => {
    const s = d.suggestions[0];
    return s && !s.canCook && s.missing.some((m) => m.food.name === 'Hành lá') && s.missing.some((m) => m.food.name === 'Cà chua' && m.missingQuantity === 0.5);
  });
  expect('Tìm công thức theo nguyên liệu', await call('GET', `/recipe?foodId=${fid('Thịt bò')}`, { token: B.token }), '00378', (d) => d.total === 1);

  section('UC08 Kế hoạch bữa ăn');
  const tomorrow = new Date(Date.now() + 86400_000).toISOString().slice(0, 10);
  expect('B lập kế hoạch (không phải trưởng nhóm)', await call('POST', '/meal', { token: B.token, body: { recipeId, timestamp: tomorrow, name: 'tối' } }), '00104');
  expect('Bữa không hợp lệ', await call('POST', '/meal', { token: A.token, body: { recipeId, timestamp: tomorrow, name: 'khuya' } }), '00316');
  expect('Thiếu công thức', await call('POST', '/meal', { token: A.token, body: { timestamp: tomorrow, name: 'tối' } }), '00538');
  const mp = expect('A lập bữa tối ngày mai theo công thức', await call('POST', '/meal', { token: A.token, body: { recipeId, timestamp: tomorrow, name: 'tối' } }), '00322', (d) => d.plan.date === tomorrow);
  expect('Xem chi tiết kế hoạch', await call('GET', `/meal/${mp.data.plan.id}`, { token: B.token }), '00348');
  expect('B xem lịch ngày mai', await call('GET', `/meal?date=${tomorrow}`, { token: B.token }), '00348', (d) => d.plans.length === 1);
  expect('Kiểm tra nguyên liệu', await call('GET', `/meal/ingredients?planId=${mp.data.plan.id}`, { token: B.token }), '00535', (d) => d.missing.length === 2);
  const itemsBefore = (await call('GET', S(sessionId), { token: A.token })).data.session.items.length;
  expect('Thêm nguyên liệu thiếu vào danh sách', await call('POST', '/meal/missing-to-shopping', { token: A.token, body: { planId: mp.data.plan.id, sessionId } }), '00536', (d) => d.session.items.length === itemsBefore + 1);

  section('Thực đơn đặc biệt (skill diet)');
  expect('Danh sách chế độ ăn', await call('GET', '/diet/profiles', { token: B.token }), '00600', (d) => d.profiles.length === 6);
  expect('B khai báo chế độ ăn', await call('PUT', '/diet/me', { token: B.token, body: { profiles: ['tieu_duong'], note: 'Bố' } }), '00604');
  expect('Mã chế độ ăn không có', await call('PUT', '/diet/me', { token: B.token, body: { profiles: ['khong_co'] } }), '00605');
  expect('A xem chế độ ăn cả nhà', await call('GET', '/diet/group', { token: A.token }), '00603', (d) => d.profilesInUse.includes('tieu_duong'));
  expect('C không thấy chế độ ăn nhóm A', await call('GET', '/diet/group', { token: C.token }), '00603', (d) => !d.profilesInUse.includes('tieu_duong'));
  expect('Đánh giá công thức theo chế độ ăn gia đình', await call('GET', '/diet/recipes', { token: A.token }), '00606', (d) => d.recipes.length === 1 && d.profiles.some((x) => x.code === 'tieu_duong'));

  section('Thực đơn đặc biệt (skill diet)');
  expect('Danh sách chế độ ăn', await call('GET', '/diet/profiles', { token: B.token }), '00600', (d) => d.profiles.length === 6);
  expect('B khai báo chế độ ăn', await call('PUT', '/diet/me', { token: B.token, body: { profiles: ['tieu_duong'], note: 'Bố' } }), '00604');
  expect('Mã chế độ ăn không có', await call('PUT', '/diet/me', { token: B.token, body: { profiles: ['khong_co'] } }), '00605');
  expect('A xem chế độ ăn cả nhà', await call('GET', '/diet/family', { token: A.token }), '00603', (d) => d.profilesInUse.includes('tieu_duong'));
  expect('C không thấy chế độ ăn nhóm A', await call('GET', '/diet/family', { token: C.token }), '00603', (d) => !d.profilesInUse.includes('tieu_duong'));
  expect('Đánh giá công thức theo chế độ ăn gia đình', await call('GET', '/diet/recipes', { token: A.token }), '00606', (d) => d.recipes.length === 1 && d.profiles.some((x) => x.code === 'tieu_duong'));

  section('UC10 Thống kê');
  expect('Báo cáo', await call('GET', '/stats', { token: B.token }), '00107', (d) => d.totals.purchase === 2 && d.totals.consume === 1 && d.totals.discard === 1);
  expect('Lịch sử biến động', await call('GET', '/stats/events?type=purchase', { token: B.token }), '00525', (d) => d.total === 2);
  expect('Khoảng thời gian sai', await call('GET', '/stats?from=2026-05-01&to=2026-01-01', { token: B.token }), '00108');

  section('UC06 Nhắc hạn sử dụng');
  expect('Thêm trứng hết hạn sau 1 ngày', await call('POST', '/fridge', { token: B.token, body: { foodName: 'Trứng gà', quantity: 10, useWithin: '1' } }), '00202');
  await sleep(3500);
  const n1 = expect('B nhận thông báo sắp hết hạn', await call('GET', '/notification', { token: B.token }), '00550', (d) => d.notifications.some((x) => x.type === 'food_expiring' && x.data.foodName === 'Trứng gà'));
  expect('A cũng nhận (mọi thành viên)', await call('GET', '/notification', { token: A.token }), '00550', (d) => d.unreadCount >= 1);
  expect('C không nhận thông báo nhóm A', await call('GET', '/notification', { token: C.token }), '00550', (d) => d.total === 0);
  expect('Đánh dấu đã đọc', await call('PUT', '/notification/read', { token: B.token, body: { all: true } }), '00551');
  expect('Hết chưa đọc', await call('GET', '/notification', { token: B.token }), '00550', (d) => d.unreadCount === 0 && d.total === n1.data.total);

  section('AI Agent (không cần LLM: cài đặt, gợi ý chủ động, xác nhận hành động)');
  expect('Cài đặt AI', await call('GET', '/ai/settings', { token: A.token }), '00428');
  expect('autoExecuteLevel sai', await call('PUT', '/ai/settings', { token: A.token, body: { autoExecuteLevel: 'all' } }), '00429');
  const chat = await call('POST', '/ai/chat', { token: A.token, body: { message: 'Tủ lạnh còn gì?' } });
  if (chat.code === '00410') expect('Chat (đã cấu hình AI_API_KEY)', chat, '00410');
  else expect('Chat khi chưa cấu hình LLM', chat, '00413');
  expect('Danh sách công cụ AI: chỉ xem/tạo', await call('GET', '/ai/tools', { token: B.token }), '00427', (d) => d.tools.length === 26 && d.tools.every((t) => ['read', 'write'].includes(t.riskLevel) && !/^(update|delete|remove)_/.test(t.name)) && d.tools.find((t) => t.name === 'create_shopping_session').allowedForMe === false);
  const sg = expect('Chạy Suggestion Worker', await call('POST', '/ai/suggestion/refresh', { token: A.token }), '00431', (d) => d.suggestions.length >= 2);
  expect('B (thành viên) không thấy gợi ý cần quyền trưởng nhóm', await call('GET', '/ai/suggestion', { token: B.token }), '00431', (d) => d.suggestions.every((x) => x.payload.actions.length === 0));
  const shopSug = sg.data.suggestions.find((s) => s.type === 'shopping_from_plan');
  const acc = expect('Chấp nhận gợi ý đi chợ (1 hành động tạo danh sách kèm món)', await call('POST', '/ai/suggestion/accept', { token: A.token, body: { suggestionId: shopSug.id } }), '00434', (d) => d.pendingActions.length === 1 && d.pendingActions[0].arguments.items.length > 0);
  const [parent] = acc.data.pendingActions;
  expect('C xác nhận hành động của A', await call('POST', '/ai/action/confirm', { token: C.token, body: { actionIds: [parent.actionId] } }), '00419');
  expect('Sửa tham số sai schema', await call('POST', '/ai/action/confirm', { token: A.token, body: { actionIds: [parent.actionId], editedArguments: { [parent.actionId]: { hack: 1 } } } }), '00422');
  expect('Xác nhận => tạo danh sách và món', await call('POST', '/ai/action/confirm', { token: A.token, body: { actionIds: [parent.actionId] } }), '00423', (d) => d.results[0].status === 'executed' && d.results[0].result.data.items.length > 0);
  expect('Xác nhận lại => không chạy lần 2', await call('POST', '/ai/action/confirm', { token: A.token, body: { actionIds: [parent.actionId] } }), '00424', (d) => d.results[0].resultCode === '00420');
  const expSug = sg.data.suggestions.find((s) => s.type === 'expiring_food' && s.payload.actions.length);
  const acc2 = expect('Chấp nhận gợi ý đồ sắp hết hạn', await call('POST', '/ai/suggestion/accept', { token: A.token, body: { suggestionId: expSug.id } }), '00434');
  expect('Từ chối hành động', await call('POST', '/ai/action/reject', { token: A.token, body: { actionIds: [acc2.data.pendingActions[0].actionId], reason: 'Đã có món khác' } }), '00425');
  expect('Nhật ký AI (admin)', await call('GET', '/admin/ai/logs', { token: AD }), '00436', (d) => d.total >= 3);
  expect('Audit log ghi nguồn AI', await call('GET', '/admin/logs?source=ai', { token: AD }), '00109', (d) => d.logs.some((l) => l.aiActionId));

  section('Quản trị người dùng & khóa tài khoản');
  const users = await call('GET', `/admin/users?q=${encodeURIComponent(C.email)}`, { token: AD });
  const cId = users.data.users[0].id;
  expect('Admin khóa C', await call('PUT', '/admin/users', { token: AD, body: { userId: cId, isActive: false } }), '00561');
  expect('Token của C mất hiệu lực', await call('GET', '/user', { token: C.token }), '00011');
  expect('C đăng nhập khi bị khóa', await call('POST', '/user/login', { body: { username: C.username, password: 'secret123' } }), '00043');
  expect('Admin mở khóa C', await call('PUT', '/admin/users', { token: AD, body: { userId: cId, isActive: true } }), '00561');

  section('Rời nhóm / xóa tài khoản');
  expect('B rời nhóm (danh sách được giao tự bỏ giao)', await call('POST', '/user/group/leave', { token: B.token }), '00500');
  expect('Danh sách không còn người được giao', await call('GET', S(sessionId), { token: A.token }), '00570', (d) => d.session.assignedTo.id === null);
  expect('B không còn thấy dữ liệu nhóm', await call('GET', '/fridge', { token: B.token }), '00096');
  const C2 = await call('POST', '/user/login', { body: { username: C.username, password: 'secret123' } });
  expect('C xóa tài khoản (nhóm của C bị giải tán)', await call('DELETE', '/user', { token: C2.data.accessToken }), '00092');
  expect('A (một mình) rời nhóm => giải tán nhóm', await call('POST', '/user/group/leave', { token: A.token }), '00500');
  expect('A không còn nhóm', await call('GET', '/user/group', { token: A.token }), '00096');

  console.log(`\nKết quả: ${passed} đạt, ${failed} lỗi`);
  process.exit(failed ? 1 : 0);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
