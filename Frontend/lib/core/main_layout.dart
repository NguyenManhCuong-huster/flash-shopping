import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/stats/insight_service.dart';
import '../features/fridge/fridge_item_lists_page.dart';
import '../features/meal/meal_plan_lists_page.dart';
import '../features/notifications/notifications_page.dart';
import '../features/shopping/shopping_session_lists_page.dart';
import '../core/widgets/widgets_common.dart';
import '../features/home/home_page.dart';
import '../features/setting/setting_page.dart';
import 'utils/app_theme_colors.dart';
import './widgets/nav_bar.dart';

class MainScreenLayout extends StatefulWidget {
  const MainScreenLayout({super.key});
  @override
  State<MainScreenLayout> createState() => _MainScreenLayoutState();
}

class _MainScreenLayoutState extends State<MainScreenLayout> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  late final InsightService _insight;
  /// Hàm reload của HomeViewModel, được HomePage đăng ký qua onRegisterReload.
  Future<void> Function()? _reloadHome;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _insight = context.read<InsightService>();
    _insight.newArrivals.addListener(_onNewNotifications);
    _insight.startPolling();
  }

  @override
  void dispose() {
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Bạn có $n thông báo nhắc hạn sử dụng mới'),
      action: SnackBarAction(label: 'Xem', onPressed: () => pushPage(context, const NotificationsPage())),
    ));
    _insight.newArrivals.value = 0;
  }

  void onItemTapped(int index) {
    // Khi quay về tab Trang chủ (index 0): reload toàn bộ dữ liệu của HomeViewModel
    // để thực đơn mới tạo ở tab Thực đơn được hiển thị ngay lập tức.
    if (index == 0) {
      _reloadHome?.call();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),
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
            left: 12,
            right: 12,
            bottom: 12,
            child: NavBar(
              currentIndex: _selectedIndex,
              onTap: onItemTapped,
            ),
          ),
        ],
      ),
    );
  }
}
