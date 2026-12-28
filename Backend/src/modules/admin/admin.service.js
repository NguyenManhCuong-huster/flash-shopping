import { env } from '../../config/env.js';
import { query, withTx } from '../../db/pool.js';
import { result } from '../../common/errors.js';
import { ensure, isoDate, isPresent, pageMeta, parsePage, toId } from '../../common/validate.js';
import { audit } from '../../common/audit.js';
import { revokeAllSessions } from '../auth/token.service.js';
import { toUserDto } from '../user/user.mapper.js';
import { aiConfigured } from '../ai/llm.gateway.js';
import { getPushProvider } from '../notification/push.provider.js';

/** GET admin/monitoring/?days=7|14|30 - Tổng quan giám sát hệ thống, AI, Push và nhật ký (không lộ dữ liệu riêng gia đình). */
export async function getMonitoring(ctx, q = {}) {
  const rawDays = Number.parseInt(q.days, 10);
  const days = Number.isFinite(rawDays) ? Math.min(90, Math.max(1, rawDays)) : 14;
  const tz = ctx.timezone || 'Asia/Ho_Chi_Minh';

  const dbStart = Date.now();
  await query('SELECT 1');
  const dbLatencyMs = Date.now() - dbStart;

  const [
    usersRes,
    groupsRes,
    sessionsRes,
    auditSourceRes,
    auditTopRes,
    auditDailyRes,
    aiConvRes,
    aiDailyRes,
    aiActionStatusRes,
    aiTopToolsRes,
    notifStatusRes,
    notifTypeRes,
    devicesRes,
  ] = await Promise.all([
    query(
      `SELECT count(*)::int AS total,
              count(*) FILTER (WHERE is_active)::int AS active,
              count(*) FILTER (WHERE NOT is_active)::int AS locked,
              count(*) FILTER (WHERE email_verified_at IS NOT NULL)::int AS verified,
              count(*) FILTER (WHERE system_role = 'admin')::int AS admins,
              count(*) FILTER (WHERE created_at >= now() - make_interval(days => $1::int))::int AS new_in_period
         FROM users`,
      [days],
    ),
    query(
      `SELECT count(*)::int AS total,
              count(*) FILTER (WHERE NOT is_personal)::int AS family,
              count(*) FILTER (WHERE is_personal)::int AS personal,
              COALESCE((
                SELECT round(avg(cnt)::numeric, 2)::float8
                  FROM (
                    SELECT count(*) AS cnt
                      FROM group_members gm
                      JOIN groups g2 ON g2.id = gm.group_id
                     WHERE NOT g2.is_personal
                     GROUP BY gm.group_id
                  ) s
              ), 0) AS avg_members_per_family
         FROM groups`,
    ),
    query(`SELECT count(*)::int AS active FROM auth_sessions WHERE revoked_at IS NULL AND expires_at > now()`),
    query(
      `SELECT source, count(*)::int AS n
         FROM audit_logs
        WHERE occurred_at >= now() - make_interval(days => $1::int)
        GROUP BY source`,
      [days],
    ),
    query(
      `SELECT action, count(*)::int AS n
         FROM audit_logs
        WHERE occurred_at >= now() - make_interval(days => $1::int)
        GROUP BY action
        ORDER BY n DESC, action
        LIMIT 10`,
      [days],
    ),
    query(
      `SELECT to_char((occurred_at AT TIME ZONE $2)::date, 'YYYY-MM-DD') AS day,
              count(*) FILTER (WHERE source = 'app')::int AS app,
              count(*) FILTER (WHERE source = 'ai')::int AS ai,
              count(*) FILTER (WHERE source = 'system')::int AS system
         FROM audit_logs
        WHERE occurred_at >= now() - make_interval(days => $1::int)
        GROUP BY 1
        ORDER BY 1`,
      [days, tz],
    ),
    query(`SELECT count(*)::int AS total FROM ai_conversations`),
    query(
      `SELECT to_char(usage_date, 'YYYY-MM-DD') AS day,
              COALESCE(sum(request_count), 0)::bigint AS requests,
              COALESCE(sum(input_tokens), 0)::bigint AS input_tokens,
              COALESCE(sum(output_tokens), 0)::bigint AS output_tokens
         FROM ai_usage_daily
        WHERE usage_date >= (now() AT TIME ZONE $2)::date - ($1::int - 1)
        GROUP BY 1
        ORDER BY 1`,
      [days, tz],
    ),
    query(
      `SELECT status, count(*)::int AS n
         FROM ai_actions
        WHERE created_at >= now() - make_interval(days => $1::int)
        GROUP BY status`,
      [days],
    ),
    query(
      `SELECT tool_name,
              count(*)::int AS total,
              count(*) FILTER (WHERE status = 'failed')::int AS failed
         FROM ai_actions
        WHERE created_at >= now() - make_interval(days => $1::int)
        GROUP BY tool_name
        ORDER BY total DESC, tool_name
        LIMIT 10`,
      [days],
    ),
    query(
      `SELECT push_status, count(*)::int AS n
         FROM notifications
        WHERE created_at >= now() - make_interval(days => $1::int)
        GROUP BY push_status`,
      [days],
    ),
    query(
      `SELECT type, count(*)::int AS n
         FROM notifications
        WHERE created_at >= now() - make_interval(days => $1::int)
        GROUP BY type
        ORDER BY n DESC, type`,
      [days],
    ),
    query(`SELECT count(*)::int AS active FROM device_tokens WHERE is_active`),
  ]);

  const bySource = { app: 0, ai: 0, system: 0 };
  for (const r of auditSourceRes.rows) if (r.source in bySource) bySource[r.source] = r.n;

  const actionsByStatus = { proposed: 0, executing: 0, executed: 0, rejected: 0, failed: 0, expired: 0 };
  for (const r of aiActionStatusRes.rows) actionsByStatus[r.status] = r.n;

  const byPushStatus = { pending: 0, sent: 0, failed: 0, skipped: 0 };
  for (const r of notifStatusRes.rows) if (r.push_status in byPushStatus) byPushStatus[r.push_status] = r.n;

  const dailyUsage = aiDailyRes.rows.map((r) => ({
    date: r.day,
    requests: Number(r.requests),
    inputTokens: Number(r.input_tokens),
    outputTokens: Number(r.output_tokens),
  }));

  const mem = process.memoryUsage();
  const toMb = (b) => Math.round((b / 1048576) * 10) / 10;
  const u = usersRes.rows[0];
  const g = groupsRes.rows[0];

  return result('00565', {
    days,
    generatedAt: new Date().toISOString(),
    system: {
      status: 'ok',
      dbConnected: true,
      dbLatencyMs,
      nodeVersion: process.version,
      env: env.nodeEnv,
      uptimeSeconds: Math.floor(process.uptime()),
      memoryMb: { rss: toMb(mem.rss), heapUsed: toMb(mem.heapUsed), heapTotal: toMb(mem.heapTotal) },
      ai: { configured: aiConfigured(), provider: env.ai.provider, model: env.ai.model },
      push: { provider: getPushProvider().name },
      expiryReminderDays: env.expiryReminderDays,
    },
    users: {
      total: u.total,
      active: u.active,
      locked: u.locked,
      verified: u.verified,
      admins: u.admins,
      newInPeriod: u.new_in_period,
    },
    groups: {
      total: g.total,
      family: g.family,
      personal: g.personal,
      avgMembersPerFamily: Number(g.avg_members_per_family),
    },
    sessions: {
      activeAuthSessions: sessionsRes.rows[0].active,
    },
    activity: {
      totalAuditLogsInPeriod: bySource.app + bySource.ai + bySource.system,
      bySource,
      topActions: auditTopRes.rows.map((r) => ({ action: r.action, count: r.n })),
      dailyAudit: auditDailyRes.rows.map((r) => ({ date: r.day, app: r.app, ai: r.ai, system: r.system })),
    },
    ai: {
      totalConversations: aiConvRes.rows[0].total,
      requestsInPeriod: dailyUsage.reduce((s, d) => s + d.requests, 0),
      inputTokensInPeriod: dailyUsage.reduce((s, d) => s + d.inputTokens, 0),
      outputTokensInPeriod: dailyUsage.reduce((s, d) => s + d.outputTokens, 0),
      dailyUsage,
      actionsByStatus,
      topTools: aiTopToolsRes.rows.map((r) => ({ tool: r.tool_name, total: r.total, failed: r.failed })),
    },
    notifications: {
      totalInPeriod: byPushStatus.pending + byPushStatus.sent + byPushStatus.failed + byPushStatus.skipped,
      byPushStatus,
      byType: notifTypeRes.rows.map((r) => ({ type: r.type, count: r.n })),
      activeDevices: devicesRes.rows[0].active,
    },
  });
}

