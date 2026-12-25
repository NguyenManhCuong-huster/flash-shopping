import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/utils/app_colors.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/buttons/icon_button_widget.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/custom_text_form_field.dart';
import '../../core/widgets/info_box.dart';
import '../../core/widgets/widgets_common.dart';
import 'diet.dart';
import 'diet_service.dart';
import 'diet_detail_page.dart';
import 'diet_view_model.dart';

const _disclaimer =
    'Thông tin dinh dưỡng tham khảo chung, không thay thế chỉ định của bác sĩ. Người có bệnh lý nên hỏi ý kiến bác sĩ/chuyên gia dinh dưỡng.';

/// Trang chế độ ăn cá nhân: tick chọn chế độ ăn, xem hướng dẫn chi tiết và lưu ghi chú riêng.
class MyDietPage extends StatelessWidget {
  const MyDietPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => MyDietViewModel(c.read<DietService>())..load(),
    child: const _MyDietView(),
  );
}

class _MyDietView extends StatefulWidget {
  const _MyDietView();

  @override
  State<_MyDietView> createState() => _MyDietViewState();
}

class _MyDietViewState extends State<_MyDietView> {
  final _noteController = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyDietViewModel>();
    if (!vm.loading && !_filled && vm.dietTypes.isNotEmpty) {
      _noteController.text = vm.note;
      _filled = true;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: AppThemeColors.backGroundGradient.resolve(context),
      ),
      child: Scaffold(
        backgroundColor: AppColor.transparent,
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildHeader(context),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const InfoBox(text: _disclaimer),
                      const SizedBox(height: 16),
                      _buildDietTypesSection(context, vm),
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButtonWidget(
            icon: LucideIcons.arrowLeft,
            onTap: () => Navigator.pop(context),
          ),
          Text(
            'Chế độ ăn của tôi',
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

  Widget _buildDietTypesSection(BuildContext context, MyDietViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Chọn chế độ ăn của bạn'),
          const SizedBox(height: 8),
          Text(
            'Thành viên trong nhóm và trợ lý AI sẽ dùng thông tin này để gợi ý món phù hợp với bạn. Bấm vào từng thẻ để xem hướng dẫn chi tiết.',
            style: TextStyle(
              color: AppThemeColors.mutedText.resolve(context),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          AsyncSection(
            loading: vm.loading,
            error: vm.loadError,
            isEmpty: vm.dietTypes.isEmpty,
            onRetry: vm.load,
            emptyText: 'Chưa có chế độ ăn nào.',
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: vm.dietTypes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final dietType = vm.dietTypes[index];
                return _buildDietTypeCard(context, vm, dietType);
              },
            ),
          ),
          const SizedBox(height: 16),
          CustomTextFormField(
            labelText: 'Ghi chú (tùy chọn)',
            hintText: 'Dị ứng, món không ăn được...',
            controller: _noteController,
            maxLength: 500,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            saving: vm.saving,
            label: 'Lưu chế độ ăn',
            onPressed: () async {
              await runAction(
                context,
                () => vm.save(_noteController.text),
                success: 'Đã lưu chế độ ăn của bạn',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDietTypeCard(
    BuildContext context,
    MyDietViewModel vm,
    DietType dietType,
  ) {
    final isSelected = vm.selected.contains(dietType.code);
    return GestureDetector(
      onTap: () => vm.toggle(dietType.code),
      child: Container(
        padding: const EdgeInsets.all(12),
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
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSelected ? LucideIcons.squareCheck : LucideIcons.square,
                  size: 24,
                  color: isSelected
                      ? AppThemeColors.primary.resolve(context)
                      : AppThemeColors.mutedBackground.resolve(context),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dietType.name,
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
                  onPressed: () => pushPage(
                    context,
                    DietDetailPage(code: dietType.code, title: dietType.name),
                  ),
                  icon: Icon(
                    LucideIcons.chevronRight,
                    size: 24,
                    color: AppThemeColors.mutedBackground.resolve(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            BadgeWidget(
              label: dietType.kind.label,
              badgeColor: dietType.kind.badgeColor.resolve(context),
              labelColor: dietType.kind.color.resolve(context),
            ),
            const SizedBox(height: 12),
            Text(
              dietType.summary,
              style: TextStyle(
                color: AppThemeColors.mutedText.resolve(context),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
