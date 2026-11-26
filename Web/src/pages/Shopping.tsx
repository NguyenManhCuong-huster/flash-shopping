import { useMemo, useRef, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { ApiError } from '../api/client';
import { groupApi, shoppingApi } from '../api/endpoints';
import type { Food, Location, ShoppingItem, ShoppingSession } from '../api/types';
import { LOCATIONS } from '../api/types';
import { Async, Field, FoodPicker, Modal, NeedGroup, Pill, useAction, useConfirm, useLoad, useToast } from '../components/ui';
import { addDays, fmtDate, isoDate, newKey, parseQty, qtyUnit, today } from '../lib/format';
import { useSession } from '../lib/session';

/** UC03 - các phiên mua sắm của nhóm. */
export function ShoppingPage() {
  const s = useSession();
  const nav = useNavigate();
  const [done, setDone] = useState(false);
  const [mine, setMine] = useState(false);
  const [creating, setCreating] = useState(false);
  const { data, loading, error, reload } = useLoad(() => shoppingApi.sessions({ status: done ? 'done' : 'open', assignedToMe: mine }), [done, mine]);
  if (!s.hasGroup) return <NeedGroup />;
  return (
    <>
      <div className="page-head">
        <h1>Danh sách mua sắm</h1>
        {s.isLeader && <button onClick={() => setCreating(true)}>+ Tạo danh sách</button>}
      </div>
      <div className="row" style={{ marginBottom: 12 }}>
        <div className="seg">
          <button className={!done ? 'on' : ''} onClick={() => setDone(false)}>Đang mở</button>
          <button className={done ? 'on' : ''} onClick={() => setDone(true)}>Đã xong</button>
        </div>
        <button className={`chip ${mine ? 'on' : ''}`} onClick={() => setMine(!mine)}>Giao cho tôi</button>
      </div>
      <Async loading={loading} error={error} empty={!data?.sessions.length} onRetry={reload}
        emptyText={s.isLeader ? 'Chưa có danh sách. Bấm "Tạo danh sách".' : 'Chưa có danh sách nào — trưởng nhóm sẽ tạo và phân công.'}>
        <div className="list">
          {data?.sessions.map((l) => (
            <Link key={l.id} to={`/shopping/${l.id}`} className="item click" style={{ color: '#000' }}>
              <div className="grow">
                <div className="title">{l.name} {l.assignedTo?.id === s.user?.id && <Pill tone="warn">Giao cho tôi</Pill>}</div>
                <div className="sub">Tạo {fmtDate(l.createdAt)} · {l.assignedTo ? `Người mua: ${l.assignedTo.name}` : 'Chưa giao'}</div>
                <div className="progress" style={{ marginTop: 6, maxWidth: 320 }}>
                  <div style={{ width: `${l.progress.total ? (l.progress.purchased / l.progress.total) * 100 : 0}%` }} />
                </div>
              </div>
              <span className="num">{l.progress.purchased}/{l.progress.total}</span>
            </Link>
          ))}
        </div>
      </Async>
      {creating && <SessionForm onClose={() => setCreating(false)} onSaved={(id) => nav(`/shopping/${id}?add=1`)} />}
    </>
  );
}

/** Tạo/sửa phiên (trưởng nhóm). Người được giao chỉ chọn trong thành viên cùng nhóm. */
function SessionForm({ session, onClose, onSaved }: { session?: ShoppingSession; onClose: () => void; onSaved: (id: number) => void }) {
  const { run, busy } = useAction();
  const members = useLoad(() => groupApi.get().then((g) => g.group.members), []);
  const [f, setF] = useState({ name: session?.name ?? 'Đi chợ', assignee: session?.assignedTo?.username ?? '', note: session?.note ?? '' });
  const [err, setErr] = useState('');
  async function save() {
    if (!f.name.trim()) return setErr('Tên danh sách không được để trống');
    if (session) {
      const body: { newName?: string; newAssignToUsername?: string; newNote?: string } = {};
      if (f.name.trim() !== session.name) body.newName = f.name.trim();
<<<<<<< HEAD
      if (f.assignee !== (session.assignedTo?.username ?? '')) body.newAssignToUsername = f.assignee;
      if (f.note !== (session.note ?? '')) body.newNote = f.note;
      if (Object.keys(body).length === 0) return onClose();
=======
      // Backend không cho bỏ giao (chuỗi rỗng) khi sửa => chỉ gửi khi chọn người mới
      if (f.assignee && f.assignee !== (session.assignedTo?.username ?? '')) body.newAssignToUsername = f.assignee;
      if (f.note !== (session.note ?? '')) body.newNote = f.note;
      if (!Object.keys(body).length) return onClose();
>>>>>>> dc8589c (Web: sync with new backend API and add diet page)
      if (await run(() => shoppingApi.update(session.id, body), 'Đã cập nhật danh sách')) onSaved(session.id);
    } else {
      const r = await run(() => shoppingApi.create({ name: f.name.trim(), assignToUsername: f.assignee || undefined, note: f.note || undefined }), 'Đã tạo danh sách. Hãy thêm món cần mua.');
      if (r) onSaved(r.data.sessionId);
    }
  }
  return (
    <Modal title={session ? 'Sửa danh sách' : 'Tạo danh sách mua sắm'} onClose={onClose}>
      <div className="stack">
        <Field label="Tên danh sách" error={err}><input value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} autoFocus /></Field>
        <Field label="Giao cho" hint="Chỉ chọn được thành viên cùng nhóm đã đặt tên người dùng">
          <select value={f.assignee} onChange={(e) => setF({ ...f, assignee: e.target.value })}>
            {(!session || !session.assignedTo) && <option value="">Chưa giao</option>}
            {members.data?.filter((m) => m.username).map((m) => <option key={m.id} value={m.username!}>{m.name} (@{m.username})</option>)}
          </select>
        </Field>
        <Field label="Ghi chú"><textarea rows={2} value={f.note} onChange={(e) => setF({ ...f, note: e.target.value })} /></Field>
      </div>
      <div className="row end">
        <button className="ghost" onClick={onClose}>Hủy</button>
        <button onClick={save} disabled={busy}>{session ? 'Lưu' : 'Tạo và thêm món'}</button>
      </div>
    </Modal>
  );
}

