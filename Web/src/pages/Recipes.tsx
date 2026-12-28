import { useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { recipeApi } from '../api/endpoints';
import type { Food, Recipe } from '../api/types';
import { Async, Field, FoodPicker, Modal, Pill, useAction, useConfirm, useLoad, useToast } from '../components/ui';
import { parseQty, qtyUnit } from '../lib/format';
import { useSession } from '../lib/session';

/** UC07 - danh sách & tìm kiếm công thức. */
export function RecipesPage() {
  const [q, setQ] = useState('');
  const [query, setQuery] = useState('');
  const [adding, setAdding] = useState(false);
  const nav = useNavigate();
  useEffect(() => {
    const t = setTimeout(() => setQuery(q), 350);
    return () => clearTimeout(t);
  }, [q]);
  const { data, loading, error, reload } = useLoad(() => recipeApi.list(query), [query]);
  return (
    <>
      <div className="page-head">
        <h1>Công thức nấu ăn</h1>
        <input style={{ maxWidth: 280 }} placeholder="🔍 Tên món, mô tả" value={q} onChange={(e) => setQ(e.target.value)} />
        <Link to="/suggestions" className="btn" style={{ background: 'transparent', color: 'var(--primary)', border: '1px solid var(--line)' }}>✨ Gợi ý từ tủ lạnh</Link>
        <button onClick={() => setAdding(true)}>+ Thêm công thức</button>
      </div>
      <Async loading={loading} error={error} empty={!data?.recipes.length} onRetry={reload} emptyText="Chưa có công thức nào.">
        <div className="list">
          {data?.recipes.map((r) => (
            <Link key={r.id} to={`/recipes/${r.id}`} className="item click" style={{ color: '#000' }}>
              <span>📖</span>
              <div className="grow">
                <div className="title">
                  {r.name}{' '}
                  {r.cookingTimeMinutes > 0 && <Pill tone="info">⏱ {r.cookingTimeMinutes} phút</Pill>}{' '}
                  {r.servings > 0 && <Pill>🍽 {r.servings} phần</Pill>}
                </div>
                <div className="sub">{r.description}</div>
                {r.ingredients.length > 0 && <div className="sub">Nguyên liệu: {r.ingredients.map((i) => i.foodName).join(', ')}</div>}
              </div>
            </Link>
          ))}
        </div>
      </Async>
      {adding && <RecipeForm onClose={(id) => { setAdding(false); if (id) nav(`/recipes/${id}`); }} />}
    </>
  );
}

export function RecipeDetail() {
  const id = Number(useParams().id);
  const s = useSession();
  const nav = useNavigate();
  const confirm = useConfirm();
  const { run } = useAction();
  const [editing, setEditing] = useState(false);
  const { data: r, loading, error, reload } = useLoad(() => recipeApi.get(id), [id]);
  const canEdit = !!r && (r.createdById === s.user?.id || s.isLeader);
  return (
    <Async loading={loading} error={error} empty={!r} onRetry={reload}>
      {r && (
        <>
          <div className="page-head">
            <h1>{r.name}</h1>
            {canEdit && (
              <>
                <button className="ghost" onClick={() => setEditing(true)}>Sửa</button>
                <button className="ghost" onClick={async () => {
                  if (await confirm(`Xóa công thức "${r.name}"?`)) {
                    if (await run(() => recipeApi.remove(r.id), 'Đã xóa công thức')) nav('/recipes');
                  }
                }}>Xóa</button>
              </>
            )}
          </div>
          <p>{r.description}</p>
          <div className="row" style={{ marginBottom: 10 }}>
            {r.cookingTimeMinutes > 0 && <Pill tone="info">⏱ {r.cookingTimeMinutes} phút</Pill>}
            {r.servings > 0 && <Pill>🍽 {r.servings} khẩu phần</Pill>}
            {r.createdByName && <span className="muted">Người tạo: {r.createdByName}</span>}
          </div>
          <div className="grid-2">
            <div>
              <h2>Nguyên liệu</h2>
              <div className="list">
                {r.ingredients.length === 0 && <div className="item muted">Chưa khai báo nguyên liệu.</div>}
                {r.ingredients.map((i) => (
                  <div key={i.foodId} className="item">
                    <span>{i.isMainIngredient ? '⭐' : '•'}</span>
                    <div className="grow">
                      {i.foodName} {i.isMainIngredient && <Pill tone="warn">chính</Pill>}
                    </div>
                    {i.quantity != null && <span className="num">{qtyUnit(i.quantity, i.unit)}</span>}
                  </div>
                ))}
              </div>
            </div>
            <div>
              <h2>Cách làm</h2>
              <div className="list">
                {r.steps.map((st) => (
                  <div key={st.stepNumber} className="item">
                    <b>{st.stepNumber}.</b>
                    <div className="grow"><div className="title">{st.title}</div><div className="sub" style={{ whiteSpace: 'pre-line' }}>{st.description}</div></div>
                  </div>
                ))}
              </div>
            </div>
          </div>
          {editing && <RecipeForm recipe={r} onClose={(saved) => { setEditing(false); if (saved) reload(); }} />}
        </>
      )}
    </Async>
  );
}

type StepRow = { key: number; title: string; description: string };

function RecipeForm({ recipe, onClose }: { recipe?: Recipe; onClose: (id?: number) => void }) {
  const toast = useToast();
  const [f, setF] = useState({
    name: recipe?.name ?? '',
    description: recipe?.description ?? '',
    cookingTimeMinutes: recipe ? String(recipe.cookingTimeMinutes ?? 0) : '30',
    servings: recipe ? String(recipe.servings ?? 2) : '2',
  });
  const [steps, setSteps] = useState<StepRow[]>(
    recipe?.steps.length ? recipe.steps.map((st, i) => ({ key: i + 1, title: st.title, description: st.description })) : [{ key: 1, title: '', description: '' }],
  );
  const [ings, setIngs] = useState(
    recipe?.ingredients.map((i) => ({
      foodId: i.foodId,
      name: i.foodName,
      unit: i.unit,
      qty: i.quantity == null ? '' : String(i.quantity),
      isMainIngredient: !!i.isMainIngredient,
    })) ?? [],
  );
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [busy, setBusy] = useState(false);
  const updStep = (k: number, patch: Partial<StepRow>) => setSteps(steps.map((x) => (x.key === k ? { ...x, ...patch } : x)));

  async function save() {
    const e: Record<string, string> = {};
    if (!f.name.trim()) e.name = 'Tên món không được để trống';
    if (!f.description.trim()) e.description = 'Mô tả không được để trống';
    const cookMins = Number(f.cookingTimeMinutes);
    if (!Number.isInteger(cookMins) || cookMins < 0 || cookMins > 1440) e.cookingTimeMinutes = 'Số nguyên từ 0 đến 1440 phút';
    const servings = Number(f.servings);
    if (!Number.isInteger(servings) || servings < 1 || servings > 100) e.servings = 'Số nguyên từ 1 đến 100 khẩu phần';
    const filled = steps.filter((x) => x.title.trim() || x.description.trim());
    if (!filled.length) e.steps = 'Cần ít nhất một bước';
    else if (filled.some((x) => !x.title.trim() || !x.description.trim())) e.steps = 'Mỗi bước cần có cả tiêu đề và mô tả';
    if (ings.some((i) => i.qty.trim() && !(parseQty(i.qty) > 0))) e.ings = 'Định lượng phải là số lớn hơn 0 hoặc để trống';
    setErrors(e);
    if (Object.keys(e).length) return;
    const stepBody = filled.map((x, i) => ({ stepNumber: i + 1, title: x.title.trim(), description: x.description.trim() }));
    const ingredients = ings.map((i) => ({
      foodId: i.foodId,
      quantity: i.qty.trim() ? parseQty(i.qty) : null,
      isMainIngredient: i.isMainIngredient,
    }));
    setBusy(true);
    try {
      const r = recipe
        ? await recipeApi.update(recipe.id, {
            newName: f.name.trim(),
            newDescription: f.description.trim(),
            newCookingTimeMinutes: cookMins,
            newServings: servings,
            newSteps: stepBody,
            newIngredients: ingredients,
          })
        : await recipeApi.create({
            name: f.name.trim(),
            description: f.description.trim(),
            cookingTimeMinutes: cookMins,
            servings,
            steps: stepBody,
            ingredients,
          });
      toast({ text: 'Đã lưu công thức' });
      onClose(r.data.recipe.id);
    } catch (err) {
      const ae = err as { message: string; data?: { reason?: string } };
      toast({ text: ae.data?.reason ? `${ae.message}: ${ae.data.reason}` : ae.message, error: true });
    } finally {
      setBusy(false);
    }
  }

  return (
    <Modal title={recipe ? 'Sửa công thức' : 'Thêm công thức'} onClose={() => onClose()} wide>
      <div className="stack">
        <Field label="Tên món" error={errors.name}><input value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} /></Field>
        <Field label="Mô tả ngắn" error={errors.description}><input value={f.description} onChange={(e) => setF({ ...f, description: e.target.value })} /></Field>
        <div className="grid-2">
          <Field label="Thời gian nấu (phút)" error={errors.cookingTimeMinutes}>
            <input type="number" min={0} max={1440} className="num-input" value={f.cookingTimeMinutes} onChange={(e) => setF({ ...f, cookingTimeMinutes: e.target.value })} />
          </Field>
          <Field label="Khẩu phần (người)" error={errors.servings}>
            <input type="number" min={1} max={100} className="num-input" value={f.servings} onChange={(e) => setF({ ...f, servings: e.target.value })} />
          </Field>
        </div>
        <Field label={`Nguyên liệu (${ings.length})`} error={errors.ings}>
          <div className="stack">
            {ings.map((i, idx) => (
              <div key={i.foodId} className="row" style={{ flexWrap: 'nowrap' }}>
                <label title="Nguyên liệu chính" style={{ display: 'inline-flex', alignItems: 'center', gap: 4, fontSize: 12, whiteSpace: 'nowrap' }}>
                  <input type="checkbox" style={{ width: 16 }} checked={i.isMainIngredient} onChange={(e) => setIngs(ings.map((x, k) => (k === idx ? { ...x, isMainIngredient: e.target.checked } : x)))} />
                  ⭐
                </label>
                <span style={{ flex: 2 }}>{i.name}</span>
                <input style={{ flex: 1 }} className="num-input" placeholder="tùy ý" value={i.qty} onChange={(e) => setIngs(ings.map((x, k) => (k === idx ? { ...x, qty: e.target.value } : x)))} />
                <span className="muted" style={{ width: 36 }}>{i.unit}</span>
                <button type="button" className="icon" onClick={() => setIngs(ings.filter((_, k) => k !== idx))}>✕</button>
              </div>
            ))}
            <FoodPicker value={null} placeholder="+ Thêm nguyên liệu..." onChange={(x: Food) => {
              if (ings.some((i) => i.foodId === x.id)) return toast({ text: `${x.name} đã có trong danh sách`, error: true });
              setIngs([...ings, { foodId: x.id, name: x.name, unit: x.unit.name, qty: '', isMainIngredient: ings.length === 0 }]);
            }} />
          </div>
        </Field>
        <Field label="Cách làm" error={errors.steps}>
          <div className="stack">
            {steps.map((st, idx) => (
              <div key={st.key} className="row" style={{ flexWrap: 'nowrap', alignItems: 'flex-start' }}>
                <b style={{ paddingTop: 8 }}>{idx + 1}.</b>
                <div className="stack" style={{ flex: 1, gap: 4 }}>
                  <input placeholder="Tiêu đề bước, ví dụ: Sơ chế" value={st.title} onChange={(e) => updStep(st.key, { title: e.target.value })} />
                  <textarea rows={2} placeholder="Mô tả chi tiết" value={st.description} onChange={(e) => updStep(st.key, { description: e.target.value })} />
                </div>
                <button type="button" className="icon" disabled={steps.length === 1} onClick={() => setSteps(steps.filter((x) => x.key !== st.key))}>✕</button>
              </div>
            ))}
            <button type="button" className="link" onClick={() => setSteps([...steps, { key: Date.now(), title: '', description: '' }])}>+ Thêm bước</button>
          </div>
        </Field>
      </div>
      <div className="row end">
        <button className="ghost" onClick={() => onClose()}>Hủy</button>
        <button onClick={save} disabled={busy}>{busy && <span className="spinner" />} Lưu</button>
      </div>
    </Modal>
  );
}

