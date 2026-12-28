import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/stats/insight_service.dart';
import '../features/fridge/fridge_item_lists_page.dart';
import '../features/meal/meal_plan_lists_page.dart';
import '../features/shopping/shopping_session_lists_page.dart';
import '../core/widgets/widgets_common.dart';
import '../features/home/home_page.dart';
import '../features/setting/setting_page.dart';
import 'utils/app_theme_colors.dart';
import 'utils/app_colors.dart';
import 'push_notification_service.dart';
import './widgets/nav_bar.dart';

class MainScreenLayout extends StatefulWidget {
  const MainScreenLayout({super.key});
  @override
  State<MainScreenLayout> createState() => _MainScreenLayoutState();
}

class _MainScreenLayoutState extends State<MainScreenLayout>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  late final InsightService _insight;

  /// Hàm reload của HomeViewModel, được HomePage đăng ký qua onRegisterReload.
  Future<void> Function()? _reloadHome;
  SharedPreferences? _prefs;
  int _lastNotifiedUnread = 0;
  static const String _lastNotifiedKey = 'last_notified_unread';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _insight = context.read<InsightService>();
    _insight.newArrivals.addListener(_onNewNotifications);
    _loadLastNotified().then((_) => _insight.startPolling());
    PushNotificationService.instance.onForegroundMessage = _insight.checkNow;
  }

  Future<void> _loadLastNotified() async {
    _prefs = await SharedPreferences.getInstance();
    _lastNotifiedUnread = _prefs?.getInt(_lastNotifiedKey) ?? 0;
  }

  @override
  void dispose() {
    PushNotificationService.instance.onForegroundMessage = null;
    WidgetsBinding.instance.removeObserver(this);
    _insight.newArrivals.removeListener(_onNewNotifications);
    _insight.stopPolling();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _insight.checkNow();
  }

  void _onNewNotifications() {
    final n = _insight.newArrivals.value;
    if (n <= 0 || !mounted) return;

    final currentUnread = _insight.unread;

    // Nếu tổng chưa đọc đã giảm (người dùng đã đọc một số thông báo),
    // reset mốc để không bỏ lỡ thông báo mới đến sau này.
    if (currentUnread < _lastNotifiedUnread) {
      _lastNotifiedUnread = 0;
      _prefs?.setInt(_lastNotifiedKey, 0);
    }

    // Chỉ hiện toast khi có thông báo mới thực sự chưa từng được báo.
    if (currentUnread > _lastNotifiedUnread) {
      showToastMessage(context, 'Bạn có $n thông báo nhắc hạn sử dụng mới');
      _lastNotifiedUnread = currentUnread;
      _prefs?.setInt(_lastNotifiedKey, currentUnread);
    }

    _insight.newArrivals.value = 0;
  }

  void onItemTapped(int index) {
    if (index == 0) {
      _reloadHome?.call();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: Stack(
          children: [
            // Nội dung các trang con lấp đầy màn hình
            IndexedStack(
              index: _selectedIndex,
              children: [
                HomePage(
                  onNavigate: onItemTapped,
                  onRegisterReload: (fn) => _reloadHome = fn,
                ),
                const ShoppingSessionListPage(),
                const FridgePage(),
                const MealPlanListPage(),
                const SettingPage(),
              ],
            ),
            // NavBar đè lên phần dưới của nội dung (overlay)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: NavBar(currentIndex: _selectedIndex, onTap: onItemTapped),
            ),
          ],
        ),
      ),
    );
  }
}