/** GET admin/logs/?page&limit&action&userId&source&from&to */
export async function getLogs(ctx, q = {}) {
  const p = parsePage(q, { defaultLimit: 50 });
  const where = [];
  const params = [];
  const add = (sql, v) => {
    params.push(v);
    where.push(sql.replace('?', `$${params.length}`));
  };
  if (isPresent(q.action)) add('l.action ILIKE ?', `%${q.action}%`);
  if (toId(q.userId)) add('l.actor_user_id = ?', toId(q.userId));
  if (['app', 'ai', 'system'].includes(q.source)) add('l.source = ?', q.source);
  if (isoDate(q.from)) add('l.occurred_at >= ?::date', q.from);
  if (isoDate(q.to)) add(`l.occurred_at < (?::date + 1)`, q.to);
  const w = where.length ? `WHERE ${where.join(' AND ')}` : '';
  const total = (await query(`SELECT count(*)::int AS n FROM audit_logs l ${w}`, params)).rows[0].n;
  const { rows } = await query(
    `SELECT l.id, l.action, l.entity_type, l.entity_id, l.occurred_at, l.metadata, l.source, l.ai_action_id,
            l.actor_user_id, u.email AS actor_email, u.name AS actor_name
       FROM audit_logs l LEFT JOIN users u ON u.id = l.actor_user_id
       ${w} ORDER BY l.occurred_at DESC, l.id DESC LIMIT ${p.limit} OFFSET ${p.offset}`,
    params,
  );
  const logs = rows.map((r) => ({
    id: r.id,
    action: r.action,
    entityType: r.entity_type,
    entityId: r.entity_id,
    occurredAt: r.occurred_at,
    metadata: r.metadata,
    source: r.source,
    aiActionId: r.ai_action_id,
    actor: r.actor_user_id ? { id: r.actor_user_id, email: r.actor_email, name: r.actor_name } : null,
  }));
  return result('00109', { logs, ...pageMeta(p, total) });
}

