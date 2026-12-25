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

/// Hướng dẫn chi tiết: chỉ số tham khảo + nên ăn / hạn chế / tránh + thực đơn mẫu.
class DietDetailPage extends StatelessWidget {
  const DietDetailPage({super.key, required this.code, required this.title});
  final String code;
  final String title;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => DietDetailViewModel(c.read<DietService>(), code)..load(),
    child: const _DietDetailView(),
  );
}

class _DietDetailView extends StatefulWidget {
  const _DietDetailView();

  @override
  State<_DietDetailView> createState() => _DietDetailViewState();
}

class _DietDetailViewState extends State<_DietDetailView> {
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DietDetailViewModel>();
    final dietType = vm.dietType;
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
              _buildHeader(dietType),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      AsyncSection(
                        loading: vm.loading,
                        error: vm.loadError,
                        isEmpty: vm.dietType == null,
                        onRetry: vm.load,
                        child: vm.dietType == null
                            ? const SizedBox()
                            : Column(
                                children: [
                                  _buildIndicatorsSection(vm),
                                  const SizedBox(height: 16),
                                  _buildGuidelineSection(vm),
                                  const SizedBox(height: 16),
                                ],
                              ),
                      ),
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

  Widget _buildHeader(DietType? dietType) {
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
            dietType?.name ?? 'Chi tiết chế độ ăn',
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

  Widget _buildIndicatorsSection(DietDetailViewModel vm) {
    final indicators = vm.dietType!.indicators;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Chỉ số tham khảo',
            subtitle: '${indicators.length} chỉ số',
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppThemeColors.surface.resolve(context),
              border: Border.all(
                color: AppThemeColors.slateBorder.resolve(context),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < indicators.length; i++) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        indicators[i].label,
                        style: TextStyle(
                          color: AppThemeColors.secondary.resolve(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        indicators[i].target,
                        style: TextStyle(
                          color: AppThemeColors.text.resolve(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (indicators[i].note != null)
                        Text(
                          indicators[i].note!,
                          style: TextStyle(
                            color: AppThemeColors.text.resolve(context),
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      Text(
                        'Nguồn: ${indicators[i].source}',
                        style: TextStyle(
                          color: AppThemeColors.mutedText.resolve(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  if (i < indicators.length - 1)
                    Divider(
                      height: 17,
                      color: AppThemeColors.divider.resolve(context),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidelineSection(DietDetailViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Hướng dẫn chế độ ăn'),
          const SizedBox(height: 8),
          ..._markdown(vm.dietType!.guideline),
        ],
      ),
    );
  }

  /// Markdown đơn giản của skill (tiêu đề, trích dẫn, gạch đầu dòng, **đậm**) -> widget.
  List<Widget> _markdown(String text) {
    final inline = _splitBold;
    final out = <Widget>[];
    String? sectionTitle;
    final sectionContent = <Widget>[];

    void addBlock(Widget block) {
      if (out.isNotEmpty) out.add(const SizedBox(height: 16));
      out.add(block);
    }

    void flushSection() {
      if (sectionTitle == null) return;
      addBlock(
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppThemeColors.surface.resolve(context),
            border: Border.all(
              color: AppThemeColors.slateBorder.resolve(context),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sectionTitle,
                style: TextStyle(
                  color: AppThemeColors.secondary.resolve(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (sectionContent.isNotEmpty) ...[
                Divider(
                  height: 17,
                  color: AppThemeColors.divider.resolve(context),
                ),
                ...sectionContent,
              ],
            ],
          ),
        ),
      );
      sectionContent.clear();
    }

    void addContent(Widget widget) {
      if (sectionTitle == null) {
        addBlock(widget);
      } else {
        sectionContent.add(widget);
      }
    }

    for (final raw in text.split('\n')) {
      final line = raw.trimRight();
      if (line.trim().isEmpty) continue;
      if (line.startsWith('# ')) continue;
      if (line.startsWith('## ')) {
        flushSection();
        sectionTitle = line.substring(3);
      } else if (line.startsWith('> ')) {
        addContent(InfoBox(text: line.substring(2)));
      } else if (RegExp(r'^\s*[-*] ').hasMatch(line)) {
        addContent(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('•'),
              const SizedBox(width: 8),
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
        );
      } else {
        addContent(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text.rich(TextSpan(children: inline(line))),
          ),
        );
      }
    }
    flushSection();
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
}
