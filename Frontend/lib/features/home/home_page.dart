import 'package:di_cho_tien_loi/core/widgets/buttons/outline_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../ai/admin_ai_service.dart';
import '../stats/insight_service.dart';
import '../meal/meal_service.dart';
import '../food/food_service.dart';
import '../auth/session_service.dart';
import '../shopping/shopping_service.dart';
import '../ai/ai.dart';
import '../meal/meal_plan.dart';
import '../shopping/shopping.dart';
import '../shopping/shopping_session_detail_page.dart';
import '../shopping/shopping_session_view_model.dart';
import '../user/user.dart';
import '../ai/ai_conversation_detail_page.dart';
import '../ai/ai_conversation_lists_page.dart';
import '../notifications/notifications_page.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/widgets_common.dart';
import 'home_view_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.onNavigate,
    required this.onRegisterReload,
  });
  final ValueChanged<int> onNavigate;
  /// Đăng ký hàm reload của HomeViewModel để layout cha có thể gọi khi quay về tab 0.
  final void Function(Future<void> Function() reload) onRegisterReload;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomePageViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = HomePageViewModel(
      context.read<FoodService>(),
      context.read<MealPlanService>(),
      context.read<ShoppingService>(),
      context.read<AiService>(),
      context.read<SessionService>(),
    )
      ..load();
    widget.onRegisterReload(_vm.load);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: _HomeView(onNavigate: widget.onNavigate),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionService>();
    final vm = context.watch<HomePageViewModel>();
    final unread = context.watch<InsightService>().unread;
    final user = session.user;
<<<<<<< HEAD
    final expiringFoods = vm.expiring;
    final pendingShoppingItemsCount = vm.shoppingSessions.length;
    final mealPlansCount = vm.mealPlans.length;
    final suggestions = vm.suggestions;
    final mealPlans = vm.mealPlans;
    final shoppingSessions = vm.shoppingSessions;
    // final user = MockData.getCurrentUser();
=======
    final suggestions = vm.suggestions;
    final mealPlans = vm.todayMeals;
    final shoppingItems = vm.pendingItems;
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    return Scaffold(
      backgroundColor: AppColor.transparent,
      body: SafeArea(
<<<<<<< HEAD
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, unread, vm),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeCard(context, user),
                    const SizedBox(height: 16),
                    if (expiringFoods.isNotEmpty) ...[
                      _buildExpiringFoodWarningCard(
                        context,
                        expiringFoods.length,
                      ),
                      const SizedBox(height: 16),
                    ],
                    _buildStatsCardSection(
                      pendingShoppingItemsCount,
                      mealPlansCount,
                    ),
                    const SizedBox(height: 16),
                    _buildAiSuggestionsSection(vm, suggestions),
                    const SizedBox(height: 16),
                    _buildShoppingSessionsSection(vm, shoppingSessions),
                    const SizedBox(height: 16),
                    _buildMealPlansSection(vm, mealPlans),
                  ],
                ),
              ),
            ),
          ],