export function ShoppingDetail() {
  const id = Number(useParams().id);
  const me = useSession();
  const nav = useNavigate();
  const confirm = useConfirm();
  const { run } = useAction();
  const [modal, setModal] = useState<'add' | 'edit' | 'buy' | 'fridge' | null>(new URLSearchParams(location.search).get('add') ? 'add' : null);
  const { data: session, loading, error, reload } = useLoad(() => shoppingApi.get(id), [id]);
  const pending = session?.items.filter((t) => t.status === 'pending') ?? [];
  const bought = session?.items.filter((t) => t.status === 'bought') ?? [];
  const inFridge = session?.items.filter((t) => t.status === 'in_fridge') ?? [];
  const canBuy = !!session && (me.isLeader || session.assignedTo?.id === me.user?.id) && pending.length > 0;

  async function editQty(t: ShoppingItem) {
    const v = prompt(`Số lượng ${t.food.name} (${t.food.unit.name})`, String(t.quantity));
    if (v === null) return;
    const q = parseQty(v);
    if (!(q > 0)) return alert('Số lượng phải là số lớn hơn 0');
<<<<<<< HEAD
    await run(() => shoppingApi.updateTask(s!.id, t.id, { newQuantity: q }), 'Đã cập nhật');
=======
    await run(() => shoppingApi.updateItem(id, t.id, { newQuantity: q }), 'Đã cập nhật');
>>>>>>> dc8589c (Web: sync with new backend API and add diet page)
    reload();
  }

  const purchasedRow = (t: ShoppingItem, icon: string) => (
    <div key={t.id} className="item">
      <span>{icon}</span>
      <div className="grow"><div className="title">{t.food.name}</div>
        <div className="sub">{t.purchasedBy?.name}{t.purchasedAt ? ` · ${fmtDate(t.purchasedAt)}` : ''}</div></div>
      <span className="num">{qtyUnit(t.purchasedQuantity ?? t.quantity, t.food.unit.name)}</span>
    </div>
  );

  return (
    <Async loading={loading} error={error} empty={!session} onRetry={reload}>
      {session && (
        <>
          <div className="page-head">
            <h1>{session.name}</h1>
            {canBuy && <button onClick={() => setModal('buy')}>🛍️ Xác nhận đã mua ({pending.length})</button>}
            {bought.length > 0 && <button onClick={() => setModal('fridge')}>🧊 Nhập tủ lạnh ({bought.length})</button>}
            {me.isLeader && (
              <>
                <button className="ghost" onClick={() => setModal('add')}>+ Thêm món</button>
                <button className="ghost" onClick={() => setModal('edit')}>Sửa</button>
                <button className="ghost" onClick={async () => {
                  if (await confirm(`Xóa "${session.name}" và toàn bộ món trong danh sách?`)) {
                    if (await run(() => shoppingApi.remove(session.id), 'Đã xóa danh sách')) nav('/shopping');
                  }
                }}>Xóa</button>
              </>
            )}
          </div>
          <p className="muted">
            Tạo {fmtDate(session.createdAt)} · {session.assignedTo ? `Người mua: ${session.assignedTo.name} (@${session.assignedTo.username})` : 'Chưa giao cho ai'}
            {session.completedAt && ` · Hoàn tất ${fmtDate(session.completedAt)}`}
            {session.note && <><br />📝 {session.note}</>}
          </p>
          <h2>Cần mua ({pending.length})</h2>
          <div className="list">
            {pending.length === 0 && <div className="item muted">Không còn món nào cần mua.</div>}
            {pending.map((t) => (
              <div key={t.id} className="item">
                <span>⬜</span>
                <div className="grow"><div className="title">{t.food.name}</div><div className="sub">{t.food.category.name}</div></div>
                <span className="num">{qtyUnit(t.quantity, t.food.unit.name)}</span>
                {me.isLeader && (
                  <>
                    <button className="small ghost" onClick={() => editQty(t)}>Sửa SL</button>
                    <button className="small ghost" onClick={async () => {
<<<<<<< HEAD
                      if (await confirm(`Xóa ${t.food.name} khỏi danh sách?`)) { await run(() => shoppingApi.removeTask(s.id, t.id), 'Đã xóa'); reload(); }
=======
                      if (await confirm(`Xóa ${t.food.name} khỏi danh sách?`)) { await run(() => shoppingApi.removeItem(id, t.id), 'Đã xóa'); reload(); }
>>>>>>> dc8589c (Web: sync with new backend API and add diet page)
                    }}>Xóa</button>
                  </>
                )}
              </div>
            ))}
          </div>
          {bought.length > 0 && (
            <>
              <h2>Đã mua, chưa nhập tủ lạnh ({bought.length})</h2>
              <div className="list">{bought.map((t) => purchasedRow(t, '🛍️'))}</div>
            </>
          )}
          {inFridge.length > 0 && (
            <>
              <h2>Đã nhập tủ lạnh ({inFridge.length})</h2>
              <div className="list">{inFridge.map((t) => purchasedRow(t, '✅'))}</div>
            </>
          )}
          {modal === 'add' && <AddItems sessionId={session.id} onClose={() => { setModal(null); reload(); }} />}
          {modal === 'edit' && <SessionForm session={session} onClose={() => setModal(null)} onSaved={() => { setModal(null); reload(); }} />}
          {modal === 'buy' && <Purchase session={session} onClose={(ok) => { setModal(null); if (ok) reload(); }} />}
          {modal === 'fridge' && <ToFridge session={session} onClose={(ok) => { setModal(null); if (ok) reload(); }} />}
        </>
      )}
    </Async>
  );
}

