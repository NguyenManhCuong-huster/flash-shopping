import crypto from 'node:crypto';
import { query, withTx } from '../../db/pool.js';
import { AppError, result } from '../../common/errors.js';
import { cleanString, ensure, isPresent } from '../../common/validate.js';
import { requireLeader, requireMember } from '../../common/permissions.js';
import { audit } from '../../common/audit.js';
import { toMemberDto } from '../user/user.mapper.js';
import { ensurePersonalGroup } from '../auth/auth.service.js';

const GROUP_CODE_LENGTH = 8;
// Bỏ I, O, 0, 1 để mã dễ đọc và dễ nhập
const GROUP_CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const GROUP_CODE_RE = /^[A-Z0-9]{6,8}$/;
const MAX_CODE_ATTEMPTS = 5;

const generateGroupCode = () =>
  Array.from({ length: GROUP_CODE_LENGTH }, () => GROUP_CODE_ALPHABET[crypto.randomInt(GROUP_CODE_ALPHABET.length)]).join('');

async function groupDetail(groupId) {
  const g = await query('SELECT id, name, group_code, created_at, is_personal FROM groups WHERE id = $1', [groupId]);
  const m = await query(
    `SELECT u.id, u.name, u.username, u.image_url, gm.role, gm.joined_at
       FROM group_members gm JOIN users u ON u.id = gm.user_id
      WHERE gm.group_id = $1
      ORDER BY (gm.role = 'leader') DESC, gm.joined_at`,
    [groupId],
  );
  const group = g.rows[0];
  return { id: group.id, name: group.name, groupCode: group.group_code, isPersonal: group.is_personal, createdAt: group.created_at, members: m.rows.map(toMemberDto) };
}

const findUserByUsername = async (db, username) =>
  (await db.query('SELECT id, username FROM users WHERE username = $1', [username])).rows[0];

/** POST user/group/ - Tạo nhóm với mã nhóm ngẫu nhiên duy nhất, người tạo là trưởng nhóm. */
export async function createGroup(ctx, body = {}) {
  let name = `Gia đình ${ctx.name}`.slice(0, 100);
  if (isPresent(body.name)) {
    name = cleanString(body.name, { min: 1, max: 100 });
    ensure(name, '00508');
  }

  // Nếu user đang ở một nhóm cá nhân ngầm => đổi tên nhóm đó và mở khóa thành nhóm gia đình thực sự,
  // giữ nguyên toàn bộ thực phẩm, tủ lạnh, công thức đã tạo.
  if (ctx.groupId && ctx.groupIsPersonal) {
    let groupId;
    try {
      groupId = await withTx(async (db) => {
        await db.query('UPDATE groups SET name = $2, is_personal = false WHERE id = $1', [ctx.groupId, name]);
        await audit(db, ctx, 'group.create', 'group', ctx.groupId, { name, convertedFromPersonal: true });
        return ctx.groupId;
      });
    } catch (err) {
      if (err.code === '23505' && err.constraint === 'groups_group_code_uq') throw new AppError('00093');
      throw err;
    }
    return result('00095', { group: await groupDetail(groupId) });
  }

  // Nếu đang ở nhóm gia đình thực sự => không được tạo nhóm mới
  ensure(!ctx.groupId, '00093');

  let groupId = null;
  for (let attempt = 0; attempt < MAX_CODE_ATTEMPTS && !groupId; attempt++) {
    try {
      groupId = await withTx(async (db) => {
        const g = await db.query('INSERT INTO groups (name, group_code) VALUES ($1, $2) RETURNING id', [name, generateGroupCode()]);
        await db.query(`INSERT INTO group_members (group_id, user_id, role) VALUES ($1, $2, 'leader')`, [
          g.rows[0].id,
          ctx.userId,
        ]);
        await audit(db, ctx, 'group.create', 'group', g.rows[0].id, { name });
        return g.rows[0].id;
      });
    } catch (err) {
      if (err.code !== '23505') throw err;
      // Trùng mã nhóm thì sinh mã khác; trùng người dùng thì đã thuộc nhóm
      if (err.constraint !== 'groups_group_code_uq') throw new AppError('00093');
    }
  }
  if (!groupId) throw new AppError('00008');
  return result('00095', { group: await groupDetail(groupId) });
}

/** POST user/group/join - Tham gia nhóm bằng mã nhóm, vai trò member. */
export async function joinGroup(ctx, body = {}) {
  const groupCode = String(body.groupCode ?? '').trim().toUpperCase();
  ensure(GROUP_CODE_RE.test(groupCode), '00591');
  let groupId;
  try {
    groupId = await withTx(async (db) => {
      const g = (await db.query('SELECT id FROM groups WHERE group_code = $1', [groupCode])).rows[0];
      ensure(g, '00592');

      // Nếu đang ở nhóm cá nhân ngầm => rời nhóm cá nhân, xóa nhóm rỗng, rồi tham gia nhóm mới
      if (ctx.groupId && ctx.groupIsPersonal) {
        await db.query('DELETE FROM group_members WHERE group_id = $1 AND user_id = $2', [ctx.groupId, ctx.userId]);
        const empty = await db.query('SELECT count(*)::int AS n FROM group_members WHERE group_id = $1', [ctx.groupId]);
        if (empty.rows[0].n === 0) {
          await db.query('DELETE FROM groups WHERE id = $1', [ctx.groupId]);
        }
      } else if (ctx.groupId) {
        // Đang ở nhóm gia đình thực sự => không được tham gia nhóm khác
        throw new AppError('00093');
      }

      await db.query(`INSERT INTO group_members (group_id, user_id, role) VALUES ($1, $2, 'member')`, [g.id, ctx.userId]);
      await audit(db, ctx, 'group.join', 'group', g.id);
      return g.id;
    });
  } catch (err) {
    if (err.code === '23505') throw new AppError('00093');
    throw err;
  }
  return result('00590', { group: await groupDetail(groupId) });
}

