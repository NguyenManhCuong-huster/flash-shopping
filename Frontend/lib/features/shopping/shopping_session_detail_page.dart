import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../auth/session_service.dart';
import '../food/food.dart';
import '../group/group_service.dart';
import './shopping_service.dart';
import './shopping.dart';
import '../../core/model_common.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/base_modal_dialog.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/info_row.dart';
import 'shopping_session_modal.dart';
import '../foodStorage/food_storage_page.dart';
import 'shopping_session_view_model.dart';
import 'create_pending_item_modal.dart';

class ShoppingSessionDetailPage extends StatelessWidget {
  const ShoppingSessionDetailPage({
    super.key,
    required this.sessionId,
    this.openAddItems = false,
  });
  final int sessionId;
  final bool openAddItems;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => ShoppingSessionDetailViewModel(
      c.read<ShoppingService>(),
      c.read<GroupService>(),
      sessionId,
    )..load(),
    child: const _ShoppingDetailView(),
  );
}

class _ShoppingDetailView extends StatefulWidget {
  const _ShoppingDetailView({super.key});
  @override
  State<_ShoppingDetailView> createState() => _ShoppingDetailViewState();
}

class _ShoppingDetailViewState extends State<_ShoppingDetailView> {
  late TextEditingController _quantityController;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShoppingSessionDetailViewModel>();
    final session = context.watch<SessionService>();
    final shoppingSession = vm.shoppingSession;
    final isLeader = session.isLeader;
    final canBuy =
        shoppingSession != null &&
        (isLeader || shoppingSession.assignedTo?.id == session.user?.id) &&
        shoppingSession.pendingItems.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(vm, shoppingSession, isLeader),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildShoppingSessionInfo(vm, shoppingSession, isLeader),
                      const SizedBox(height: 16),
                      _buildPendingShoppingItemsSection(
                        shoppingSession?.pendingItems,
                        vm,
                        canBuy,
                        isLeader,
                      ),
                      const SizedBox(height: 16),
                      _buildPurchasedShoppingItemsSection(
                        shoppingSession?.purchasedItems,
                        vm,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    ShoppingSessionDetailViewModel vm,
    ShoppingSession? session,
    bool isLeader,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButtonWidget(
            icon: LucideIcons.arrowLeft,
            onTap: () {
              Navigator.pop(context);
            },
          ),
          Text(
            'Chi tiết phiên mua sắm',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (session != null && isLeader)
            IconButtonWidget(
              icon: LucideIcons.copyPlus,
              onTap: () async {
                final members = await runAction(context, vm.groupMembers);
                if (members == null || !mounted) return;

                final submitData =
                    await showBaseModalBottomSheet<ShoppingSessionSubmitData>(
                      context: context,
                      title: 'Nhân bản phiên mua sắm',
                      icon: LucideIcons.copyPlus,
                      subtitle: 'Tạo phiên mới từ "${session.name}"',
                      isScrollable: false,
                      child: ShoppingSessionModal(
                        session: session,
                        members: members,
                        initialName: '${session.name} (Bản sao)',
                        submitLabel: 'Tạo phiên bản sao',
                      ),
                    );
                if (submitData == null || !mounted) return;

                final duplicated = await runAction(
                  context,
                  () => vm.duplicateSession(submitData),
                  success: 'Đã tạo phiên mua sắm mới từ bản sao',
                );
                if (duplicated == null || !mounted) return;

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ShoppingSessionDetailPage(sessionId: duplicated.id),
                  ),
                );
              },
            )
          else
            const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildShoppingSessionInfo(
    ShoppingSessionDetailViewModel vm,
    ShoppingSession? session,
    bool isLeader,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session?.name ?? 'Phiên mua sắm',
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (session != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Ngày tạo: ${FormatUtils.formatDateTime(session.createdAt)}',
                        style: TextStyle(
                          color: AppThemeColors.mutedText.resolve(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (session != null) ...[
                IconButton(
                  onPressed: () async {
                    final members = await runAction(context, vm.groupMembers);
                    if (members == null || !context.mounted) return;

                    final submitData =
                        await showBaseModalBottomSheet<
                          ShoppingSessionSubmitData
                        >(
                          context: context,
                          title: 'Chỉnh sửa phiên mua sắm',
                          icon: LucideIcons.shoppingCart,
                          subtitle: 'Chỉnh sửa thông tin phiên mua sắm',
                          child: ShoppingSessionModal(
                            session: session,
                            members: members,
                          ),
                        );
                    if (submitData == null || !context.mounted) return;

                    await runAction(context, () async {
                      await vm.updateSession(submitData);
                      return true;
                    }, success: 'Đã cập nhật phiên mua sắm');
                  },
                  icon: Icon(
                    LucideIcons.squarePen,
                    size: 24,
                    color: AppThemeColors.success.resolve(context),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () async {
                    final confirmed = await confirmDialog(
                      context: context,
                      icon: LucideIcons.trash2,
                      title: 'Xóa danh sách',
                      message:
                          'Xóa "${session.name}" và toàn bộ mục trong danh sách?',
                    );

                    if (!confirmed || !context.mounted) return;

                    final ok = await runAction(context, () async {
                      await vm.deleteSession();
                      return true;
                    }, success: 'Đã xóa danh sách');

                    if (ok == true && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  icon: Icon(
                    LucideIcons.trash2,
                    size: 24,
                    color: AppThemeColors.danger.resolve(context),
                  ),
                ),
              ],
            ],
          ),
          Divider(
            height: 25,
            color: AppThemeColors.divider.resolve(context),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Người mua',
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    session?.assignedTo?.name ?? '--',
                    style: TextStyle(
                      color: AppThemeColors.secondary.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Tiến độ',
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${session?.purchasedItemsCount ?? 0}/${session?.totalItems ?? 0} món',
                    style: TextStyle(
                      color: AppThemeColors.secondary.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (session != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trạng thái',
                  style: TextStyle(
                    color: AppThemeColors.mutedText.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                BadgeWidget(
                  label: session.done
                      ? ShoppingStatus.bought.label
                      : ShoppingStatus.pending.label,
                  badgeColor: session.done
                      ? AppThemeColors.emeraldBadge.resolve(context)
                      : AppThemeColors.amberBadge.resolve(context),
                  labelColor: session.done
                      ? AppThemeColors.emeraldBadgeLabel.resolve(context)
                      : AppThemeColors.amberBadgeLabel.resolve(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InfoRow(
              label: 'Ngày hoàn thành',
              value: session.completedAt == null
                  ? '--/--/----'
                  : FormatUtils.formatDate(session.completedAt!),
            ),
          ],
          if (session?.note != null && session!.note!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppThemeColors.amberCard.resolve(context),
                border: Border.all(
                  color: AppThemeColors.amberBorder.resolve(context),
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.filePenLine,
                        size: 12,
                        color: AppThemeColors.mutedText.resolve(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Ghi chú',
                        style: TextStyle(
                          color: AppThemeColors.mutedText.resolve(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    session.note!,
                    style: TextStyle(
                      color: AppThemeColors.text.resolve(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPendingShoppingItemsSection(
    List<ShoppingItem>? pendingItems,
    ShoppingSessionDetailViewModel vm,
    bool canBuy,
    bool isLeader,
  ) {
    final items = pendingItems ?? [];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Cần mua',
            onPressed: () async {
              final submitData =
                  await showBaseModalBottomSheet<ShoppingItemSubmitData>(
                    context: context,
                    title: 'Thêm món cần mua',
                    icon: LucideIcons.shoppingBasket,
                    subtitle: 'Phiên mua sắm: ${vm.shoppingSession!.name}',
                    child: const CreatePendingItemModal(),
                  );
              if (submitData == null || !context.mounted) return;

              await runAction(context, () async {
                await vm.addItem(submitData);
                return true;
              }, success: 'Đã thêm ${submitData.foodName}');
            },
            subtitle: 'Thêm món cần mua',
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: items.isEmpty,
            onRetry: vm.load,
            emptyText: 'Chưa có món hàng nào trong danh sách cần mua.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildShoppingItemCard(
                  context,
                  item,
                  vm,
                  canBuy: canBuy,
                  editable: isLeader,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchasedShoppingItemsSection(
    List<ShoppingItem>? purchasedItems,
    ShoppingSessionDetailViewModel vm,
  ) {
    final items = purchasedItems ?? [];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Đã mua',
            onPressed: () => pushPage(context, const FoodStoragePage()),
            subtitle: 'Xem kho thực phẩm'
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: null,
            isEmpty: items.isEmpty,
            onRetry: vm.load,
            emptyText: 'Chưa có món hàng nào trong danh sách đã mua.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildShoppingItemCard(
                  context,
                  item,
                  vm,
                  canBuy: false,
                  editable: false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingItemCard(
    BuildContext context,
    ShoppingItem item,
    ShoppingSessionDetailViewModel vm, {
    required bool canBuy,
    required bool editable,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.slateBorder.resolve(context),
            blurRadius: 2,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CategoryType.getCategoryTypeFromId(
                    item.food.category.id,
                  ).badgeColor.resolve(context),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  CategoryType.getCategoryTypeFromId(
                    item.food.category.id,
                  ).icon,
                  size: 16,
                  color: CategoryType.getCategoryTypeFromId(
                    item.food.category.id,
                  ).color.resolve(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.food.name,
                      style: TextStyle(
                        color: AppThemeColors.text.resolve(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (item.note != null && item.note!.isNotEmpty)
                      Text(
                        item.note!,
                        style: TextStyle(
                          color: AppThemeColors.mutedText.resolve(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                '${item.status == ShoppingStatus.pending ? item.quantity : (item.purchasedQuantity ?? item.quantity)} ${item.food.unit.name}',
                style: TextStyle(
                  color: AppThemeColors.secondary.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (item.status == ShoppingStatus.pending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlineButton(
                    onPressed: () async {
                      _quantityController.text = item.quantity.toString();
                      _noteController.text = item.note ?? '';
                      final submitData =
                          await showBaseModalDialog<
                            UpdateShoppingItemSubmitData
                          >(
                            context: context,
                            title: 'Cập nhật mặt hàng ${item.food.name}',
                            subtitle:
                                'Định lượng cần mua: ${FormatUtils.formatQuantityUnit(item.quantity, item.food.unit.name)}',
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomTextFormField(
                                  labelText: 'Định lượng mới',
                                  controller: _quantityController,
                                  suffixText: item.food.unit.name,
                                  keyboardType: TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d*'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                CustomTextFormField(
                                  labelText: 'Ghi chú (Tùy chọn)',
                                  controller: _noteController,
                                  maxLines: 3,
                                  maxLength: 1000,
                                ),
                              ],
                            ),
                            onConfirm: (_) async {
                              final quantity = double.tryParse(
                                _quantityController.text,
                              );
                              if (quantity == null) return;
                              final note = _noteController.text.trim();
                              if (!context.mounted) return;
                              Navigator.pop(
                                context,
                                UpdateShoppingItemSubmitData(
                                  quantity: quantity,
                                  note: note.isEmpty ? null : note,
                                ),
                              );
                            },
                          );
                      if (submitData == null || !context.mounted) return;

                      await runAction(context, () async {
                        await vm.updateItem(item.id, submitData);
                        return true;
                      }, success: 'Cập nhật mặt hàng thành công.');
                    },
                    backgroundColor: AppThemeColors.amberCard.resolve(context),
                    borderColor: AppThemeColors.amberBorder.resolve(context),
                    borderRadius: 4,
                    label: 'Chỉnh sửa',
                    labelColor: AppThemeColors.secondary.resolve(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    saving: false,
                    onPressed: item.status == ShoppingStatus.bought || !canBuy
                        ? null
                        : () async {
                            final submitData =
                                await showBaseModalDialog<
                                  ConfirmPurchasePendingItemSubmitData
                                >(
                                  context: context,
                                  title: 'Xác nhận mua ${item.food.name}',
                                  subtitle:
                                      'Định lượng cần mua: ${FormatUtils.formatQuantityUnit(item.quantity, item.food.unit.name)}',
                                  label: 'Định lượng thực tế',
                                  initial: item.quantity.toString(),
                                  onConfirm: (quantity) async {
                                    if (!context.mounted) return;
                                    Navigator.pop(
                                      context,
                                      ConfirmPurchasePendingItemSubmitData(
                                        quantity: toDouble(quantity),
                                      ),
                                    );
                                  },
                                );
                            if (submitData == null || !context.mounted) return;

                            await runAction(
                              context,
                              () async {
                                await vm.purchaseItem(item, submitData);
                                return true;
                              },
                              success:
                                  'Đã đánh dấu ${item.food.name} là đã mua',
                            );
                          },
                    borderRadius: 4,
                    label: 'Đánh dấu đã mua',
                  ),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }
}
