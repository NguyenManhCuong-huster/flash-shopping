import { Fragment, useEffect, useState, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { dietApi } from '../api/endpoints';
import type { DietProfileBrief, DietVerdict } from '../api/types';
import { Async, Field, Modal, NeedGroup, Pill, useAction, useLoad } from '../components/ui';
import { useSession } from '../lib/session';

const VERDICT: Record<DietVerdict, { label: string; tone: 'ok' | 'warn' | 'bad' }> = {
  ok: { label: 'Phù hợp', tone: 'ok' },
  limit: { label: 'Dùng hạn chế', tone: 'warn' },
  avoid: { label: 'Không phù hợp', tone: 'bad' },
};

/** Thực đơn đặc biệt: khai báo chế độ ăn, xem hướng dẫn, lọc công thức của gia đình theo chế độ ăn. */
export function DietPage() {
  const s = useSession();
  const profiles = useLoad(() => dietApi.profiles(), []);
  const family = useLoad(() => (s.hasGroup ? dietApi.family() : Promise.resolve(null)), [s.hasGroup]);
  const [guide, setGuide] = useState<string | null>(null);
  const [editing, setEditing] = useState(false);
  const all = profiles.data ?? [];
  const nameOf = (c: string) => all.find((p) => p.code === c)?.name ?? c;

  return (
    <>
      <div className="page-head">
        <h1>Thực đơn đặc biệt</h1>
        <button onClick={() => setEditing(true)}>Chế độ ăn của tôi</button>
        <Link to="/ai" className="btn" style={{ background: 'transparent', color: 'var(--primary)', border: '1px solid var(--line)' }}>🤖 Nhờ AI lên thực đơn</Link>
      </div>
      <p className="muted" style={{ marginTop: 0 }}>
        Thông tin dinh dưỡng tham khảo chung, không thay thế chỉ định của bác sĩ. Người có bệnh lý nên hỏi ý kiến bác sĩ / chuyên gia dinh dưỡng.
      </p>

      <h2>Các chế độ ăn hỗ trợ</h2>
      <Async loading={profiles.loading} error={profiles.error} onRetry={profiles.reload}>
        <div className="grid-3">
          {all.map((p) => (
            <button key={p.code} className="card" style={{ textAlign: 'left', color: '#000', background: '#fff', display: 'block', whiteSpace: 'normal' }} onClick={() => setGuide(p.code)}>
              <div className="row"><b style={{ flex: 1 }}>{p.name}</b><Pill tone={p.kind === 'medical' ? 'info' : 'ok'}>{p.kind === 'medical' ? 'Bệnh lý' : 'Lối sống'}</Pill></div>
              <div className="muted" style={{ fontSize: 13, marginTop: 6 }}>{p.summary}</div>
            </button>
          ))}
        </div>
      </Async>

      {!s.hasGroup ? (
        <><h2>Gia đình</h2><NeedGroup /></>
      ) : (
        <>
          <h2>Chế độ ăn trong gia đình</h2>
          <Async loading={family.loading} error={family.error} onRetry={family.reload}>
            <div className="list">
              {family.data?.members.map((m) => (
                <div key={m.userId} className="item">
                  <span>👤</span>
                  <div className="grow">
                    <div className="title">{m.name}{m.userId === s.user?.id && <span className="muted"> (bạn)</span>}</div>
                    {m.note && <div className="sub">📝 {m.note}</div>}
                  </div>
                  <div className="row" style={{ justifyContent: 'flex-end' }}>
                    {m.profiles.length ? m.profiles.map((p) => <Pill key={p.code} tone="info">{p.name}</Pill>) : <span className="muted">Ăn bình thường</span>}
                  </div>
                </div>
              ))}
            </div>
          </Async>
          {family.data && <RecipeFilter key={family.data.profilesInUse.join(',')} all={all} familyCodes={family.data.profilesInUse} nameOf={nameOf} />}
        </>
      )}

      {guide && <GuideModal code={guide} onClose={() => setGuide(null)} />}
      {editing && <MyDietForm all={all} onClose={(saved) => { setEditing(false); if (saved) family.reload(); }} />}
    </>
  );
}

/** Chọn chế độ ăn (mặc định: mọi chế độ của gia đình) -> danh sách công thức kèm đánh giá. */
function RecipeFilter({ all, familyCodes, nameOf }: { all: DietProfileBrief[]; familyCodes: string[]; nameOf: (c: string) => string }) {
  const [codes, setCodes] = useState<string[]>(familyCodes);
  const [onlyOk, setOnlyOk] = useState(false);
  const { data, loading, error, reload } = useLoad(() => (codes.length ? dietApi.recipes(codes) : Promise.resolve(null)), [codes.join(',')]);
  const toggle = (c: string) => setCodes(codes.includes(c) ? codes.filter((x) => x !== c) : [...codes, c]);
  const list = (data?.recipes ?? []).filter((r) => !onlyOk || r.verdict !== 'avoid');
  return (
    <>
      <h2>Món ăn theo chế độ ăn</h2>
      <div className="chips">
        {all.map((p) => <button key={p.code} className={`chip ${codes.includes(p.code) ? 'on' : ''}`} onClick={() => toggle(p.code)}>{p.name}</button>)}
      </div>
      {codes.length > 1 && <p className="muted" style={{ marginTop: 0 }}>Nấu chung cho nhiều chế độ ăn: món được đánh giá theo luật chặt nhất.</p>}
      {!codes.length ? (
        <div className="card muted">Chọn ít nhất một chế độ ăn để xem món phù hợp.</div>
      ) : (
        <>
          <label className="row" style={{ marginBottom: 8 }}><input type="checkbox" checked={onlyOk} onChange={(e) => setOnlyOk(e.target.checked)} style={{ width: 18 }} /> Ẩn món không phù hợp</label>
          <Async loading={loading} error={error} empty={!list.length} onRetry={reload} emptyText="Chưa có công thức nào. Hãy thêm ở mục Công thức hoặc nhờ trợ lý AI gợi ý.">
            <div className="list">
              {list.map((r) => (
                <Link key={r.recipe.id} to={`/recipes/${r.recipe.id}`} className="item click" style={{ color: '#000', alignItems: 'flex-start' }}>
                  <div className="grow">
                    <div className="title">{r.recipe.name}</div>
                    {r.byProfile.filter((p) => p.verdict !== 'ok').map((p) => (
                      <div key={p.code} className="sub">
                        <b style={{ color: p.verdict === 'avoid' ? 'var(--bad)' : 'var(--warn)' }}>{nameOf(p.code)}:</b>{' '}
                        {p.issues.map((i, k) => (
                          <Fragment key={k}>{k > 0 && '; '}{i.food ?? `cách nấu (${i.keywords.join(', ')})`} - {i.reason.toLowerCase()}</Fragment>
                        ))}
                      </div>
                    ))}
                    {r.prefers.length > 0 && <div className="sub" style={{ color: 'var(--primary)' }}>👍 {r.prefers.join(', ')}</div>}
                    <div className="sub">🧊 Có {r.availability.available}/{r.availability.total} nguyên liệu{r.availability.canCook && ' · nấu được ngay'}</div>
                  </div>
                  <Pill tone={VERDICT[r.verdict].tone}>{VERDICT[r.verdict].label}</Pill>
                </Link>
              ))}
            </div>
          </Async>
          {data && <p className="muted" style={{ fontSize: 12 }}>{data.note}</p>}
        </>
      )}
    </>
  );
}

function GuideModal({ code, onClose }: { code: string; onClose: () => void }) {
  const { data: p, loading, error, reload } = useLoad(() => dietApi.profile(code), [code]);
  return (
    <Modal title={p?.name ?? 'Hướng dẫn'} onClose={onClose} wide>
      <Async loading={loading} error={error} onRetry={reload}>
        {p && (
          <>
            <h3>Chỉ số tham khảo</h3>
            <table>
              <tbody>
                {p.indicators.map((i) => (
                  <tr key={i.key}>
                    <td style={{ width: '30%' }}><b>{i.label}</b></td>
                    <td>{i.target}{i.note && <div className="muted" style={{ fontSize: 12 }}>{i.note}</div>}<div className="muted" style={{ fontSize: 11 }}>Nguồn: {i.source}</div></td>
                  </tr>
                ))}
              </tbody>
            </table>
            <div style={{ marginTop: 12 }}><Markdown text={p.guideline} skipTitle /></div>
          </>
        )}
      </Async>
    </Modal>
  );
}

function MyDietForm({ all, onClose }: { all: DietProfileBrief[]; onClose: (saved: boolean) => void }) {
  const { run, busy } = useAction();
  const [codes, setCodes] = useState<string[]>([]);
  const [note, setNote] = useState('');
  const [loaded, setLoaded] = useState(false);
  useEffect(() => {
    dietApi.me().then((d) => { setCodes(d.profiles); setNote(d.note ?? ''); }).finally(() => setLoaded(true));
  }, []);
  const toggle = (c: string) => setCodes(codes.includes(c) ? codes.filter((x) => x !== c) : [...codes, c]);
  async function save() {
    if (await run(() => dietApi.saveMe(codes, note.trim()), 'Đã lưu chế độ ăn')) onClose(true);
  }
  return (
    <Modal title="Chế độ ăn của tôi" onClose={() => onClose(false)}>
      {!loaded ? <span className="spinner" /> : (
        <div className="stack">
          <p className="muted" style={{ margin: 0 }}>Thành viên trong nhóm và trợ lý AI sẽ dùng thông tin này để gợi ý món phù hợp với bạn.</p>
          {all.map((p) => (
            <label key={p.code} className="row" style={{ flexWrap: 'nowrap', alignItems: 'flex-start' }}>
              <input type="checkbox" checked={codes.includes(p.code)} onChange={() => toggle(p.code)} style={{ width: 18, marginTop: 3 }} />
              <span><b>{p.name}</b><br /><span className="muted" style={{ fontSize: 13 }}>{p.summary}</span></span>
            </label>
          ))}
          <Field label="Ghi chú thêm (dị ứng, món không ăn được...)" hint="Tối đa 500 ký tự">
            <textarea rows={2} maxLength={500} value={note} onChange={(e) => setNote(e.target.value)} />
          </Field>
        </div>
      )}
      <div className="row end">
        <button className="ghost" onClick={() => onClose(false)}>Hủy</button>
        <button onClick={save} disabled={busy || !loaded}>Lưu</button>
      </div>
    </Modal>
  );
}

/** Hiển thị markdown đơn giản của skill (tiêu đề, trích dẫn, danh sách, **đậm**) - dựng phần tử React, không chèn HTML. */
function Markdown({ text, skipTitle }: { text: string; skipTitle?: boolean }) {
  const inline = (s: string) => s.split(/(\*\*[^*]+\*\*)/g).map((part, i) => (part.startsWith('**') && part.endsWith('**') ? <b key={i}>{part.slice(2, -2)}</b> : part));
  const out: ReactNode[] = [];
  let list: string[] = [];
  const flush = () => {
    if (list.length) out.push(<ul key={`ul${out.length}`} style={{ margin: '4px 0 8px', paddingLeft: 20 }}>{list.map((l, i) => <li key={i}>{inline(l)}</li>)}</ul>);
    list = [];
  };
  for (const raw of text.split('\n')) {
    const line = raw.trimEnd();
    if (/^\s*[-*] /.test(line)) { list.push(line.replace(/^\s*[-*] /, '')); continue; }
    flush();
    if (!line.trim()) continue;
    if (line.startsWith('# ')) { if (!skipTitle) out.push(<h2 key={out.length}>{line.slice(2)}</h2>); }
    else if (line.startsWith('## ')) out.push(<h3 key={out.length} style={{ marginTop: 14 }}>{line.slice(3)}</h3>);
    else if (line.startsWith('> ')) out.push(<div key={out.length} className="pending" style={{ margin: '6px 0' }}>{inline(line.slice(2))}</div>);
    else out.push(<p key={out.length} style={{ margin: '4px 0' }}>{inline(line)}</p>);
  }
  flush();
  return <>{out}</>;
}
