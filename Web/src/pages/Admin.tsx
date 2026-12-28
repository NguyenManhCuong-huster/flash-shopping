import { useEffect, useState } from 'react';
import { adminApi } from '../api/endpoints';
import type { AdminAiActionLog, AdminMonitoringData, AuditLog } from '../api/types';
import { Async, Field, Img, Modal, Pill, useAction, useConfirm, useLoad, useToast } from '../components/ui';
import { fmtDateTime } from '../lib/format';
import { useSession } from '../lib/session';

type Tab = 'monitoring' | 'ai-logs' | 'logs' | 'users' | 'category' | 'unit';

const AI_STATUS_META: Record<string, { label: string; tone: 'ok' | 'warn' | 'bad' | 'info' }> = {
  executed: { label: 'Thành công', tone: 'ok' },
  proposed: { label: 'Chờ xác nhận', tone: 'warn' },
  executing: { label: 'Đang chạy', tone: 'info' },
  rejected: { label: 'Từ chối', tone: 'warn' },
  failed: { label: 'Thất bại', tone: 'bad' },
  expired: { label: 'Hết hạn', tone: 'warn' },
};

const NOTIF_TYPE_LABELS: Record<string, string> = {
  food_expiring: 'Sắp hết hạn',
  food_expired: 'Đã hết hạn',
  shopping_session_assigned: 'Giao phiên mua sắm',
  shopping_session_complete: 'Hoàn tất mua sắm',
  purchase_complete: 'Hoàn tất mua sắm',
};

function fmtUptime(seconds: number) {
  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  const s = seconds % 60;
  if (d > 0) return `${d} ngày ${h}g ${m}p`;
  if (h > 0) return `${h}g ${m}p ${s}s`;
  if (m > 0) return `${m}p ${s}s`;
  return `${s}s`;
}