/** Thêm nhiều món một lần (mỗi món một request); món lỗi (trùng, ...) được giữ lại để sửa (UC03 - 5a). */
function AddItems({ sessionId, onClose }: { sessionId: number; onClose: () => void }) {
  const toast = useToast();
  const [rows, setRows] = useState<{ key: number; food: Food | null; qty: string }[]>([{ key: 1, food: null, qty: '1' }]);
  const [busy, setBusy] = useState(false);
  const upd = (k: number, patch: Partial<{ food: Food | null; qty: string }>) => setRows(rows.map((r) => (r.key === k ? { ...r, ...patch } : r)));
  async function save() {
    const valid = rows.filter((r) => r.food && parseQty(r.qty) > 0);
    if (!valid.length) return toast({ text: 'Chọn thực phẩm và nhập số lượng > 0 cho ít nhất một dòng', error: true });
    setBusy(true);
    const failed: { key: number; msg: string }[] = [];
    let created = 0;
    for (const r of valid) {
      try {
        await shoppingApi.addItem(sessionId, { foodId: r.food!.id, quantity: parseQty(r.qty) });
        created += 1;
      } catch (e) {
        if (e instanceof ApiError && e.network) {
          failed.push(...valid.slice(valid.indexOf(r)).map((x) => ({ key: x.key, msg: e.message })));
          break;
        }
        failed.push({ key: r.key, msg: (e as Error).message });
      }
    }
    setBusy(false);
    if (!failed.length) {
      toast({ text: `Đã thêm ${created} món` });
      return onClose();
    }
    const failedKeys = new Set(failed.map((f) => f.key));
    setRows(rows.filter((x) => !x.food || failedKeys.has(x.key)));
    const name = (k: number) => rows.find((x) => x.key === k)?.food?.name ?? '';
    toast({ text: `Đã thêm ${created} món. Chưa thêm được:\n${failed.map((f) => `• ${name(f.key)}: ${f.msg}`).join('\n')}`, error: true });
  }
  return (
    <Modal title="Thêm món cần mua" onClose={onClose} wide>
      <div className="stack">
        {rows.map((r) => (
          <div key={r.key} className="row" style={{ flexWrap: 'nowrap' }}>
            <div style={{ flex: 3 }}><FoodPicker value={r.food} onChange={(f) => upd(r.key, { food: f })} /></div>
            <input style={{ flex: 1 }} className="num-input" value={r.qty} onChange={(e) => upd(r.key, { qty: e.target.value })} placeholder="SL" />
            <span className="muted" style={{ width: 40 }}>{r.food?.unit.name}</span>
            <button className="icon" disabled={rows.length === 1} onClick={() => setRows(rows.filter((x) => x.key !== r.key))}>✕</button>
          </div>
        ))}
        <button className="link" onClick={() => setRows([...rows, { key: Date.now(), food: null, qty: '1' }])}>+ Thêm dòng</button>
      </div>
      <div className="row end">
        <button className="ghost" onClick={onClose}>Đóng</button>
        <button onClick={save} disabled={busy}>{busy && <span className="spinner" />} Thêm vào danh sách</button>
      </div>
    </Modal>
  );
}

