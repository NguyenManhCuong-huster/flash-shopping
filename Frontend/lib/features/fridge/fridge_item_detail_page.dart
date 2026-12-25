import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../food/food.dart';
import '../../core/model_common.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/widgets_common.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/base_modal_dialog.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/info_row.dart';
import 'fridge_item.dart';
import 'fridge_item_modal.dart';
import 'fridge_item_service.dart';
import 'fridge_item_view_model.dart';

class FridgeItemDetailPage extends StatelessWidget {
  const FridgeItemDetailPage({super.key, required this.fridgeItemId});
  final int fridgeItemId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) =>
        FridgeItemDetailViewModel(c.read<FridgeItemService>(), fridgeItemId)..load(),
    child: const _FridgeItemView(),
  );
}

class _FridgeItemView extends StatefulWidget {
  const _FridgeItemView();

  @override
  State<_FridgeItemView> createState() => _FridgeItemViewState();
}

class _FridgeItemViewState extends State<_FridgeItemView> {
  late TextEditingController _consumedQuantityController =
      TextEditingController();
  late TextEditingController _discardedQuantityController =
      TextEditingController();

  @override
  void dispose() {
    _consumedQuantityController.dispose();
    _discardedQuantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FridgeItemDetailViewModel>();
    final fridgeItem = vm.fridgeItem;
    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, vm),
              const SizedBox(height: 16),
              Expanded(
                child: AsyncSection(
                  loading: vm.loading,
                  error: vm.loadError,
                  isEmpty: fridgeItem == null || vm.loadError != null,
                  onRetry: vm.load,
                  emptyText: 'Thực phẩm trong tủ lạnh không tồn tại.',
                  child: fridgeItem == null
                      ? const SizedBox.shrink()
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              _buildFridgeItemInfo(context, fridgeItem, vm),
                              const SizedBox(height: 16),
                              _buildActionButtons(context, fridgeItem, vm),
                              const SizedBox(height: 16),
                              _buildUsageHistorysSection(
                                context,
                                vm,
                                fridgeItem.usageHistory,
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, FridgeItemDetailViewModel vm) {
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
            'Chi tiết món đồ',
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }

  Widget _buildFridgeItemInfo(
    BuildContext context,
    FridgeItem fridgeItem,
    FridgeItemDetailViewModel vm,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppThemeColors.shadow.resolve(context),
            blurRadius: 2,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CategoryType.getCategoryTypeFromId(
                    fridgeItem.food.category.id,
                  ).badgeColor.resolve(context),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  CategoryType.getCategoryTypeFromId(
                    fridgeItem.food.category.id,
                  ).icon,
                  size: 16,
                  color: CategoryType.getCategoryTypeFromId(
                    fridgeItem.food.category.id,
                  ).color.resolve(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  fridgeItem.food.name,
                  style: TextStyle(
                    color: AppThemeColors.text.resolve(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),

              IconButton(
                onPressed: () async {
                  final submitData =
                      await showBaseModalBottomSheet<FridgeItemSubmitData>(
                        context: context,
                        title: 'Cập nhật thực phẩm',
                        icon: LucideIcons.calendarCheck,
                        subtitle: fridgeItem.purchasedAt == null
                            ? 'Ngày mua: --/--/----'
                            : 'Ngày mua: ${FormatUtils.formatDate(fridgeItem.purchasedAt!)}',
                        child: FridgeItemModal(item: fridgeItem),
                      );
                  if (submitData == null || !context.mounted) return;

                  final ok = await runAction(
                    context,
                    () async {
                      await vm.update(fridgeItem, submitData);
                      return true;
                    },
                    success: 'Đã cập nhật thông tin thực phẩm trong tủ lạnh',
                  );
                  if (ok == true) await vm.load();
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
                  if (await confirmDialog(
                        context: context,
                        icon: LucideIcons.trash2,
                        title: 'Xóa khỏi tủ lạnh',
                        message:
                            'Xóa ${fridgeItem.food.name} khỏi tủ lạnh? (Không tính là tiêu thụ)',
                      ) &&
                      context.mounted) {
                    final ok = await runAction(context, () async {
                      await vm.delete();
                      return true;
                    }, success: 'Đã xóa');
                    if (ok == true && context.mounted) {
                      Navigator.pop(context);
                    }
                  }
                },
                icon: Icon(
                  LucideIcons.trash2,
                  size: 24,
                  color: AppThemeColors.danger.resolve(context),
                ),
              ),
            ],
          ),
          Divider(
            height: 25,
            thickness: 1,
            color: AppThemeColors.divider.resolve(context),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trạng thái',
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 6),
                  BadgeWidget(
                    label: fridgeItem.status.label,
                    badgeColor: fridgeItem.status.badgeColor.resolve(context),
                    labelColor: fridgeItem.status.color.resolve(context),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Định lượng',
                    style: TextStyle(
                      color: AppThemeColors.mutedText.resolve(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${fridgeItem.quantity} ${fridgeItem.food.unit.name}',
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
          const SizedBox(height: 12),
          InfoRow(
            label: 'Ngày hết hạn',
            value: FormatUtils.formatDate(fridgeItem.useWithin),
          ),
          const SizedBox(height: 12),
          InfoRow(label: 'Vị trí', value: fridgeItem.location.label),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Thời gian mua',
            value: fridgeItem.purchasedAt != null
                ? FormatUtils.formatDateTime(fridgeItem.purchasedAt!)
                : '--/--/----',
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Thời gian nhập',
            value: fridgeItem.storedAt != null
                ? FormatUtils.formatDateTime(fridgeItem.storedAt!)
                : '--/--/----',
          ),
          if (fridgeItem.note != null && fridgeItem.note!.isNotEmpty) ...[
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
                    fridgeItem.note!,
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

  Widget _buildActionButtons(
    BuildContext context,
    FridgeItem fridgeItem,
    FridgeItemDetailViewModel vm,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (fridgeItem.status != FridgeItemStatus.expired) ...[
            PrimaryButton(
              saving: vm.saving,
              onPressed: () async {
                final submitData =
                    await showBaseModalDialog<ConsumeFridgeItemSubmitData>(
                      context: context,
                      title: 'Ghi nhận tiêu thụ ${fridgeItem.food.name}',
                      subtitle:
                          'Định lượng còn lại: ${FormatUtils.formatQuantityUnit(fridgeItem.quantity, fridgeItem.food.unit.name)}',
                      label: 'Định lượng sử dụng',
                      initial: fridgeItem.quantity.toString(),
                      onConfirm: (quantity) async {
                        if (!context.mounted) return;
                        Navigator.pop(
                          context,
                          ConsumeFridgeItemSubmitData(
                            quantity: toDouble(quantity),
                            discard: false,
                          ),
                        );
                      },
                    );
                if (submitData == null || !context.mounted) return;

                final ok = await runAction(context, () async {
                  await vm.consume(submitData);
                  return true;
                }, success: 'Đã ghi nhận tiêu thụ thành công');

                if (ok == true) vm.refresh();
              },
              label: 'Đã dùng',
            ),
            const SizedBox(height: 16),
          ],
          OutlineButton(
            onPressed: () async {
              final submitData =
                  await showBaseModalDialog<ConsumeFridgeItemSubmitData>(
                    context: context,
                    title: 'Ghi nhận vứt bỏ ${fridgeItem.food.name}',
                    subtitle:
                        'Định lượng còn lại: ${FormatUtils.formatQuantityUnit(fridgeItem.quantity, fridgeItem.food.unit.name)}',
                    label: 'Định lượng vứt bỏ',
                    initial: fridgeItem.quantity.toString(),
                    onConfirm: (quantity) async {
                      if (!context.mounted) return;
                      Navigator.of(context).pop(
                        ConsumeFridgeItemSubmitData(
                          quantity: toDouble(quantity),
                          discard: true,
                        ),
                      );
                    },
                  );
              if (submitData == null || !context.mounted) return;

              final ok = await runAction(context, () async {
                await vm.consume(submitData);
                return true;
              }, success: 'Đã ghi nhận vứt bỏ thành công');

              if (ok == true) vm.refresh();
            },
            backgroundColor: AppThemeColors.redCard.resolve(context),
            borderColor: AppThemeColors.redBorder.resolve(context),
            label: 'Vứt bỏ / hỏng',
            labelColor: AppColor.red500,
          ),
        ],
      ),
    );
  }

  Widget _buildUsageHistorysSection(
    BuildContext context,
    FridgeItemDetailViewModel vm,
    List<FridgeUsage> history,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Lịch sử sử dụng'),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: history.isEmpty,
            onRetry: vm.load,
            emptyText: 'Chưa có lịch sử sử dụng.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: history.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final entry = history[index];
                return _buildUsageHistoryCard(context, entry);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageHistoryCard(BuildContext context, FridgeUsage entry) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            FormatUtils.formatDateTime(entry.occurredAt),
            style: TextStyle(
              color: AppThemeColors.text.resolve(context),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Đã dùng',
            value: FormatUtils.formatQuantityUnit(
              entry.quantity,
              entry.unitName,
            ),
          ),
          const SizedBox(height: 12),
          InfoRow(
            label: 'Còn lại',
            value: FormatUtils.formatQuantityUnit(
              entry.remainingQuantity,
              entry.unitName,
            ),
          ),
        ],
      ),
    );
  }
}