=======
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 92),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildHeader(context, unread, vm),
              const SizedBox(height: 16),
              _buildWelcomeCard(context, user),
              const SizedBox(height: 16),
              _buildExpiringFoodWarningCard(vm),
              const SizedBox(height: 16),
              _buildStatsCardSection(vm),
              const SizedBox(height: 16),
              _buildAiSuggestionsSection(vm, suggestions),
              // _buildExpiringFoodsSection(),
              const SizedBox(height: 16),
              _buildTodayMealsSection(vm, mealPlans),
              const SizedBox(height: 16),
              _buildShoppingItemsSection(vm, shoppingItems),
            ],
          ),
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int unread, HomePageViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 48,
            fit: BoxFit.contain,
          ),
          Row(
            children: [
              IconButtonWidget(
                icon: LucideIcons.botMessageSquare,
                onTap: () => pushPage(context, const AiConversationsPage()),
              ),
              const SizedBox(width: 16),
              IconButtonWidget(
                onTap: () async {
                  await pushPage(context, const NotificationsPage());
                  vm.load();
                },
                icon: LucideIcons.bell,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, User? user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: user?.imageUrl != null
                ? NetworkImage(user!.imageUrl!)
                : null,
            backgroundColor: AppThemeColors.slateCard.resolve(context),
            child: user?.imageUrl == null
                ? Text(
                    user != null && user.name.isNotEmpty ? user.name[0] : '',
                    style: TextStyle(
                      color: AppThemeColors.muted.resolve(context),
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  FormatUtils.formatWeekdayWithDate(DateTime.now()),
                  style: TextStyle(
                    color: AppThemeColors.muted.resolve(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  user != null ? 'Xin chào, ${user.name}' : 'Xin chào, bạn',
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  Widget _buildExpiringFoodWarningCard(
    BuildContext context,
    int expiringFoodCount,
  ) {
=======
  Widget _buildExpiringFoodWarningCard(HomeViewModel vm) {
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.amberCard.resolve(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppThemeColors.amberBorder.resolve(context)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.alertTriangle,
                      size: 16,
                      color: AppThemeColors.secondary.resolve(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Lưu ý tủ lạnh',
                      style: TextStyle(
                        color: AppThemeColors.secondary.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'Có',
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
<<<<<<< HEAD
                      expiringFoodCount.toString(),
                      style: TextStyle(
                        color: AppThemeColors.secondary.resolve(context),
=======
                      (vm.summary.expiring + vm.summary.expired).toString(),
                      style: const TextStyle(
                        color: AppColor.secondary,
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
<<<<<<< HEAD
                    const SizedBox(width: 8),
                    Text(
                      'thực phẩm sắp hết hạn.',
=======
                    const SizedBox(width: 4),
                    const Text(
                      'món sắp hoặc đã hết hạn.',
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PrimaryButton(
            saving: false,
            onPressed: () => onNavigate(2),
            label: 'Xem ngay',
            icon: LucideIcons.arrowRight,
            buttonColor: AppThemeColors.secondary.resolve(context),
            borderRadius: 8,
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  Widget _buildStatsCardSection(
    int pendingShoppingItemsCount,
    int todayMealCount,
  ) {
=======
  Widget _buildStatsCardSection(HomeViewModel vm) {
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: StatCard(
              icon: LucideIcons.shoppingCart,
<<<<<<< HEAD
              value: '$pendingShoppingItemsCount món',
=======
              value: '${vm.pendingItems.length} món',
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
              title: 'Cần mua',
              subtitle: 'Vui lòng mua ngay',
              color: AppColor.blue500,
              onTap: () => onNavigate(1),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: StatCard(
              icon: LucideIcons.cookingPot,
<<<<<<< HEAD
              value: '$todayMealCount món',
=======
              value: '${vm.todayMeals.length} món',
>>>>>>> 480fe8da6a1b1bdc926dd4684a8eb3de91ae7235
              title: 'Bữa ăn hôm nay',
              subtitle: 'Xem chi tiết bữa ăn dự kiến',
              color: AppColor.amber500,
              onTap: () => onNavigate(3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiSuggestionsSection(
    HomePageViewModel vm,
    List<AiSuggestion> suggestions,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Gợi ý từ trợ lý AI'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: null,
            isEmpty: suggestions.isEmpty,
            onRetry: () => vm.load(),
            emptyText: 'Bạn chưa có gợi ý nào từ trợ lý AI.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              scrollDirection: Axis.vertical,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: suggestions.length > 5 ? 5 : suggestions.length,
              itemBuilder: (context, index) {
                final suggestion = suggestions[index];
                return _buildAiSuggestionCard(context, vm, suggestion);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiSuggestionCard(
    BuildContext context,
    HomePageViewModel vm,
    AiSuggestion suggestion,
  ) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.blueCard.resolve(context),
        border: Border.all(color: AppThemeColors.blueBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.sparkles,
                size: 16,
                color: AppColor.blue500,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  suggestion.title,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              BadgeWidget(
                label: suggestion.type.label,
                badgeColor: suggestion.type.badgeColor.resolve(context),
                labelColor: suggestion.type.color.resolve(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlineButton(
                  onPressed: () =>
                      runAction(context, () => vm.dismiss(suggestion)),
                  backgroundColor: AppThemeColors.redCard.resolve(context),
                  borderColor: AppThemeColors.redBorder.resolve(context),
                  label: 'Bỏ qua',
                  labelColor: AppThemeColors.danger.resolve(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  saving: false,
                  onPressed: () async {
                    final convId = await runAction(
                      context,
                      () => vm.accept(suggestion),
                    );
                    if (convId != null && context.mounted) {
                      await pushPage(
                        context,
                        AiConversationDetailPage(conversationId: convId),
                      );
                      vm.load();
                    }
                  },
                  label: 'Xem chi tiết',
                  buttonColor: AppThemeColors.accent.resolve(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMealPlansSection(HomePageViewModel vm, List<MealPlan> mealPlans) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Thực đơn hôm nay', onPress: () => onNavigate(3)),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: mealPlans.isEmpty,
            onRetry: () => vm.load(),
            emptyText: 'Bạn chưa lên kế hoạch thực đơn hôm nay.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              scrollDirection: Axis.vertical,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: mealPlans.length,
              itemBuilder: (context, index) {
                final mealPlan = mealPlans[index];
                return _buildMealPlanCard(context, mealPlan);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealPlanCard(BuildContext context, MealPlan mealPlan) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppThemeColors.card.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            mealPlan.name,
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          BadgeWidget(
            label: mealPlan.mealPeriod.label,
            badgeColor: mealPlan.mealPeriod.badgeColor.resolve(context),
            labelColor: mealPlan.mealPeriod.labelColor.resolve(context),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingSessionsSection(
    HomePageViewModel vm,
    List<ShoppingSession> shoppingSessions,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Phiên mua sắm hôm nay', onPress: () => onNavigate(1)),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: null,
            isEmpty: shoppingSessions.isEmpty,
            onRetry: () => vm.load(),
            emptyText: 'Bạn chưa có thực phẩm cần mua.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              scrollDirection: Axis.vertical,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: shoppingSessions.length > 5
                  ? 5
                  : shoppingSessions.length,
              itemBuilder: (context, index) {
                final session = shoppingSessions[index];
                return _buildShoppingSessionCard(context, session);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingSessionCard(
    BuildContext context,
    ShoppingSession session,
  ) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        color: AppThemeColors.card.resolve(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppThemeColors.emeraldCard.resolve(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              LucideIcons.shoppingCart,
              size: 20,
              color: AppThemeColors.primary.resolve(context),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  session.name,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    await pushPage(
                      context,
                      ShoppingSessionDetailPage(sessionId: session.id),
                    );
                    if (context.mounted) {
                      context.read<ShoppingSessionViewModel>().refresh();
                    }
                  },
                  icon: Icon(
                    LucideIcons.ellipsisVertical,
                    size: 20,
                    color: AppThemeColors.muted.resolve(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
