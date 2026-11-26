import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/utils/app_colors.dart';
import '../../core/widgets/async_section.dart';
import '../../core/widgets/badge_widget.dart';
import '../../core/widgets/buttons/primary_button.dart';
import '../../core/widgets/widgets_common.dart';
import '../auth/session_service.dart';
import '../recipe/recipe.dart';
import '../recipe/recipe_detail_page.dart';
import 'diet.dart';
import 'diet_service.dart';
import 'diet_view_model.dart';

const _disclaimer =
    'Thông tin dinh dưỡng tham khảo chung, không thay thế chỉ định của bác sĩ. Người có bệnh lý nên hỏi ý kiến bác sĩ / chuyên gia dinh dưỡng.';

Color _verdictColor(DietVerdict v) => switch (v) {
  DietVerdict.ok => AppColor.success,
  DietVerdict.limit => AppColor.warning,
  DietVerdict.avoid => AppColor.danger,
};

/// Thực đơn đặc biệt: chế độ ăn hỗ trợ, chế độ ăn của gia đình và món ăn phù hợp.
class DietPage extends StatelessWidget {
  const DietPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => DietViewModel(c.read<DietService>(), hasGroup: c.read<SessionService>().hasGroup)..load(),
    child: const _DietView(),
  );
}

class _DietView extends StatelessWidget {
  const _DietView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DietViewModel>();
    final myId = context.read<SessionService>().user?.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thực đơn đặc biệt'),
        actions: [
          TextButton.icon(
            icon: const Icon(LucideIcons.userRound, size: 18),
            label: const Text('Của tôi'),
            onPressed: () async {
              final saved = await pushPage<bool>(context, const MyDietPage());
              if (saved == true) vm.reloadFamily();
            },
          ),
        ],
      ),
      body: AsyncSection(
        loading: vm.loading,
        error: vm.loadError,
        isEmpty: vm.profiles.isEmpty,
        onRetry: vm.load,
        child: RefreshIndicator(
          onRefresh: vm.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _InfoBox(text: _disclaimer),
              const _SectionTitle('Các chế độ ăn hỗ trợ'),
              ...vm.profiles.map((p) => _ProfileCard(profile: p)),
              if (!vm.hasGroup)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text('Tham gia hoặc tạo nhóm gia đình để xem chế độ ăn của cả nhà và món phù hợp.', style: TextStyle(color: AppColor.muted)),
                )
              else ...[
                const _SectionTitle('Chế độ ăn trong gia đình'),
                Card(
                  child: Column(
                    children: [
                      for (final m in vm.family?.members ?? const <FamilyDietMember>[])
                        ListTile(
                          leading: const Icon(LucideIcons.userRound),
                          title: Text(m.userId == myId ? '${m.name} (bạn)' : m.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              m.profiles.isEmpty
                                  ? const Text('Ăn bình thường', style: TextStyle(color: AppColor.muted))
                                  : Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: m.profiles.map((p) => BadgeWidget(label: p.name, badgeColor: AppColor.sky100, labelColor: AppColor.sky700)).toList(),
                                    ),
                              if (m.note != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Ghi chú: ${m.note}')),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const _SectionTitle('Món ăn theo chế độ ăn'),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: vm.profiles
                      .map((p) => FilterChip(
                            label: Text(p.name),
                            selected: vm.selected.contains(p.code),
                            onSelected: (_) => vm.toggleProfile(p.code),
                          ))
                      .toList(),
                ),
                if (vm.selected.length > 1)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('Nấu chung cho nhiều chế độ ăn: món được đánh giá theo luật chặt nhất.', style: TextStyle(color: AppColor.muted, fontSize: 13)),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ẩn món không phù hợp'),
                  value: vm.hideIncompatible,
                  onChanged: (_) => vm.toggleHide(),
                ),
                _RecipeResults(vm: vm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeResults extends StatelessWidget {
  const _RecipeResults({required this.vm});
  final DietViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.selected.isEmpty) {
      return const Text('Chọn ít nhất một chế độ ăn để xem món phù hợp.', style: TextStyle(color: AppColor.muted));
    }
    return AsyncSection(
      loading: vm.evaluating,
      error: vm.evaluateError,
      isEmpty: vm.recipes.isEmpty,
      onRetry: vm.retryEvaluate,
      emptyText: 'Chưa có công thức nào. Hãy thêm công thức hoặc nhờ trợ lý AI gợi ý.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...vm.recipes.map((r) => _RecipeCard(r: r, nameOf: vm.nameOf)),
          if (vm.evaluation != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(vm.evaluation!.note, style: const TextStyle(color: AppColor.muted, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.r, required this.nameOf});
  final DietRecipeEvaluation r;
  final String Function(String) nameOf;

  @override
  Widget build(BuildContext context) {
    final problems = r.byProfile.where((p) => p.verdict != DietVerdict.ok).toList();
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => pushPage(
          context,
          RecipeDetailPage(
            recipe: Recipe(id: r.recipeId, name: r.recipeName, description: r.recipeDescription, createdById: 0, createdByName: '', ingredients: const [], steps: const []),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(r.recipeName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                  BadgeWidget(label: r.verdict.label, badgeColor: _verdictColor(r.verdict), labelColor: AppColor.white),
                ],
              ),
              for (final p in problems)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: '${nameOf(p.code)}: ', style: TextStyle(fontWeight: FontWeight.bold, color: _verdictColor(p.verdict))),
                    TextSpan(text: p.issues.map((i) => i.text).join('; ')),
                  ])),
                ),
              if (r.prefers.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(LucideIcons.thumbsUp, size: 16, color: AppColor.success),
                      const SizedBox(width: 6),
                      Expanded(child: Text(r.prefers.join(', '), style: const TextStyle(color: AppColor.success))),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(LucideIcons.refrigerator, size: 16, color: AppColor.muted),
                    const SizedBox(width: 6),
                    Text('Có ${r.available}/${r.total} nguyên liệu${r.canCook ? ' · nấu được ngay' : ''}', style: const TextStyle(color: AppColor.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile});
  final DietProfile profile;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(profile.isMedical ? LucideIcons.heartPulse : LucideIcons.leaf, color: profile.isMedical ? AppColor.info : AppColor.success),
      title: Text(profile.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(profile.summary),
      trailing: const Icon(LucideIcons.chevronRight),
      onTap: () => pushPage(context, DietGuidePage(code: profile.code, title: profile.name)),
    ),
  );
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
        appBar: AppBar(title: Text(title)),
        body: AsyncSection(
          loading: vm.loading,
          error: vm.loadError,
          isEmpty: vm.profile == null,
          onRetry: vm.load,
          child: vm.profile == null
              ? const SizedBox()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    const _SectionTitle('Chỉ số tham khảo'),
                    Card(
                      child: Column(
                        children: [
                          for (final i in vm.profile!.indicators)
                            ListTile(
                              title: Text(i.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(i.target, style: const TextStyle(color: AppColor.gray800)),
                                  if (i.note != null) Text(i.note!),
                                  Text('Nguồn: ${i.source}', style: const TextStyle(fontSize: 11, color: AppColor.muted)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._markdown(vm.profile!.guideline),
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
    if (line.startsWith('# ')) continue; // tiêu đề đã ở AppBar
    if (line.startsWith('## ')) {
      out.add(_SectionTitle(line.substring(3)));
    } else if (line.startsWith('> ')) {
      out.add(_InfoBox(text: line.substring(2)));
    } else if (RegExp(r'^\s*[-*] ').hasMatch(line)) {
      out.add(Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('•  '),
            Expanded(child: Text.rich(TextSpan(children: inline(line.replaceFirst(RegExp(r'^\s*[-*] '), ''))))),
          ],
        ),
      ));
    } else {
      out.add(Padding(padding: const EdgeInsets.only(bottom: 4), child: Text.rich(TextSpan(children: inline(line)))));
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
    spans.add(TextSpan(text: m.group(1), style: const TextStyle(fontWeight: FontWeight.bold)));
    last = m.end;
  }
  if (last < s.length) spans.add(TextSpan(text: s.substring(last)));
  return spans;
}

/// Khai báo chế độ ăn của bản thân (dữ liệu sức khỏe: chỉ người dùng tự khai báo, AI không ghi được).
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
  final _note = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MyDietViewModel>();
    if (!vm.loading && !_filled && vm.profiles.isNotEmpty) {
      _note.text = vm.note;
      _filled = true;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Chế độ ăn của tôi')),
      body: AsyncSection(
        loading: vm.loading,
        error: vm.loadError,
        isEmpty: vm.profiles.isEmpty,
        onRetry: vm.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const Text('Thành viên trong nhóm và trợ lý AI sẽ dùng thông tin này để gợi ý món phù hợp với bạn.', style: TextStyle(color: AppColor.muted)),
            const SizedBox(height: 8),
            ...vm.profiles.map((p) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: vm.selected.contains(p.code),
                  onChanged: (_) => vm.toggle(p.code),
                  title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(p.summary),
                )),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Ghi chú thêm (dị ứng, món không ăn được...)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              saving: vm.saving,
              onPressed: () async {
                final ok = await runAction(context, () => vm.save(_note.text), success: 'Đã lưu chế độ ăn');
                if (ok != null && context.mounted) Navigator.pop(context, true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColor.gray800)),
  );
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 6),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColor.amber50, border: Border.all(color: AppColor.amber200), borderRadius: BorderRadius.circular(12)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(LucideIcons.stethoscope, size: 18, color: AppColor.amber700),
        const SizedBox(width: 8),
        Expanded(child: Text.rich(TextSpan(children: _splitBold(text)), style: const TextStyle(color: AppColor.amber800))),
      ],
    ),
  );
}