function fmtCompact(n: number) {
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(1)}M`;
  if (n >= 1_000) return `${(n / 1_000).toFixed(1)}K`;
  return n.toLocaleString('vi-VN');
}

/** UC11 - Quản trị & Giám sát hệ thống (Admin Monitoring). Không lộ dữ liệu riêng tư của từng gia đình. */
export function AdminPage() {
  const [tab, setTab] = useState<Tab>('monitoring');
  return (
    <>
      <div className="page-head">
        <h1>Quản trị & Giám sát hệ thống</h1>
      </div>
      <div className="seg" style={{ marginBottom: 14, flexWrap: 'wrap' }}>
        {(
          [
            ['monitoring', '📊 Giám sát'],
            ['ai-logs', '🤖 Nhật ký AI'],
            ['logs', '📜 Nhật ký hệ thống'],
            ['users', '👥 Người dùng'],
            ['category', '🏷️ Danh mục'],
            ['unit', '⚖️ Đơn vị'],
          ] as const
        ).map(([k, v]) => (
          <button key={k} className={tab === k ? 'on' : ''} onClick={() => setTab(k)}>{v}</button>
        ))}
      </div>
      {tab === 'monitoring' && <Monitoring />}
      {tab === 'ai-logs' && <AiLogs />}
      {tab === 'logs' && <Logs />}
      {tab === 'users' && <Users />}
      {(tab === 'category' || tab === 'unit') && <Catalog key={tab} kind={tab} />}
    </>
  );
}

// ===================== 1. MONITORING DASHBOARD =====================

function Monitoring() {
  const [days, setDays] = useState(14);
  const [autoRefresh, setAutoRefresh] = useState(true);
  const { data, loading, error, reload } = useLoad(() => adminApi.monitoring(days), [days]);

  useEffect(() => {
    if (!autoRefresh) return;
    const t = setInterval(() => { reload(); }, 30_000);
    return () => clearInterval(t);
  }, [autoRefresh, reload]);

  return (
    <>
      <div className="row" style={{ marginBottom: 12 }}>
        <div className="seg">
          {[7, 14, 30].map((d) => (
            <button key={d} className={days === d ? 'on' : ''} onClick={() => setDays(d)}>{d} ngày</button>
          ))}
        </div>
        <button className="ghost" onClick={reload} disabled={loading}>↻ Làm mới</button>
        <label className="row" style={{ fontSize: 13 }}>
          <input type="checkbox" style={{ width: 16 }} checked={autoRefresh} onChange={(e) => setAutoRefresh(e.target.checked)} />
          Tự động cập nhật (30s)
        </label>
        {data && <span className="muted" style={{ fontSize: 12, marginLeft: 'auto' }}>Cập nhật lúc {fmtDateTime(data.generatedAt)}</span>}
      </div>

      <Async loading={loading && !data} error={error} empty={!data} onRetry={reload}>
        {data && <MonitoringBody data={data} />}
      </Async>
    </>
  );
}

function MonitoringBody({ data }: { data: AdminMonitoringData }) {
  const { system, users, groups, sessions, activity, ai, notifications } = data;
  const totalTokens = ai.inputTokensInPeriod + ai.outputTokensInPeriod;
  const totalAiActions = Object.values(ai.actionsByStatus).reduce((a, b) => a + b, 0);
  const aiFailedCount = ai.actionsByStatus.failed ?? 0;
  const aiFailRate = totalAiActions ? Math.round((aiFailedCount / totalAiActions) * 1000) / 10 : 0;

  const pushTotal = notifications.totalInPeriod;
  const pushFailed = notifications.byPushStatus.failed;
  const pushPending = notifications.byPushStatus.pending;

  const maxAuditDay = Math.max(1, ...activity.dailyAudit.map((d) => d.app + d.ai + d.system));
  const maxAiReq = Math.max(1, ...ai.dailyUsage.map((d) => d.requests));

  return (
    <div className="stack">
      {/* Thanh trạng thái sức khỏe hệ thống */}
      <div className="health-strip">
        <div>
          <span className={`health-dot ${system.dbConnected ? '' : 'bad'}`} />
          <b>API & CSDL:</b> {system.dbConnected ? `Hoạt động (${system.dbLatencyMs} ms)` : 'Mất kết nối'}
        </div>
        <div><b>Uptime:</b> {fmtUptime(system.uptimeSeconds)}</div>
        <div><b>RAM:</b> {system.memoryMb.heapUsed} / {system.memoryMb.rss} MB</div>
        <div><b>Runtime:</b> Node {system.nodeVersion} ({system.env})</div>
        <div>
          <b>LLM:</b>{' '}
          {system.ai.configured ? <Pill tone="ok">{system.ai.provider} · {system.ai.model}</Pill> : <Pill tone="warn">Chưa cấu hình AI_API_KEY</Pill>}
        </div>
        <div>
          <b>Push:</b> <Pill tone={system.push.provider === 'fcm' ? 'ok' : 'info'}>{system.push.provider.toUpperCase()}</Pill>
        </div>
      </div>

      {/* Cảnh báo vận hành nếu có lỗi Push hoặc lỗi AI cao */}
      {(pushFailed > 0 || aiFailRate >= 20) && (
        <div className="pending" style={{ margin: 0 }}>
          <b>⚠️ Cảnh báo vận hành:</b>{' '}
          {pushFailed > 0 && <span>Có {pushFailed} thông báo Push gửi thất bại trong {data.days} ngày qua. </span>}
          {aiFailRate >= 20 && <span>Tỉ lệ hành động AI thất bại ở mức cao ({aiFailRate}%).</span>}
        </div>
      )}

      {/* KPI tổng quan */}
      <div className="grid-4">
        <div className="card stat">
          <b style={{ color: 'var(--primary)' }}>{users.total.toLocaleString('vi-VN')}</b>
          Người dùng
          <div className="kpi-sub">
            {users.active} hoạt động · {users.locked} khóa · +{users.newInPeriod} mới
          </div>
        </div>
        <div className="card stat">
          <b style={{ color: 'var(--info)' }}>{groups.family.toLocaleString('vi-VN')}</b>
          Nhóm gia đình
          <div className="kpi-sub">
            TB {groups.avgMembersPerFamily} TV/nhóm · {groups.personal} cá nhân
          </div>
        </div>
        <div className="card stat">
          <b style={{ color: 'var(--primary)' }}>{sessions.activeAuthSessions.toLocaleString('vi-VN')}</b>
          Phiên đang đăng nhập
          <div className="kpi-sub">
            {notifications.activeDevices} thiết bị đăng ký Push
          </div>
        </div>
        <div className="card stat">
          <b style={{ color: 'var(--warn)' }}>{fmtCompact(totalTokens)}</b>
          Token AI ({data.days} ngày)
          <div className="kpi-sub">
            {ai.requestsInPeriod.toLocaleString('vi-VN')} lượt · {ai.totalConversations} hội thoại
          </div>
        </div>
      </div>

      {/* Biểu đồ hoạt động hệ thống & AI */}
      <div className="grid-2">
        <div className="card">
          <div className="row" style={{ marginBottom: 6 }}>
            <h3 style={{ flex: 1 }}>Hoạt động hệ thống theo ngày</h3>
            <span className="muted" style={{ fontSize: 12 }}>{activity.totalAuditLogsInPeriod.toLocaleString('vi-VN')} sự kiện</span>
          </div>
          {activity.dailyAudit.length === 0 ? (
            <p className="muted">Chưa có hoạt động trong {data.days} ngày qua.</p>
          ) : (
            <>
              <div className="chart-cols">
                {activity.dailyAudit.map((d) => {
                  const h = (n: number) => `${Math.round((n / maxAuditDay) * 115)}px`;
                  return (
                    <div key={d.date} className="chart-col" title={`${d.date}: App ${d.app}, AI ${d.ai}, System ${d.system}`}>
                      <div style={{ height: h(d.system), background: 'var(--warn)' }} />
                      <div style={{ height: h(d.ai), background: 'var(--info)' }} />
                      <div style={{ height: h(d.app), background: 'var(--primary)' }} />
                      <div className="chart-lbl">{d.date.slice(8)}</div>
                    </div>
                  );
                })}
              </div>
              <p className="muted" style={{ fontSize: 12, marginBottom: 0 }}>
                ■ <span style={{ color: 'var(--primary)' }}>App ({activity.bySource.app})</span>{' '}
                ■ <span style={{ color: 'var(--info)' }}>AI ({activity.bySource.ai})</span>{' '}
                ■ <span style={{ color: 'var(--warn)' }}>System ({activity.bySource.system})</span>
              </p>
            </>
          )}
        </div>

        <div className="card">
          <div className="row" style={{ marginBottom: 6 }}>
            <h3 style={{ flex: 1 }}>Lưu lượng AI theo ngày</h3>
            <span className="muted" style={{ fontSize: 12 }}>
              In {fmtCompact(ai.inputTokensInPeriod)} · Out {fmtCompact(ai.outputTokensInPeriod)}
            </span>
          </div>
          {ai.dailyUsage.length === 0 ? (
            <p className="muted">Chưa có lượt gọi AI nào trong {data.days} ngày qua.</p>
          ) : (
            <>
              <div className="chart-cols">
                {ai.dailyUsage.map((d) => {
                  const h = `${Math.max(4, Math.round((d.requests / maxAiReq) * 115))}px`;
                  return (
                    <div key={d.date} className="chart-col" title={`${d.date}: ${d.requests} lượt (${(d.inputTokens + d.outputTokens).toLocaleString('vi-VN')} tokens)`}>
                      <div style={{ height: h, background: 'var(--info)', borderRadius: '4px 4px 0 0' }} />
                      <div className="chart-lbl">{d.date.slice(8)}</div>
                    </div>
                  );
                })}
              </div>
              <p className="muted" style={{ fontSize: 12, marginBottom: 0 }}>
                Số lượt chat AI mỗi ngày (di chuột vào cột để xem chi tiết token).
              </p>
            </>
          )}
        </div>
      </div>

      {/* Giám sát AI Actions & Push Queue */}
      <div className="grid-2">
        <div className="card stack">
          <div className="row">
            <h3 style={{ flex: 1 }}>Hành động AI ({totalAiActions})</h3>
            {totalAiActions > 0 && <Pill tone={aiFailRate >= 20 ? 'bad' : 'ok'}>Lỗi {aiFailRate}%</Pill>}
          </div>
          <div className="row">
            {Object.entries(ai.actionsByStatus).map(([status, count]) => {
              const meta = AI_STATUS_META[status] ?? { label: status, tone: 'info' as const };
              return (
                <Pill key={status} tone={count > 0 ? meta.tone : 'info'}>
                  {meta.label}: {count}
                </Pill>
              );
            })}
          </div>
          {ai.topTools.length > 0 ? (
            <table>
              <thead><tr><th>Công cụ AI</th><th className="n">Lượt gọi</th><th className="n">Lỗi</th></tr></thead>
              <tbody>
                {ai.topTools.map((t) => (
                  <tr key={t.tool}>
                    <td><code>{t.tool}</code></td>
                    <td className="n">{t.total}</td>
                    <td className="n" style={{ color: t.failed > 0 ? 'var(--bad)' : undefined }}>{t.failed}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          ) : (
            <p className="muted" style={{ margin: 0 }}>Chưa có hành động AI nào trong kỳ.</p>
          )}
        </div>

        <div className="card stack">
          <div className="row">
            <h3 style={{ flex: 1 }}>Hàng đợi Thông báo & Push ({pushTotal})</h3>
            {pushPending > 0 && <Pill tone="warn">Đang chờ: {pushPending}</Pill>}
          </div>
          {pushTotal > 0 ? (
            <>
              <div className="bars">
                <div style={{ flex: notifications.byPushStatus.sent, background: 'var(--primary)' }} />
                <div style={{ flex: notifications.byPushStatus.pending, background: 'var(--warn)' }} />
                <div style={{ flex: notifications.byPushStatus.failed, background: 'var(--bad)' }} />
                <div style={{ flex: notifications.byPushStatus.skipped, background: '#bdbdbd' }} />
              </div>
              <div className="row" style={{ fontSize: 12 }}>
                <span>■ <b style={{ color: 'var(--primary)' }}>Đã gửi: {notifications.byPushStatus.sent}</b></span>
                <span>■ <b style={{ color: 'var(--warn)' }}>Chờ gửi: {notifications.byPushStatus.pending}</b></span>
                <span>■ <b style={{ color: 'var(--bad)' }}>Thất bại: {notifications.byPushStatus.failed}</b></span>
                <span className="muted">■ Bỏ qua (chưa có thiết bị): {notifications.byPushStatus.skipped}</span>
              </div>
              <table>
                <thead><tr><th>Loại thông báo</th><th className="n">Số lượng</th></tr></thead>
                <tbody>
                  {notifications.byType.map((n) => (
                    <tr key={n.type}>
                      <td>{NOTIF_TYPE_LABELS[n.type] ?? n.type}</td>
                      <td className="n">{n.count}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </>
          ) : (
            <p className="muted" style={{ margin: 0 }}>Chưa có thông báo nào trong {data.days} ngày qua.</p>
          )}
        </div>
      </div>

      {/* Top thao tác hệ thống */}
      <div className="card">
        <h3 style={{ marginBottom: 8 }}>Top thao tác trong {data.days} ngày qua</h3>
        {activity.topActions.length === 0 ? (
          <p className="muted" style={{ margin: 0 }}>Chưa có nhật ký thao tác.</p>
        ) : (
          <table>
            <thead><tr><th>Hành động (action)</th><th className="n">Số lần</th></tr></thead>
            <tbody>
              {activity.topActions.map((a) => (
                <tr key={a.action}>
                  <td><code>{a.action}</code></td>
                  <td className="n">{a.count.toLocaleString('vi-VN')}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>
    </div>
  );
}

// ===================== 2. AI ACTION LOGS =====================

function AiLogs() {
  const [status, setStatus] = useState('');
  const [userId, setUserId] = useState('');
  const [from, setFrom] = useState('');
  const [to, setTo] = useState('');
  const [page, setPage] = useState(1);
  const [items, setItems] = useState<AdminAiActionLog[]>([]);
  const [selected, setSelected] = useState<AdminAiActionLog | null>(null);

  const { data, loading, error, reload } = useLoad(async () => {
    const r = await adminApi.aiLogs({
      status: status || undefined,
      userId: userId.trim() || undefined,
      from: from || undefined,
      to: to || undefined,
      page,
    });
    setItems((prev) => (page === 1 ? r.actions : [...prev, ...r.actions]));
    return r;
  }, [status, userId, from, to, page]);

  const resetPage = (fn: () => void) => {
    fn();
    setPage(1);
  };

  return (
    <>
      <div className="filter-bar">
        <Field label="Trạng thái">
          <select value={status} onChange={(e) => resetPage(() => setStatus(e.target.value))}>
            <option value="">Tất cả</option>
            {Object.entries(AI_STATUS_META).map(([k, v]) => <option key={k} value={k}>{v.label} ({k})</option>)}
          </select>
        </Field>
        <Field label="User ID">
          <input placeholder="VD: 2" value={userId} onChange={(e) => resetPage(() => setUserId(e.target.value))} style={{ width: 100 }} />
        </Field>
        <Field label="Từ ngày"><input type="date" value={from} onChange={(e) => resetPage(() => setFrom(e.target.value))} /></Field>
        <Field label="Đến ngày"><input type="date" value={to} onChange={(e) => resetPage(() => setTo(e.target.value))} /></Field>
        {(status || userId || from || to) && (
          <button className="ghost" onClick={() => { setStatus(''); setUserId(''); setFrom(''); setTo(''); setPage(1); }}>Xóa lọc</button>
        )}
        <button className="ghost" onClick={reload} style={{ marginLeft: 'auto' }}>↻ Tải lại</button>
      </div>

      <Async loading={loading && !items.length} error={error} empty={!items.length} onRetry={reload} emptyText="Không có nhật ký hành động AI phù hợp.">
        <div className="card" style={{ padding: 0, overflowX: 'auto' }}>
          <table>
            <thead>
              <tr><th>Thời gian</th><th>Người dùng</th><th>Công cụ</th><th>Tóm tắt</th><th>Rủi ro</th><th>Trạng thái</th><th>Mã</th><th></th></tr>
            </thead>
            <tbody>
              {items.map((a) => {
                const st = AI_STATUS_META[a.status] ?? { label: a.status, tone: 'info' as const };
                return (
                  <tr key={a.actionId}>
                    <td style={{ whiteSpace: 'nowrap' }}>{fmtDateTime(a.createdAt)}</td>
                    <td>{a.user.name}<div className="muted" style={{ fontSize: 12 }}>#{a.user.id} · {a.user.email}</div></td>
                    <td><code>{a.tool}</code></td>
                    <td>{a.summary}</td>
                    <td><Pill tone={a.riskLevel === 'read' ? 'info' : a.riskLevel === 'write' ? 'warn' : 'bad'}>{a.riskLevel}</Pill></td>
                    <td><Pill tone={st.tone}>{st.label}</Pill></td>
                    <td><code>{a.resultCode ?? '—'}</code></td>
                    <td><button className="small ghost" onClick={() => setSelected(a)}>Chi tiết</button></td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
        {data && data.page < data.totalPages && (
          <div className="row end">
            <span className="muted" style={{ fontSize: 13 }}>Đang hiển thị {items.length}/{data.total}</span>
            <button className="ghost" onClick={() => setPage(page + 1)}>Tải thêm</button>
          </div>
        )}
      </Async>

      {selected && (
        <Modal title={`Chi tiết AI Action #${selected.actionId}`} onClose={() => setSelected(null)} wide>
          <div className="stack">
            <div className="row">
              <b>Công cụ:</b> <code>{selected.tool}</code>
              <b>Trạng thái:</b> <Pill tone={(AI_STATUS_META[selected.status] ?? { tone: 'info' }).tone}>{selected.status}</Pill>
              <b>Mã kết quả:</b> <code>{selected.resultCode ?? '—'}</code>
            </div>
            <div className="muted" style={{ fontSize: 13 }}>
              Người dùng: {selected.user.name} ({selected.user.email}) · Tạo lúc {fmtDateTime(selected.createdAt)}
              {selected.executedAt ? ` · Thực thi lúc ${fmtDateTime(selected.executedAt)}` : ''}
            </div>
            <div>
              <b>Tham số (arguments):</b>
              <pre className="code-pre">{JSON.stringify(selected.arguments, null, 2)}</pre>
            </div>
            <div>
              <b>Kết quả (result):</b>
              <pre className="code-pre">{JSON.stringify(selected.result ?? null, null, 2)}</pre>
            </div>
          </div>
        </Modal>
      )}
    </>
  );
}