/** UC09 - Gợi ý món: ưu tiên món nấu được ngay và dùng đồ sắp hết hạn; hiển thị phần thiếu. */
export function SuggestionsPage() {
  const [only, setOnly] = useState(false);
  const { data, loading, error, reload } = useLoad(() => recipeApi.suggest(only), [only]);
  return (
    <>
      <div className="page-head">
        <h1>Gợi ý món từ tủ lạnh</h1>
        <label className="row"><input type="checkbox" checked={only} onChange={(e) => setOnly(e.target.checked)} style={{ width: 18 }} /> Chỉ món nấu được ngay</label>
      </div>
      <Async loading={loading} error={error} empty={!data?.length} onRetry={reload} emptyText={only ? 'Chưa có món nào đủ nguyên liệu.' : 'Hãy thêm công thức để nhận gợi ý.'}>
        <div className="list">
          {data?.map((sg) => (
            <Link key={sg.recipe.id} to={`/recipes/${sg.recipe.id}`} className="item click" style={{ color: '#000' }}>
              <div className="grow">
                <div className="title">{sg.recipe.name}</div>
                {sg.expiringIngredients.length > 0 && <div className="sub" style={{ color: 'var(--warn)' }}>Dùng đồ sắp hết hạn: {sg.expiringIngredients.join(', ')}</div>}
                {sg.missing.length > 0 && (
                  <div className="sub">Còn thiếu: {sg.missing.map((m) => (m.requiredQuantity == null ? m.food.name : `${m.food.name} ${qtyUnit(m.missingQuantity, m.food.unit)}`)).join(', ')}</div>
                )}
              </div>
              {sg.canCook ? <Pill>Nấu được ngay</Pill> : <Pill tone="warn">Có {sg.availableIngredients}/{sg.totalIngredients}</Pill>}
            </Link>
          ))}
        </div>
      </Async>
    </>
  );
}
