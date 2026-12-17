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
import 'diet_view_model.dart';

const _disclaimer =
    'Thông tin dinh dưỡng tham khảo chung, không thay thế chỉ định của bác sĩ. Người có bệnh lý nên hỏi ý kiến bác sĩ/chuyên gia dinh dưỡng.';

/// Trang chế độ ăn cá nhân: tick chọn chế độ ăn, xem hướng dẫn chi tiết và lưu ghi chú riêng.
class DietsPage extends StatelessWidget {
  const DietsPage({super.key});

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

    return Scaffold(
      backgroundColor: AppThemeColors.background.resolve(context),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            _buildHeader(context),
            const SizedBox(height: 16),
            const InfoBox(text: _disclaimer),
            const SizedBox(height: 16),
            
            Expanded(
              child: AsyncSection(
                loading: vm.loading,
                error: vm.loadError,
                isEmpty: vm.dietTypes.isEmpty,
                onRetry: vm.load,
                emptyText: 'Chưa có danh mục chế độ ăn nào.',
                child: RefreshIndicator(
                  onRefresh: () async {
                    _filled = false;
                    await vm.load();
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Thành viên trong nhóm và trợ lý AI sẽ dùng thông tin này để gợi ý món phù hợp với bạn. Bấm vào từng thẻ để xem hướng dẫn chi tiết.',
                          style: TextStyle(
                            color: AppThemeColors.muted.resolve(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const SectionTitle('Chọn chế độ ăn của bạn'),
                        const SizedBox(height: 8),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: vm.dietTypes.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) =>
                              _buildDietTypeCard(context, vm, vm.dietTypes[i]),
                        ),
                        const SizedBox(height: 16),
                        CustomTextFormField(
                          labelText: 'Ghi chú thêm (tùy chọn)',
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
                  ),
                ),
              ),
            ),
          ],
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
          const SizedBox(width: 36),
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
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppThemeColors.surface.resolve(context),
        border: Border.all(
          color: isSelected
              ? AppColor.primary
              : AppThemeColors.slateBorder.resolve(context),
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: isSelected,
            activeColor: AppColor.primary,
            onChanged: (_) => vm.toggle(dietType.code),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => pushPage(
                context,
                DietGuidePage(code: dietType.code, title: dietType.name),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: dietType.kind.badgeColor.resolve(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            dietType.kind.icon,
                            size: 16,
                            color: dietType.kind.color.resolve(context),
                          ),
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
                          ),
                        ),
                        BadgeWidget(
                          label: dietType.kind.label,
                          badgeColor: dietType.kind.badgeColor.resolve(context),
                          labelColor: dietType.kind.color.resolve(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dietType.summary,
                      style: TextStyle(
                        color: AppThemeColors.muted.resolve(context),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'Xem hướng dẫn chi tiết',
                          style: TextStyle(
                            color: AppThemeColors.primary.resolve(context),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 14,
                          color: AppThemeColors.primary.resolve(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hướng dẫn chi tiết: chỉ số tham khảo + nên ăn / hạn chế / tránh + thực đơn mẫu.
class DietGuidePage extends StatelessWidget {
  const DietGuidePage({super.key, required this.code, required this.title});
  final String code;
  final String title;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => DietGuideViewModel(c.read<DietService>(), code)..load(),
    child: Consumer<DietGuideViewModel>(
      builder: (context, vm, _) => Scaffold(
        backgroundColor: AppThemeColors.background.resolve(context),
        appBar: AppBar(title: Text(title)),
        body: AsyncSection(
          loading: vm.loading,
          error: vm.loadError,
          isEmpty: vm.dietType == null,
          onRetry: vm.load,
          child: vm.dietType == null
              ? const SizedBox()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    const SectionTitle('Chỉ số tham khảo'),
                    Card(
                      child: Column(
                        children: [
                          for (final i in vm.dietType!.indicators)
                            ListTile(
                              title: Text(
                                i.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    i.target,
                                    style: TextStyle(
                                      color: AppThemeColors.text.resolve(
                                        context,
                                      ),
                                    ),
                                  ),
                                  if (i.note != null) Text(i.note!),
                                  Text(
                                    'Nguồn: ${i.source}',
                                    style: TextStyle(
                                      color: AppThemeColors.muted.resolve(
                                        context,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._markdown(vm.dietType!.guideline),
                  ],
                ),
        ),
      ),
    ),
  );
}

/// Markdown đơn giản của skill (tiêu đề, trích dẫn, gạch đầu dòng, **đậm**) -> widget.
List<Widget> _markdown(String text) {
  const inline = _splitBold;
  final out = <Widget>[];
  for (final raw in text.split('\n')) {
    final line = raw.trimRight();
    if (line.trim().isEmpty) continue;
    if (line.startsWith('# ')) continue;
    if (line.startsWith('## ')) {
      out.add(SectionTitle(line.substring(3)));
    } else if (line.startsWith('> ')) {
      out.add(InfoBox(text: line.substring(2)));
    } else if (RegExp(r'^\s*[-*] ').hasMatch(line)) {
      out.add(
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('•  '),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: inline(
                      line.replaceFirst(RegExp(r'^\s*[-*] '), ''),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      out.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text.rich(TextSpan(children: inline(line))),
        ),
      );
    }
  }
  return out;
}

List<InlineSpan> _splitBold(String s) {
  final spans = <InlineSpan>[];
  final re = RegExp(r'\*\*([^*]+)\*\*');
  var last = 0;
  for (final m in re.allMatches(s)) {
    if (m.start > last) spans.add(TextSpan(text: s.substring(last, m.start)));
    spans.add(
      TextSpan(
        text: m.group(1),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
    last = m.end;
  }
  if (last < s.length) spans.add(TextSpan(text: s.substring(last)));
  return spans;
}
