import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

/**
 * Skill "Thực đơn đặc biệt" - dữ liệu nằm ngoài code, trong Backend/skills/diet:
 *   SKILL.md                 quy trình cho agent (trả về kèm list_diet_profiles)
 *   profiles/<code>.json     chỉ số + luật nguyên liệu (máy đọc)
 *   profiles/<code>.md       hướng dẫn chi tiết + thực đơn mẫu (người / agent đọc)
 * Thêm chế độ ăn mới = thêm 2 file vào profiles/, không cần sửa code. Nạp một lần lúc khởi động;
 * file sai cấu trúc làm server dừng ngay để lỗi lộ ra sớm.
 */
export const SKILL_DIR = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../../skills/diet');

export const LEVELS = ['avoid', 'limit', 'prefer'];
const RANK = { ok: 0, limit: 1, avoid: 2 };
const KINDS = ['lifestyle', 'medical'];

const strList = (v) => Array.isArray(v) && v.every((x) => typeof x === 'string' && x.trim() !== '');

function validateProfile(p, file) {
  const fail = (msg) => {
    throw new Error(`[diet skill] ${file}: ${msg}`);
  };
  if (!/^[a-z0-9_]{2,40}$/.test(p.code ?? '')) fail('code phải gồm a-z, 0-9, _');
  if (`${p.code}.json` !== file) fail('tên file phải trùng code');
  if (!p.name || !p.summary) fail('thiếu name / summary');
  if (!KINDS.includes(p.kind)) fail(`kind phải là ${KINDS.join(' | ')}`);
  if (!Array.isArray(p.indicators)) fail('indicators phải là mảng');
  for (const i of p.indicators) if (!i.key || !i.label || !i.target || !i.source) fail(`indicator thiếu key/label/target/source: ${JSON.stringify(i)}`);
  if (!Array.isArray(p.rules) || !p.rules.length) fail('rules phải là mảng khác rỗng');
  for (const r of p.rules) {
    if (!LEVELS.includes(r.level)) fail(`rule.level không hợp lệ: ${r.level}`);
    if (!r.reason) fail('rule thiếu reason');
    if (!r.keywords && !r.categories) fail('rule cần keywords hoặc categories');
    for (const k of ['keywords', 'categories', 'unless', 'except']) if (r[k] !== undefined && !strList(r[k])) fail(`rule.${k} phải là mảng chuỗi`);
    if (r.inSteps && !r.keywords) fail('rule inSteps cần keywords');
  }
}

/** Chuẩn hóa để so khớp theo TỪ: chữ thường, NFC, bỏ ký tự không phải chữ/số, đệm khoảng trắng hai đầu. */
export const norm = (s) => ` ${String(s ?? '').normalize('NFC').toLowerCase().replace(/[^\p{L}\p{N}]+/gu, ' ').trim()} `;
const has = (text, phrase) => text.includes(norm(phrase));

function compileRule(r) {
  return {
    level: r.level,
    reason: r.reason,
    inSteps: !!r.inSteps,
    keywords: r.keywords ?? [],
    categories: new Set((r.categories ?? []).map((c) => c.normalize('NFC').toLowerCase())),
    unless: r.unless ?? [],
    except: r.except ?? [],
  };
}

function loadSkill(dir = SKILL_DIR) {
  const raw = fs.readFileSync(path.join(dir, 'SKILL.md'), 'utf8');
  const instructions = raw.replace(/^---[\s\S]*?---\s*/, '').trim(); // bỏ frontmatter
  const profiles = new Map();
  const pdir = path.join(dir, 'profiles');
  for (const file of fs.readdirSync(pdir).filter((f) => f.endsWith('.json')).sort()) {
    const p = JSON.parse(fs.readFileSync(path.join(pdir, file), 'utf8'));
    validateProfile(p, file);
    const mdFile = path.join(pdir, p.guideline ?? `${p.code}.md`);
    if (!fs.existsSync(mdFile)) throw new Error(`[diet skill] thiếu file hướng dẫn ${path.basename(mdFile)}`);
    profiles.set(p.code, {
      code: p.code, name: p.name, kind: p.kind, summary: p.summary,
      indicators: p.indicators,
      guideline: fs.readFileSync(mdFile, 'utf8').trim(),
      rules: p.rules.map(compileRule),
    });
  }
  return { instructions, profiles };
}

const skill = loadSkill();

export const skillInstructions = () => skill.instructions;
export const listProfiles = () => [...skill.profiles.values()];
export const getProfile = (code) => skill.profiles.get(code) ?? null;

/** Từ khóa của rule khớp với text (đã norm), trừ từ khóa bị một cụm `except` (chứa từ khóa đó, có trong text) hủy. */
function matchedKeywords(rule, text) {
  if (rule.unless.some((u) => has(text, u))) return [];
  return rule.keywords.filter((k) => {
    if (!has(text, k)) return false;
    return !rule.except.some((e) => norm(e).includes(norm(k)) && has(text, e));
  });
}

/**
 * Đánh giá một món theo một chế độ ăn.
 * ingredients: [{ name, category }]   steps: [string] (mô tả các bước nấu)
 * => { verdict: ok|limit|avoid, issues: [{level, food?, inSteps?, keywords, reason}], prefers: [tên nguyên liệu] }
 */
export function evaluate(profile, ingredients = [], steps = []) {
  const issues = [];
  const prefers = new Set();
  const stepTexts = steps.map(norm);
  for (const rule of profile.rules) {
    for (const ing of ingredients) {
      const text = norm(ing.name);
      const cat = String(ing.category ?? '').normalize('NFC').toLowerCase();
      const byCategory = rule.categories.has(cat) && !rule.unless.some((u) => has(text, u));
      const kws = matchedKeywords(rule, text);
      if (!byCategory && !kws.length) continue;
      if (rule.level === 'prefer') prefers.add(ing.name);
      else issues.push({ level: rule.level, food: ing.name, keywords: kws, reason: rule.reason });
    }
    if (rule.inSteps && rule.level !== 'prefer') {
      const kws = [...new Set(stepTexts.flatMap((t) => matchedKeywords(rule, t)))];
      if (kws.length) issues.push({ level: rule.level, inSteps: true, keywords: kws, reason: rule.reason });
    }
  }
  // Một nguyên liệu khớp nhiều rule => giữ mức nặng nhất
  const byFood = new Map();
  const stepIssues = [];
  for (const i of issues) {
    if (i.inSteps) stepIssues.push(i);
    else if (!byFood.has(i.food) || RANK[i.level] > RANK[byFood.get(i.food).level]) byFood.set(i.food, i);
  }
  const kept = [...byFood.values(), ...stepIssues].sort((a, b) => RANK[b.level] - RANK[a.level]);
  const verdict = kept.reduce((v, i) => (RANK[i.level] > RANK[v] ? i.level : v), 'ok');
  return { verdict, issues: kept, prefers: [...prefers].filter((n) => !byFood.has(n)) };
}

/** Đánh giá theo nhiều chế độ ăn: kết luận chung = mức nặng nhất (luật chặt nhất). */
export function evaluateMany(profiles, ingredients, steps) {
  const byProfile = profiles.map((p) => ({ code: p.code, name: p.name, ...evaluate(p, ingredients, steps) }));
  const verdict = byProfile.reduce((v, r) => (RANK[r.verdict] > RANK[v] ? r.verdict : v), 'ok');
  const prefers = [...new Set(byProfile.flatMap((r) => r.prefers))];
  return { verdict, byProfile, prefers };
}

export const verdictRank = (v) => RANK[v];
