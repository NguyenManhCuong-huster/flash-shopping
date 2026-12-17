import 'package:di_cho_tien_loi/core/widgets/async_section.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../food/food_service.dart';
import '../food/food.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/widgets_common.dart';
import './fridge_item_modal.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/base_modal_bottom_sheet.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/buttons/outline_button.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/info_row.dart';
import 'fridge_view_model.dart';
import 'consume_fridge_item_modal.dart';

class FridgeItemDetailPage extends StatelessWidget {
  const FridgeItemDetailPage({super.key, required this.fridgeItemId});
  final int fridgeItemId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) =>
        FridgeItemDetailViewModel(c.read<FoodService>(), fridgeItemId)..load(),
    child: const _FridgeItemView(),
  );
}

class _FridgeItemView extends StatelessWidget {
  const _FridgeItemView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FridgeItemDetailViewModel>();
    final fridgeItem = vm.fridgeItem;
    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, fridgeItem, vm),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [_buildFridgeItemInfo(context, fridgeItem, vm)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    FridgeItem? fridgeItem,
    FridgeItemDetailViewModel vm,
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
    FridgeItem? fridgeItem,
    FridgeItemDetailViewModel vm,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: AsyncSection(
        loading: vm.loading,
        error: vm.loadError,
        isEmpty: fridgeItem == null,
        onRetry: vm.load,
        emptyText:
            'Thực phẩm trong tủ lạnh không tồn tại hoặc đã được dùng hết.',
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppThemeColors.surface.resolve(context),
                border: Border.all(
                  color: AppThemeColors.slateBorder.resolve(context),
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppThemeColors.shadow.resolve(context),
                    blurRadius: 2,
                    offset: Offset(0, 2),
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
                            fridgeItem!.food.category.id,
                          ).badgeColor.resolve(context),
                          border: Border.all(
                            color: CategoryType.getCategoryTypeFromId(
                              fridgeItem.food.category.id,
                            ).color.resolve(context),
                          ),
                          borderRadius: BorderRadius.circular(8),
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
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          fridgeItem.food.name,
                          style: TextStyle(
                            color: AppThemeColors.text.resolve(context),
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () async {
                              final submitData =
                                  await showBaseModalBottomSheet<
                                    FridgeItemSubmitData
                                  >(
                                    context: context,
                                    title: 'Cập nhật thực phẩm',
                                    icon: LucideIcons.calendarCheck,
                                    subtitle:
                                        'Ngày mua: ${FormatUtils.formatDate(fridgeItem.purchasedAt!)}',
                                    child: FridgeItemModal(item: fridgeItem),
                                  );
                              if (submitData == null || !context.mounted)
                                return;

                              final ok = await runAction(
                                context,
                                () async {
                                  await vm.update(fridgeItem, submitData);
                                  return true;
                                },
                                success:
                                    'Đã cập nhật thông tin thực phẩm trong tủ lạnh',
                              );
                              if (ok == true) await vm.load();
                            },
                            icon: const Icon(
                              LucideIcons.squarePen,
                              size: 24,
                              color: AppColor.green500,
                            ),
                          ),
                          const SizedBox(width: 8),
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
                                if (ok == true && context.mounted)
                                  Navigator.pop(context);
                              }
                            },
                            icon: const Icon(
                              LucideIcons.trash2,
                              size: 24,
                              color: AppColor.red500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Divider(
                    height: 17,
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
                              color: AppThemeColors.muted.resolve(context),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          BadgeWidget(
                            label: fridgeItem.status.label,
                            badgeColor: fridgeItem.status.badgeColor.resolve(
                              context,
                            ),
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
                              color: AppThemeColors.muted.resolve(context),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 4),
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
                  const SizedBox(height: 8),
                  InfoRow(
                    label: 'Ngày hết hạn',
                    value: FormatUtils.formatDate(fridgeItem.useWithin),
                  ),
                  const SizedBox(height: 8),
                  InfoRow(label: 'Vị trí', value: fridgeItem.location.label),
                  const SizedBox(height: 8),
                  InfoRow(
                    label: 'Ngày mua',
                    value: FormatUtils.formatDate(fridgeItem.purchasedAt!),
                  ),
                  const SizedBox(height: 8),
                  InfoRow(
                    label: 'Ngày nhập',
                    value: FormatUtils.formatDateTime(fridgeItem.storedAt!),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppThemeColors.amberCard.resolve(context),
                      border: Border.all(
                        color: AppThemeColors.amberBorder.resolve(context),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons.filePenLine,
                              color: AppThemeColors.muted.resolve(context),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Ghi chú',
                              style: TextStyle(
                                color: AppThemeColors.muted.resolve(context),
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          fridgeItem.note ?? 'Không có ghi chú',
                          style: TextStyle(
                            color: AppThemeColors.text.resolve(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              saving: vm.saving,
              onPressed: () =>
                  _consumeItem(context, vm, fridgeItem, discard: false),
              label: 'Đã dùng',
            ),
            const SizedBox(height: 16),
            OutlineButton(
              onPressed: () =>
                  _consumeItem(context, vm, fridgeItem, discard: true),
              backgroundColor: AppThemeColors.redCard.resolve(context),
              borderColor: AppThemeColors.redBorder.resolve(context),
              label: 'Vứt bỏ / hỏng',
              labelColor: AppColor.red500,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _consumeItem(
    BuildContext context,
    FridgeItemDetailViewModel vm,
    FridgeItem item, {
    required bool discard,
  }) async {
    final submitData = await showBaseModalBottomSheet<ConsumeFridgeItemSubmitData>(
      context: context,
      title: discard ? 'Loại bỏ thực phẩm' : 'Ghi nhận tiêu thụ',
      icon: discard ? LucideIcons.trash2 : LucideIcons.circleCheckBig,
      subtitle:
          'Còn ${FormatUtils.formatQuantityUnit(item.quantity, item.food.unit.name)}',
      child: ConsumeFridgeItemModal(item: item, discard: discard),
    );
    if (submitData == null || !context.mounted) return;

    final depleted = await runAction(
      context,
      () => vm.consume(submitData),
      success: discard
          ? 'Đã bỏ ${item.food.name}'
          : 'Đã tiêu thụ ${item.food.name}',
    );
    if (depleted == true && context.mounted) Navigator.pop(context);
  }
}