/** GET admin/users/?q&page&limit */
export async function listUsers(ctx, q = {}) {
  const p = parsePage(q, { defaultLimit: 50 });
  const params = [];
  let w = '';
  if (isPresent(q.q)) {
    params.push(`%${String(q.q).trim()}%`);
    w = 'WHERE u.email ILIKE $1 OR u.name ILIKE $1 OR u.username ILIKE $1';
  }
  const total = (await query(`SELECT count(*)::int AS n FROM users u ${w}`, params)).rows[0].n;
  const { rows } = await query(
    `SELECT u.*, gm.group_id, gm.role AS group_role FROM users u
       LEFT JOIN group_members gm ON gm.user_id = u.id
       ${w} ORDER BY u.id DESC LIMIT ${p.limit} OFFSET ${p.offset}`,
    params,
  );
  const users = rows.map((u) => ({ ...toUserDto(u), groupId: u.group_id, groupRole: u.group_role }));
  return result('00560', { users, ...pageMeta(p, total) });
}

/** PUT admin/users/ {userId, isActive?, systemRole?} - Khóa/mở khóa, cấp/thu quyền quản trị. */
export async function updateUser(ctx, body = {}) {
  const userId = toId(body.userId);
  ensure(userId, '00007');
  const sets = [];
  const params = [userId];
  let deactivate = false;
  if (body.isActive !== undefined) {
    const v = body.isActive === true || body.isActive === 'true' ? true : body.isActive === false || body.isActive === 'false' ? false : null;
    ensure(v !== null, '00563');
    ensure(!(userId === ctx.userId && v === false), '00562');
    params.push(v);
    sets.push(`is_active = $${params.length}`);
    deactivate = v === false;
  }
  if (body.systemRole !== undefined) {
    ensure(['user', 'admin'].includes(body.systemRole), '00563');
    ensure(!(userId === ctx.userId && body.systemRole !== 'admin'), '00562');
    params.push(body.systemRole);
    sets.push(`system_role = $${params.length}`);
  }
  ensure(sets.length, '00005');
  const user = await withTx(async (db) => {
    const { rows } = await db.query(`UPDATE users SET ${sets.join(', ')} WHERE id = $1 RETURNING *`, params);
    ensure(rows[0], '00007');
    if (deactivate) await revokeAllSessions(db, userId);
    await audit(db, ctx, 'admin.update_user', 'user', userId, { isActive: body.isActive, systemRole: body.systemRole });
    return rows[0];
  });
  return result('00561', { user: toUserDto(user) });
}
