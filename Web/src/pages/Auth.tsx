import { useState, type FormEvent } from 'react';
import { ApiError } from '../api/client';
import { authApi } from '../api/endpoints';
import { Icon } from '../components/Icon';
import { Field, useToast } from '../components/ui';
import { useSession } from '../lib/session';

type Mode =
  | { kind: 'login' }
  | { kind: 'register' }
  | { kind: 'verify'; email: string; token: string | null }
  | { kind: 'forgot' }
  | { kind: 'forgot-verify'; email: string; token: string }
  | { kind: 'forgot-reset'; email: string; token: string };

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
/** Giống backend (USERNAME_RE): 4-14 ký tự chữ, số, dấu _ hoặc . */
const USERNAME_RE = /^[A-Za-z0-9_.]{4,14}$/;

/** UC01 - Đăng nhập, đăng ký, xác minh email và quên mật khẩu bằng OTP. */
export function AuthPage() {
  const session = useSession();
  const toast = useToast();
  const [mode, setMode] = useState<Mode>({ kind: 'login' });
  const [form, setForm] = useState({ name: '', username: '', email: '', password: '', confirm: '', code: '' });
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [busy, setBusy] = useState(false);
  const set = (k: keyof typeof form) => (e: { target: { value: string } }) => setForm({ ...form, [k]: e.target.value });

  const switchMode = (next: Mode) => {
    setErrors({});
    setMode(next);
  };

  // NFR05: lỗi chỉ rõ trường, lý do, cách sửa; dữ liệu hợp lệ được giữ lại
  function validate() {
    const e: Record<string, string> = {};
    if (mode.kind === 'verify' || mode.kind === 'forgot-verify') {
      if (!/^\d{6}$/.test(form.code.trim())) e.code = 'Mã xác minh gồm 6 chữ số trong email';
    } else if (mode.kind === 'forgot') {
      if (!EMAIL_RE.test(form.email.trim())) e.email = 'Email không hợp lệ, ví dụ: ten@gmail.com';
    } else if (mode.kind === 'forgot-reset') {
      if (form.password.length < 6 || form.password.length > 20) e.password = `Mật khẩu mới cần 6–20 ký tự (hiện có ${form.password.length})`;
      if (form.confirm !== form.password) e.confirm = 'Mật khẩu nhập lại không khớp';
    } else {
      if (!USERNAME_RE.test(form.username.trim())) e.username = 'Tên người dùng gồm 4–14 ký tự: chữ không dấu, số, dấu _ hoặc .';
      if (mode.kind === 'register' && !EMAIL_RE.test(form.email.trim())) e.email = 'Email không hợp lệ, ví dụ: ten@gmail.com';
      if (form.password.length < 6 || form.password.length > 20) e.password = `Mật khẩu cần 6–20 ký tự (hiện có ${form.password.length})`;
      if (mode.kind === 'register') {
        const n = form.name.trim().length;
        if (n < 4 || n > 29) e.name = 'Họ tên cần từ 4 đến 29 ký tự';
        if (form.confirm !== form.password) e.confirm = 'Mật khẩu nhập lại không khớp';
      }
    }
    setErrors(e);
    return Object.keys(e).length === 0;
  }

  async function submit(ev: FormEvent) {
    ev.preventDefault();
    if (!validate()) return;
    setBusy(true);
    try {
      if (mode.kind === 'login') {
        try {
          await session.login(form.username, form.password);
        } catch (e) {
          // Backend trả kèm email của tài khoản chưa xác minh => gửi lại mã tới email đó
          const email: string | undefined = e instanceof ApiError ? e.data?.email : undefined;
          if (e instanceof ApiError && e.code === '00044' && email) {
            const token = await authApi.sendCode(email).catch(() => null);
            toast({ text: 'Email chưa được xác minh. Mã mới đã được gửi.' });
            switchMode({ kind: 'verify', email, token });
            return;
          }
          throw e;
        }
      } else if (mode.kind === 'register') {
        const token = await authApi.register({ username: form.username.trim(), email: form.email.trim(), password: form.password, name: form.name.trim() });
        toast({ text: 'Đăng ký thành công. Mã xác minh đã được gửi tới email.' });
        setForm((f) => ({ ...f, code: '' }));
        switchMode({ kind: 'verify', email: form.email.trim(), token });
      } else if (mode.kind === 'verify') {
        let token = mode.token;
        if (!token) token = await authApi.sendCode(mode.email);
        if (!token) {
          toast({ text: 'Email đã được xác minh, hãy đăng nhập.' });
          switchMode({ kind: 'login' });
          return;
        }
        await authApi.verify(form.code.trim(), token);
        toast({ text: 'Xác minh thành công. Hãy đăng nhập.' });
        switchMode({ kind: 'login' });
      } else if (mode.kind === 'forgot') {
        const email = form.email.trim();
        const token = await authApi.sendResetCode(email);
        toast({ text: `Mã đặt lại mật khẩu đã được gửi tới ${email}` });
        setForm((f) => ({ ...f, code: '' }));
        switchMode({ kind: 'forgot-verify', email, token });
      } else if (mode.kind === 'forgot-verify') {
        await authApi.verifyResetCode(form.code.trim(), mode.token);
        toast({ text: 'Mã xác minh hợp lệ. Hãy nhập mật khẩu mới.' });
        setForm((f) => ({ ...f, password: '', confirm: '' }));
        switchMode({ kind: 'forgot-reset', email: mode.email, token: mode.token });
      } else {
        await authApi.resetPassword(mode.email, mode.token, form.password);
        toast({ text: 'Đặt lại mật khẩu thành công. Hãy đăng nhập bằng mật khẩu mới.' });
        setForm((f) => ({ ...f, password: '', confirm: '', code: '' }));
        switchMode({ kind: 'login' });
      }
    } catch (e) {
      toast({ text: (e as Error).message, error: true });
    } finally {
      setBusy(false);
    }
  }

  async function resend() {
    if (mode.kind !== 'verify' && mode.kind !== 'forgot-verify') return;
    try {
      const token = mode.kind === 'verify' ? await authApi.sendCode(mode.email) : await authApi.sendResetCode(mode.email);
      if (mode.kind === 'verify') setMode({ ...mode, token });
      else if (token) setMode({ ...mode, token });
      toast({ text: `Đã gửi mã mới tới ${mode.email}` });
    } catch (e) {
      toast({ text: (e as Error).message, error: true });
    }
  }

  const title =
    mode.kind === 'login'
      ? 'Chào mừng trở lại'
      : mode.kind === 'register'
        ? 'Tạo tài khoản'
        : mode.kind === 'verify'
          ? 'Xác minh email'
          : mode.kind === 'forgot'
            ? 'Quên mật khẩu'
            : mode.kind === 'forgot-verify'
              ? 'Xác minh mã OTP'
              : 'Đặt mật khẩu mới';

  const subtitle =
    mode.kind === 'login'
      ? 'Mua sắm, tủ lạnh và bữa ăn cho cả nhà'
      : mode.kind === 'register'
        ? 'Tạo tài khoản mới'
        : mode.kind === 'verify'
          ? `Nhập mã 6 số đã gửi tới ${mode.email}`
          : mode.kind === 'forgot'
            ? 'Nhập email đã đăng ký để nhận mã đặt lại mật khẩu'
            : mode.kind === 'forgot-verify'
              ? `Nhập mã 6 số đặt lại mật khẩu đã gửi tới ${mode.email}`
              : `Đặt mật khẩu mới cho ${mode.email}`;

  const submitLabel =
    mode.kind === 'login'
      ? 'Đăng nhập'
      : mode.kind === 'register'
        ? 'Đăng ký'
        : mode.kind === 'forgot'
          ? 'Gửi mã OTP'
          : mode.kind === 'forgot-reset'
            ? 'Đặt lại mật khẩu'
            : 'Xác minh';

  return (
    <div className="auth">
      <aside className="auth-story">
        <div className="auth-brand"><Icon name="basket" size={28} /> Đi chợ tiện lợi</div>
        <div className="auth-intro">
          <span className="auth-kicker">MỘT GÓC BẾP, CẢ GIA ĐÌNH</span>
          <h2>Đi chợ gọn hơn.<br />Bữa ăn vui hơn.</h2>
          <p>Cùng lên danh sách, chăm chút tủ lạnh và chuẩn bị những bữa ăn đủ đầy.</p>
        </div>
        <div className="pantry-illustration" aria-hidden="true">
          <div className="pantry-shelf">
            <Icon name="foods" size={56} />
            <Icon name="diet" size={60} />
            <Icon name="fridge" size={70} />
          </div>
          <span>Từ danh sách nhỏ đến bữa cơm nhà</span>
        </div>
        <div className="auth-story-footer">Mua đúng thứ cần. Dùng hết thứ có.</div>
      </aside>
      <div className="auth-form-area">
        <form className="card stack" onSubmit={submit} noValidate>
          <div style={{ textAlign: 'center' }}>
            <div className="login-symbol"><Icon name="basket" size={30} /></div>
            <h1>{title}</h1>
            <p className="muted">{subtitle}</p>
          </div>
          {session.expiredMessage && mode.kind === 'login' && <p className="danger">{session.expiredMessage}</p>}

          {(mode.kind === 'verify' || mode.kind === 'forgot-verify') && (
            <Field label="Mã xác minh" error={errors.code} hint="Môi trường dev: xem email tại http://localhost:8025">
              <input value={form.code} onChange={set('code')} maxLength={6} inputMode="numeric" autoFocus style={{ fontSize: 22, letterSpacing: 8, textAlign: 'center' }} />
            </Field>
          )}

          {mode.kind === 'forgot' && (
            <Field label="Email tài khoản" error={errors.email}>
              <input type="email" value={form.email} onChange={set('email')} autoComplete="email" autoFocus />
            </Field>
          )}

          {mode.kind === 'forgot-reset' && (
            <>
              <Field label="Mật khẩu mới (6–20 ký tự)" error={errors.password}>
                <input type="password" value={form.password} onChange={set('password')} autoComplete="new-password" autoFocus />
              </Field>
              <Field label="Nhập lại mật khẩu mới" error={errors.confirm}>
                <input type="password" value={form.confirm} onChange={set('confirm')} autoComplete="new-password" />
              </Field>
            </>
          )}

          {(mode.kind === 'login' || mode.kind === 'register') && (
            <>
              {mode.kind === 'register' && (
                <Field label="Họ tên" error={errors.name}>
                  <input value={form.name} onChange={set('name')} autoFocus />
                </Field>
              )}
              <Field label="Tên người dùng" error={errors.username} hint={mode.kind === 'register' ? 'Dùng để đăng nhập và để trưởng nhóm thêm bạn vào nhóm' : undefined}>
                <input value={form.username} onChange={set('username')} autoComplete="username" autoFocus={mode.kind === 'login'} />
              </Field>
              {mode.kind === 'register' && (
                <Field label="Email" error={errors.email}>
                  <input type="email" value={form.email} onChange={set('email')} autoComplete="email" />
                </Field>
              )}
              <Field label="Mật khẩu" error={errors.password}>
                <input type="password" value={form.password} onChange={set('password')} autoComplete={mode.kind === 'login' ? 'current-password' : 'new-password'} />
              </Field>
              {mode.kind === 'register' && (
                <Field label="Nhập lại mật khẩu" error={errors.confirm}>
                  <input type="password" value={form.confirm} onChange={set('confirm')} />
                </Field>
              )}
            </>
          )}

          <button type="submit" disabled={busy} style={{ width: '100%', justifyContent: 'center', padding: 11 }}>
            {busy && <span className="spinner" />} {submitLabel}
          </button>
          <div className="row" style={{ justifyContent: 'center', gap: 14 }}>
            {mode.kind === 'login' ? (
              <>
                <button type="button" className="link" onClick={() => switchMode({ kind: 'register' })}>Chưa có tài khoản? Đăng ký</button>
                <button type="button" className="link" onClick={() => switchMode({ kind: 'forgot' })}>Quên mật khẩu?</button>
              </>
            ) : (
              <>
                {(mode.kind === 'verify' || mode.kind === 'forgot-verify') && (
                  <button type="button" className="link" onClick={resend}>Gửi lại mã</button>
                )}
                <button type="button" className="link" onClick={() => switchMode({ kind: 'login' })}>Quay lại đăng nhập</button>
              </>
            )}
          </div>
        </form>
        <p className="auth-bottom">Đi chợ tiện lợi · Không gian bếp của gia đình bạn</p>
      </div>
    </div>
  );
}