// ===================== 3. SYSTEM AUDIT LOGS =====================

function Logs() {
  const [source, setSource] = useState('');
  const [action, setAction] = useState('');
  const [actionQuery, setActionQuery] = useState('');
  const [userId, setUserId] = useState('');
  const [from, setFrom] = useState('');
  const [to, setTo] = useState('');
  const [page, setPage] = useState(1);
  const [logs, setLogs] = useState<AuditLog[]>([]);
  const [selected, setSelected] = useState<AuditLog | null>(null);

  useEffect(() => {
    const t = setTimeout(() => { setActionQuery(action.trim()); setPage(1); }, 350);
    return () => clearTimeout(t);
  }, [action]);

  const { data, loading, error, reload } = useLoad(async () => {
    const r = await adminApi.logs({
      source: source || undefined,
      action: actionQuery || undefined,
      userId: userId.trim() || undefined,
      from: from || undefined,
      to: to || undefined,
      page,
    });
    setLogs((prev) => (page === 1 ? r.logs : [...prev, ...r.logs]));
    return r;
  }, [source, actionQuery, userId, from, to, page]);

  return (
    <>
      <div className="filter-bar">
        <Field label="Nguồn">
          <select value={source} onChange={(e) => { setSource(e.target.value); setPage(1); }}>
            <option value="">Tất cả</option>
            <option value="app">app</option>
            <option value="ai">ai</option>
            <option value="system">system</option>
          </select>
        </Field>
        <Field label="Thao tác (action)">
          <input placeholder="VD: shopping., user.login" value={action} onChange={(e) => setAction(e.target.value)} style={{ width: 180 }} />
        </Field>
        <Field label="User ID">
          <input placeholder="VD: 1" value={userId} onChange={(e) => { setUserId(e.target.value); setPage(1); }} style={{ width: 90 }} />
        </Field>
        <Field label="Từ ngày"><input type="date" value={from} onChange={(e) => { setFrom(e.target.value); setPage(1); }} /></Field>
        <Field label="Đến ngày"><input type="date" value={to} onChange={(e) => { setTo(e.target.value); setPage(1); }} /></Field>
        {(source || action || userId || from || to) && (
          <button className="ghost" onClick={() => { setSource(''); setAction(''); setActionQuery(''); setUserId(''); setFrom(''); setTo(''); setPage(1); }}>Xóa lọc</button>
        )}
        <button className="ghost" onClick={reload} style={{ marginLeft: 'auto' }}>↻ Tải lại</button>
      </div>

      <Async loading={loading && !logs.length} error={error} empty={!logs.length} onRetry={reload} emptyText="Không có nhật ký phù hợp.">
        <div className="card" style={{ padding: 0, overflowX: 'auto' }}>
          <table>
            <thead><tr><th>Thời gian</th><th>Thao tác</th><th>Người thực hiện</th><th>Đối tượng</th><th>Nguồn</th><th></th></tr></thead>
            <tbody>
              {logs.map((l) => (
                <tr key={l.id}>
                  <td style={{ whiteSpace: 'nowrap' }}>{fmtDateTime(l.occurredAt)}</td>
                  <td><code>{l.action}</code></td>
                  <td>{l.actor ? `${l.actor.email} (#${l.actor.id})` : 'hệ thống'}</td>
                  <td>{l.entityType ? `${l.entityType} #${l.entityId}` : '—'}</td>
                  <td>{l.source === 'ai' ? <Pill tone="info">AI</Pill> : l.source === 'system' ? <Pill tone="warn">system</Pill> : l.source}</td>
                  <td>
                    <button className="small ghost" onClick={() => setSelected(l)}>Chi tiết</button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        {data && data.page < data.totalPages && (
          <div className="row end">
            <span className="muted" style={{ fontSize: 13 }}>Đang hiển thị {logs.length}/{data.total}</span>
            <button className="ghost" onClick={() => setPage(page + 1)}>Tải thêm</button>
          </div>
        )}
      </Async>

      {selected && (
        <Modal title={`Chi tiết Audit Log #${selected.id}`} onClose={() => setSelected(null)}>
          <div className="stack">
            <div><b>Thao tác:</b> <code>{selected.action}</code></div>
            <div><b>Thời gian:</b> {fmtDateTime(selected.occurredAt)}</div>
            <div><b>Người thực hiện:</b> {selected.actor ? `${selected.actor.name} (${selected.actor.email}, #${selected.actor.id})` : 'Hệ thống'}</div>
            <div><b>Đối tượng:</b> {selected.entityType ? `${selected.entityType} #${selected.entityId}` : 'Không có'}</div>
            <div><b>Nguồn:</b> {selected.source}{selected.aiActionId ? ` (AI Action #${selected.aiActionId})` : ''}</div>
            <div>
              <b>Metadata:</b>
              <pre className="code-pre">{JSON.stringify(selected.metadata ?? {}, null, 2)}</pre>
            </div>
          </div>
        </Modal>
      )}
    </>
  );
}

// ===================== 4. USERS =====================

function Users() {
  const me = useSession().user;
  const confirm = useConfirm();
  const { run } = useAction();
  const [q, setQ] = useState('');
  const [query, setQuery] = useState('');
  const [page, setPage] = useState(1);
  useEffect(() => {
    const t = setTimeout(() => { setQuery(q); setPage(1); }, 350);
    return () => clearTimeout(t);
  }, [q]);
  const { data, loading, error, reload } = useLoad(() => adminApi.users(query, page), [query, page]);
  return (
    <>
      <div className="row" style={{ marginBottom: 10 }}>
        <input placeholder="🔍 Tìm email, tên, username" value={q} onChange={(e) => setQ(e.target.value)} style={{ maxWidth: 360 }} />
        {data && <span className="muted" style={{ fontSize: 13 }}>Tổng {data.total} tài khoản</span>}
      </div>
      <Async loading={loading} error={error} empty={!data?.users.length} onRetry={reload}>
        <div className="list">
          {data?.users.map((u) => (
            <div key={u.id} className="item">
              <Img src={u.imageUrl} round />
              <div className="grow">
                <div className="title">
                  {u.name}{u.id === me?.id && ' (bạn)'}{' '}
                  {u.systemRole === 'admin' && <Pill tone="warn">Admin</Pill>}{' '}
                  {!u.isActive && <Pill tone="bad">Đã khóa</Pill>}
                </div>
                <div className="sub">
                  #{u.id} · {u.email}{u.username ? ` · @${u.username}` : ''} · {u.groupId ? `nhóm #${u.groupId}${u.groupRole ? ` (${u.groupRole})` : ''}` : 'chưa có nhóm'}
                </div>
              </div>
              {u.id !== me?.id && (
                <>
                  <button className="small ghost" onClick={async () => {
                    if (u.isActive && !(await confirm(`Khóa ${u.email}? Người dùng bị đăng xuất khỏi mọi thiết bị.`, { ok: 'Khóa' }))) return;
                    await run(() => adminApi.updateUser({ userId: u.id, isActive: !u.isActive }), 'Đã cập nhật');
                    reload();
                  }}>{u.isActive ? 'Khóa' : 'Mở khóa'}</button>
                  <button className="small ghost" onClick={async () => {
                    await run(() => adminApi.updateUser({ userId: u.id, systemRole: u.systemRole === 'admin' ? 'user' : 'admin' }), 'Đã cập nhật quyền');
                    reload();
                  }}>{u.systemRole === 'admin' ? 'Thu quyền admin' : 'Cấp quyền admin'}</button>
                </>
              )}
            </div>
          ))}
        </div>
        {data && data.totalPages > 1 && (
          <div className="row end">
            <button className="ghost" disabled={page <= 1} onClick={() => setPage(page - 1)}>‹ Trước</button>
            <span className="muted">Trang {data.page}/{data.totalPages}</span>
            <button className="ghost" disabled={page >= data.totalPages} onClick={() => setPage(page + 1)}>Sau ›</button>
          </div>
        )}
      </Async>
    </>
  );
}

// ===================== 5 & 6. CATALOG (CATEGORY / UNIT) =====================

function Catalog({ kind }: { kind: 'category' | 'unit' }) {
  const confirm = useConfirm();
  const toast = useToast();
  const { run, busy } = useAction();
  const [name, setName] = useState('');
  const [renaming, setRenaming] = useState<{ oldName: string; newName: string } | null>(null);
  const label = kind === 'category' ? 'danh mục' : 'đơn vị';
  const { data, loading, error, reload } = useLoad(() => adminApi.catalog(kind), [kind]);
  return (
    <>
      <div className="row" style={{ maxWidth: 420, marginBottom: 10 }}>
        <input style={{ flex: 1 }} placeholder={`Tên ${label} mới`} value={name} onChange={(e) => setName(e.target.value)} />
        <button disabled={busy} onClick={async () => {
          if (!name.trim()) return;
          if (await run(() => adminApi.create(kind, name.trim()), 'Đã thêm')) { setName(''); reload(); }
        }}>+ Thêm</button>
      </div>
      <Async loading={loading} error={error} empty={!data?.length} onRetry={reload}>
        <div className="list" style={{ maxWidth: 520 }}>
          {data?.map((c) => (
            <div key={c.id} className="item">
              <div className="grow">{c.name}</div>
              <button className="small ghost" onClick={() => setRenaming({ oldName: c.name, newName: c.name })}>Đổi tên</button>
              <button className="small ghost" onClick={async () => {
                if (await confirm(`Xóa "${c.name}"? Không thể xóa nếu đang được thực phẩm sử dụng.`)) {
                  await run(() => adminApi.remove(kind, c.name), 'Đã xóa');
                  reload();
                }
              }}>Xóa</button>
            </div>
          ))}
        </div>
      </Async>
      {renaming && (
        <Modal title={`Đổi tên ${label}`} onClose={() => setRenaming(null)}>
          <Field label={`Tên ${label} mới`}>
            <input
              value={renaming.newName}
              onChange={(e) => setRenaming({ ...renaming, newName: e.target.value })}
              autoFocus
            />
          </Field>
          <div className="row end">
            <button className="ghost" onClick={() => setRenaming(null)}>Hủy</button>
            <button disabled={busy} onClick={async () => {
              const trimmed = renaming.newName.trim();
              if (!trimmed) return toast({ text: `Tên ${label} không được để trống`, error: true });
              if (trimmed === renaming.oldName) return setRenaming(null);
              if (await run(() => adminApi.rename(kind, renaming.oldName, trimmed), 'Đã đổi tên')) {
                setRenaming(null);
                reload();
              }
            }}>Lưu</button>
          </div>
        </Modal>
      )}
    </>
  );
}
