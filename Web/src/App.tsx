import { NavLink, Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { Icon } from './components/Icon';
import { useSession } from './lib/session';
import { AuthPage } from './pages/Auth';
import { Dashboard } from './pages/Dashboard';
import { ShoppingPage, ShoppingDetail } from './pages/Shopping';
import { FridgePage, FridgeItemPage } from './pages/Fridge';
import { MealsPage } from './pages/Meals';
import { RecipesPage, RecipeDetail, SuggestionsPage } from './pages/Recipes';
import { FoodsPage } from './pages/Foods';
import { StatsPage } from './pages/Stats';
import { GroupPage, ProfilePage } from './pages/Account';
import { NotificationsPage } from './pages/Notifications';
import { AiPage } from './pages/Ai';
import { AdminPage } from './pages/Admin';
import { DietPage } from './pages/Diet';

const MAIN = [
  { to: '/', icon: 'home', label: 'Trang chủ' },
  { to: '/shopping', icon: 'shopping', label: 'Mua sắm' },
  { to: '/fridge', icon: 'fridge', label: 'Tủ lạnh' },
  { to: '/meals', icon: 'meals', label: 'Bữa ăn' },
];
const MORE = [
  { to: '/recipes', icon: 'recipes', label: 'Công thức' },
  { to: '/suggestions', icon: 'suggestions', label: 'Gợi ý món' },
  { to: '/diet', icon: 'diet', label: 'Thực đơn đặc biệt' },
  { to: '/foods', icon: 'foods', label: 'Thực phẩm' },
  { to: '/stats', icon: 'stats', label: 'Thống kê' },
  { to: '/ai', icon: 'ai', label: 'Trợ lý AI' },
  { to: '/group', icon: 'group', label: 'Nhóm gia đình' },
  { to: '/profile', icon: 'profile', label: 'Hồ sơ' },
];

export default function App() {
  const s = useSession();
  const location = useLocation();
  const section =
    [...MAIN, ...MORE, { to: '/notifications', label: 'Thông báo' }, { to: '/admin', label: 'Quản trị & Giám sát' }].find(
      (n) => n.to !== '/' && location.pathname.startsWith(n.to),
    )?.label ?? 'Tổng quan';

  if (!s.ready) return <div className="center muted"><span className="spinner" /> Đang tải...</div>;
  if (!s.user) return <AuthPage />;

  const roleLabel = s.isAdmin ? 'Quản trị viên' : s.isPersonalGroup ? 'Cá nhân' : s.isLeader ? 'Trưởng nhóm' : 'Thành viên';

  return (
    <div className="layout">
      <aside className="sidebar">
        <NavLink to="/" className="brand">
          <span className="brand-mark"><Icon name="basket" size={25} /></span>
          <span>Đi chợ tiện lợi<small>Bếp gọn, sống xanh</small></span>
        </NavLink>
        <nav className="nav">
          <div className="nav-caption">HẰNG NGÀY</div>
          {MAIN.map((n) => (
            <NavLink key={n.to} to={n.to} end={n.to === '/'}>
              <Icon name={n.icon} />
              <span>{n.label}</span>
            </NavLink>
          ))}
          <NavLink to="/notifications">
            <Icon name="notifications" />
            <span>Thông báo</span>
            {s.unread > 0 && <span className="badge">{s.unread}</span>}
          </NavLink>
          <div className="nav-caption">KHÁM PHÁ & QUẢN LÝ</div>
          {MORE.map((n) => (
            <NavLink key={n.to} to={n.to}>
              <Icon name={n.icon} />
              <span>{n.label}</span>
            </NavLink>
          ))}
          {s.isAdmin && (
            <NavLink to="/admin">
              <Icon name="admin" />
              <span>Quản trị & Giám sát</span>
            </NavLink>
          )}
          <div className="sep" />
          <div className="pad muted" style={{ fontSize: 13 }}>
            {s.user.name}
            <br />
            {s.user.group
              ? s.isPersonalGroup
                ? 'Chế độ cá nhân'
                : `${s.user.group.name} · ${s.isLeader ? 'Trưởng nhóm' : 'Thành viên'}`
              : 'Chưa có nhóm'}
          </div>
          <a href="#" onClick={(e) => { e.preventDefault(); s.logout(); }}>
            <Icon name="logout" />
            <span>Đăng xuất</span>
          </a>
        </nav>
      </aside>

      <main className="main">
        <header className="topbar">
          <div>
            <span className="breadcrumb">{s.isPersonalGroup ? 'Không gian cá nhân' : 'Không gian gia đình'}</span>
            <strong>{section}</strong>
          </div>
          <div className="topbar-right">
            <NavLink className="notification-shortcut" to="/notifications" aria-label="Thông báo">
              <Icon name="notifications" />
              {s.unread > 0 && <span className="notice-dot" />}
            </NavLink>
            <NavLink to="/profile" className="profile-shortcut">
              <span className="avatar-initial">{s.user.name.slice(0, 1).toUpperCase()}</span>
              <span>
                {s.user.name}
                <small>{roleLabel}</small>
              </span>
            </NavLink>
          </div>
        </header>

        <section className="page-content" key={location.pathname}>
          <Routes>
            <Route path="/" element={<Dashboard />} />
            <Route path="/more" element={<Dashboard />} />
            <Route path="/shopping" element={<ShoppingPage />} />
            <Route path="/shopping/:id" element={<ShoppingDetail />} />
            <Route path="/fridge" element={<FridgePage />} />
            <Route path="/fridge/:id" element={<FridgeItemPage />} />
            <Route path="/meals" element={<MealsPage />} />
            <Route path="/recipes" element={<RecipesPage />} />
            <Route path="/recipes/:id" element={<RecipeDetail />} />
            <Route path="/suggestions" element={<SuggestionsPage />} />
            <Route path="/diet" element={<DietPage />} />
            <Route path="/foods" element={<FoodsPage />} />
            <Route path="/stats" element={<StatsPage />} />
            <Route path="/group" element={<GroupPage />} />
            <Route path="/profile" element={<ProfilePage />} />
            <Route path="/notifications" element={<NotificationsPage />} />
            <Route path="/ai" element={<AiPage />} />
            <Route path="/ai/:id" element={<AiPage />} />
            {s.isAdmin && <Route path="/admin" element={<AdminPage />} />}
            <Route path="*" element={<Navigate to="/" replace />} />
          </Routes>
        </section>

        <footer className="app-footer">
          Đi chợ tiện lợi <span>Chăm chút bữa ăn, bớt lãng phí mỗi ngày</span>
        </footer>
      </main>

      {/* Điện thoại: thanh dưới - khu vực trọng yếu trong 1 chạm (NFR04) */}
      <nav className="bottom-nav">
        {MAIN.map((n) => (
          <NavLink key={n.to} to={n.to} end={n.to === '/'}>
            <span className="ic"><Icon name={n.icon} /></span>
            {n.label}
          </NavLink>
        ))}
        <NavLink to="/more">
          <span className="ic"><Icon name="menu" /></span>
          Thêm
        </NavLink>
      </nav>
      <Routes>
        <Route path="/more" element={<MoreMenu />} />
        <Route path="*" element={null} />
      </Routes>
    </div>
  );
}

/** Menu "Thêm" cho màn hình hẹp. */
function MoreMenu() {
  const s = useSession();
  return (
    <div className="backdrop" style={{ alignItems: 'flex-end' }}>
      <div className="modal">
        <div className="list">
          {[
            ...MORE,
            { to: '/notifications', icon: 'notifications', label: `Thông báo${s.unread ? ` (${s.unread})` : ''}` },
            ...(s.isAdmin ? [{ to: '/admin', icon: 'admin', label: 'Quản trị & Giám sát' }] : []),
          ].map((n) => (
            <NavLink key={n.to} to={n.to} className="item click">
              <Icon name={n.icon} />
              <span>{n.label}</span>
            </NavLink>
          ))}
          <a className="item click" href="#" onClick={(e) => { e.preventDefault(); s.logout(); }}>
            <Icon name="logout" />
            <span>Đăng xuất</span>
          </a>
        </div>
        <div className="row end"><NavLink to="/" className="btn">Đóng</NavLink></div>
      </div>
    </div>
  );
}