/** GET user/group/ - Xem nhóm và danh sách thành viên. */
export async function getGroup(ctx) {
  const groupId = requireMember(ctx, '00096');
  return result('00097', { group: await groupDetail(groupId), myRole: ctx.groupRole });
}

/** PUT user/group/ - Đổi tên nhóm (trưởng nhóm). */
export async function renameGroup(ctx, body = {}) {
  const groupId = requireLeader(ctx, '00096', '00104');
  const name = cleanString(body.name, { min: 1, max: 100 });
  ensure(name, '00508');
  await query('UPDATE groups SET name = $2 WHERE id = $1', [groupId, name]);
  await audit(null, ctx, 'group.rename', 'group', groupId, { name });
  return result('00098', { group: await groupDetail(groupId) });
}

/** POST user/group/add/ - Trưởng nhóm thêm thành viên qua username. */
export async function addMember(ctx, body = {}) {
  ensure(isPresent(body.username), '00101');
  const groupId = requireLeader(ctx, '00096', '00104');
  ensure(!ctx.groupIsPersonal, '00096');
  const username = String(body.username).trim();
  try {
    await withTx(async (db) => {
      const target = await findUserByUsername(db, username);
      ensure(target, '00007');
      const cur = (await db.query(
        `SELECT gm.group_id, g.is_personal
           FROM group_members gm
           JOIN groups g ON g.id = gm.group_id
          WHERE gm.user_id = $1
          FOR UPDATE`,
        [target.id],
      )).rows[0];
      if (cur) {
        ensure(cur.is_personal, '00099');
        await db.query('DELETE FROM group_members WHERE group_id = $1 AND user_id = $2', [cur.group_id, target.id]);
        const empty = await db.query('SELECT count(*)::int AS n FROM group_members WHERE group_id = $1', [cur.group_id]);
        if (empty.rows[0].n === 0) {
          await db.query('DELETE FROM groups WHERE id = $1', [cur.group_id]);
        }
      }
      await db.query(`INSERT INTO group_members (group_id, user_id, role) VALUES ($1, $2, 'member')`, [
        groupId,
        target.id,
      ]);
      await audit(db, ctx, 'group.add_member', 'user', target.id, { groupId, username });
    });
  } catch (err) {
    if (err.code === '23505') throw new AppError('00099');
    throw err;
  }
  return result('00102', { group: await groupDetail(groupId) });
}

/** DELETE user/group/ - Trưởng nhóm xóa thành viên. */
export async function removeMember(ctx, body = {}) {
  ensure(isPresent(body.username), '00101');
  const groupId = requireLeader(ctx, '00096', '00104');
  const username = String(body.username).trim();
  await withTx(async (db) => {
    const target = await findUserByUsername(db, username);
    ensure(target, '00007');
    ensure(target.id !== ctx.userId, '00503');
    const del = await db.query('DELETE FROM group_members WHERE group_id = $1 AND user_id = $2', [groupId, target.id]);
    ensure(del.rowCount, '00103');
    await db.query('DELETE FROM notifications WHERE user_id = $1 AND group_id = $2', [target.id, groupId]);
    await audit(db, ctx, 'group.remove_member', 'user', target.id, { groupId, username });
  });
  return result('00106', { group: await groupDetail(groupId) });
}

/** POST user/group/leave/ - Rời nhóm. Trưởng nhóm còn thành viên khác phải chuyển quyền trước. */
export async function leaveGroup(ctx) {
  const groupId = requireMember(ctx, '00096');
  await withTx(async (db) => {
    if (ctx.groupRole === 'leader') {
      const others = await db.query('SELECT count(*)::int AS n FROM group_members WHERE group_id = $1 AND user_id <> $2', [
        groupId,
        ctx.userId,
      ]);
      ensure(others.rows[0].n === 0, '00501');
      await db.query('DELETE FROM groups WHERE id = $1', [groupId]);
      await audit(db, ctx, 'group.dissolve', 'group', groupId);
    } else {
      await db.query('DELETE FROM group_members WHERE group_id = $1 AND user_id = $2', [groupId, ctx.userId]);
      await db.query('DELETE FROM notifications WHERE user_id = $1 AND group_id = $2', [ctx.userId, groupId]);
      await audit(db, ctx, 'group.leave', 'group', groupId);
    }
    // Tự tạo lại nhóm cá nhân ngầm để user không bị groupId = null mà mất quyền dùng app
    await ensurePersonalGroup(db, ctx.userId, ctx.name);
  });
  return result('00500');
}

/** PUT user/group/leader/ - Chuyển quyền trưởng nhóm. */
export async function transferLeader(ctx, body = {}) {
  ensure(isPresent(body.username), '00101');
  const groupId = requireLeader(ctx, '00096', '00104');
  await withTx(async (db) => {
    const target = await findUserByUsername(db, String(body.username).trim());
    ensure(target, '00007');
    ensure(target.id !== ctx.userId, '00563');
    const m = await db.query('SELECT 1 FROM group_members WHERE group_id = $1 AND user_id = $2', [groupId, target.id]);
    ensure(m.rowCount, '00103');
    // Hạ quyền trước rồi mới nâng quyền để không vi phạm "một trưởng nhóm"
    await db.query(`UPDATE group_members SET role = 'member' WHERE user_id = $1`, [ctx.userId]);
    await db.query(`UPDATE group_members SET role = 'leader' WHERE user_id = $1`, [target.id]);
    await audit(db, ctx, 'group.transfer_leader', 'user', target.id, { groupId });
  });
  return result('00502', { group: await groupDetail(groupId) });
}