/**
 * UC04 - Xác nhận đã mua: chọn món và số lượng thực mua; backend xử lý trong MỘT giao dịch.
 * Khóa chống lặp giữ nguyên khi bấm "Thử lại" sau lỗi mạng, đổi nội dung thì sinh khóa mới (NFR10).
 */
function Purchase({ session, onClose }: { session: ShoppingSession; onClose: (ok: boolean) => void }) {
  const toast = useToast();
  const pending = useMemo(() => session.items.filter((t) => t.status === 'pending'), [session]);
  const [items, setItems] = useState(() => Object.fromEntries(pending.map((t) => [t.id, { on: true, qty: String(t.quantity) }])));
  const key = useRef(newKey());
  const [busy, setBusy] = useState(false);
  const upd = (id: number, patch: Partial<(typeof items)[number]>) => {
    key.current = newKey();
    setItems({ ...items, [id]: { ...items[id], ...patch } });
  };
  async function submit() {
    const chosen = pending.filter((t) => items[t.id].on);
    if (!chosen.length) return toast({ text: 'Hãy chọn ít nhất một món đã mua', error: true });
    for (const t of chosen) {
      if (!(parseQty(items[t.id].qty) > 0)) return toast({ text: `Số lượng thực mua của ${t.food.name} phải lớn hơn 0`, error: true });
    }
    setBusy(true);
    try {
      await shoppingApi.purchase(session.id, chosen.map((t) => ({ itemId: t.id, purchasedQuantity: parseQty(items[t.id].qty) })), key.current);
      toast({ text: `Đã xác nhận mua ${chosen.length} món. Bấm "Nhập tủ lạnh" để cất vào tủ.` });
      onClose(true);
    } catch (e) {
      const err = e as { message: string; network?: boolean };
      toast({ text: err.message, error: true, retry: err.network ? submit : undefined });
    } finally {
      setBusy(false);
    }
  }
  return (
    <Modal title="Xác nhận đã mua" onClose={() => onClose(false)} wide>
      <p className="muted">Chọn món đã mua và sửa số lượng thực mua. Sau đó nhập các món này vào tủ lạnh ở bước tiếp theo.</p>
      <table>
        <thead><tr><th></th><th>Món</th><th className="n">Thực mua</th></tr></thead>
        <tbody>
          {pending.map((t) => {
            const d = items[t.id];
            return (
              <tr key={t.id} style={{ opacity: d.on ? 1 : 0.5 }}>
                <td><input type="checkbox" checked={d.on} onChange={(e) => upd(t.id, { on: e.target.checked })} style={{ width: 18 }} /></td>
                <td>{t.food.name}<div className="muted" style={{ fontSize: 12 }}>cần {qtyUnit(t.quantity, t.food.unit.name)}</div></td>
                <td className="n"><input className="num-input" style={{ width: 80 }} value={d.qty} onChange={(e) => upd(t.id, { qty: e.target.value })} disabled={!d.on} /> {t.food.unit.name}</td>
              </tr>
            );
          })}
        </tbody>
      </table>
      <div className="row end">
        <button className="ghost" onClick={() => onClose(false)}>Hủy</button>
        <button onClick={submit} disabled={busy}>{busy && <span className="spinner" />} Xác nhận</button>
      </div>
    </Modal>
  );
}

/** Nhập các món đã mua vào tủ lạnh: hạn dùng + vị trí cho từng món (mỗi món thành một lô riêng). */
function ToFridge({ session, onClose }: { session: ShoppingSession; onClose: (ok: boolean) => void }) {
  const toast = useToast();
  const defaultExpiry = isoDate(addDays(today(), 3));
  const bought = useMemo(() => session.items.filter((t) => t.status === 'bought'), [session]);
  const [items, setItems] = useState(() =>
    Object.fromEntries(bought.map((t) => [t.id, { on: true, useWithin: defaultExpiry, location: 'cool' as Location }])),
  );
  const key = useRef(newKey());
  const [busy, setBusy] = useState(false);
  const upd = (id: number, patch: Partial<(typeof items)[number]>) => {
    key.current = newKey();
    setItems({ ...items, [id]: { ...items[id], ...patch } });
  };
  async function submit() {
    const chosen = bought.filter((t) => items[t.id].on);
    if (!chosen.length) return toast({ text: 'Hãy chọn ít nhất một món', error: true });
    setBusy(true);
    try {
      await shoppingApi.toFridge(session.id, chosen.map((t) => ({ itemId: t.id, useWithin: items[t.id].useWithin, location: items[t.id].location })), key.current);
      toast({ text: `Đã nhập ${chosen.length} món vào tủ lạnh` });
      onClose(true);
    } catch (e) {
      const err = e as { message: string; network?: boolean };
      toast({ text: err.message, error: true, retry: err.network ? submit : undefined });
    } finally {
      setBusy(false);
    }
  }
  return (
    <Modal title="Nhập tủ lạnh" onClose={() => onClose(false)} wide>
      <table>
        <thead><tr><th></th><th>Món</th><th className="n">Số lượng</th><th>Hạn dùng</th><th>Vị trí</th></tr></thead>
        <tbody>
          {bought.map((t) => {
            const d = items[t.id];
            return (
              <tr key={t.id} style={{ opacity: d.on ? 1 : 0.5 }}>
                <td><input type="checkbox" checked={d.on} onChange={(e) => upd(t.id, { on: e.target.checked })} style={{ width: 18 }} /></td>
                <td>{t.food.name}</td>
                <td className="n">{qtyUnit(t.purchasedQuantity ?? t.quantity, t.food.unit.name)}</td>
                <td><input type="date" value={d.useWithin} onChange={(e) => upd(t.id, { useWithin: e.target.value })} disabled={!d.on} /></td>
                <td>
                  <select value={d.location} onChange={(e) => upd(t.id, { location: e.target.value as Location })} disabled={!d.on}>
                    {Object.entries(LOCATIONS).map(([k, v]) => <option key={k} value={k}>{v}</option>)}
                  </select>
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
      <div className="row end">
        <button className="ghost" onClick={() => onClose(false)}>Hủy</button>
        <button onClick={submit} disabled={busy}>{busy && <span className="spinner" />} Nhập tủ lạnh</button>
      </div>
    </Modal>
  );
}
