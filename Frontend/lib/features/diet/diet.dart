import 'package:flutter/material.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import '../../core/utils/app_theme_colors.dart';
import '../../core/model_common.dart';

/// Mức đánh giá món ăn theo chế độ ăn (skill "diet" ở backend).
enum DietVerdict {
  ok('Phù hợp', AppThemeColors.greenBadge, AppThemeColors.greenBadgeLabel),
  limit('Dùng hạn chế', AppThemeColors.amberBadge, AppThemeColors.amberBadgeLabel),
  avoid('Không phù hợp', AppThemeColors.redBadge, AppThemeColors.redBadgeLabel);

  const DietVerdict(this.label, this.badgeColor, this.color);
  final String label;
  final AppThemeColor badgeColor;
  final AppThemeColor color;

  static DietVerdict parse(dynamic v) => switch (v?.toString()) {
    'avoid' => DietVerdict.avoid,
    'limit' => DietVerdict.limit,
    _ => DietVerdict.ok,
  };
}

enum DietKind {
  lifestyle('Lối sống', LucideIcons.houseHeart, AppThemeColors.greenBadge, AppThemeColors.greenBadgeLabel),
  medical('Bệnh lý', LucideIcons.stethoscope, AppThemeColors.redBadge, AppThemeColors.redBadgeLabel),
  other('Khác', LucideIcons.helpCircle, AppThemeColors.slateBadge, AppThemeColors.slateBadge);

  const DietKind(this.label, this.icon, this.badgeColor, this.color);
  final String label;
  final IconData icon;
  final AppThemeColor badgeColor;
  final AppThemeColor color;

  static DietKind parse(dynamic v) => switch (v?.toString()) {
    'lifestyle' => DietKind.lifestyle,
    'medical' => DietKind.medical,
    _ => DietKind.other,
  };
}

class DietType {
  const DietType({
    required this.code,
    required this.name,
    required this.kind,
    required this.summary,
    this.indicators = const [],
    this.guideline = '',
  });

  final String code;
  final String name;
  final DietKind kind;
  final String summary;
  final List<DietIndicator> indicators;

  /// Hướng dẫn chi tiết dạng markdown đơn giản.
  final String guideline;

  factory DietType.fromJson(Json j) => DietType(
    code: j['code']?.toString() ?? '',
    name: j['name']?.toString() ?? '',
    kind: DietKind.parse(j['kind']?.toString() ?? ''),
    summary: j['summary']?.toString() ?? '',
    indicators: asList(j['indicators']).map(DietIndicator.fromJson).toList(),
    guideline: j['guideline']?.toString() ?? '',
  );
}

/// Chỉ số tham khảo kèm nguồn (WHO, ADA, NIH...).
class DietIndicator {
  const DietIndicator({required this.label, required this.target, this.note, required this.source});
  final String label;
  final String target;
  final String? note;
  final String source;

  factory DietIndicator.fromJson(Json j) => DietIndicator(
    label: j['label']?.toString() ?? '',
    target: j['target']?.toString() ?? '',
    note: (j['note']?.toString().isNotEmpty ?? false) ? j['note'].toString() : null,
    source: j['source']?.toString() ?? '',
  );
}

class MyDiet {
  const MyDiet({required this.profiles, this.note});
  final List<String> profiles;
  final String? note;

  factory MyDiet.fromJson(Json j) => MyDiet(
    profiles: ((j['profiles'] as List?) ?? const []).map((e) => e.toString()).toList(),
    note: j['note']?.toString(),
  );
}

class MemberDiet {
  const MemberDiet({required this.userId, required this.name, required this.dietTypes, this.note});
  final int userId;
  final String name;

  /// (mã, tên) chế độ ăn
  final List<({String code, String name})> dietTypes;
  final String? note;

  factory MemberDiet.fromJson(Json j) => MemberDiet(
    userId: toInt(j['userId']),
    name: j['name']?.toString() ?? '',
    dietTypes: asList(j['profiles']).map((p) => (code: p['code']?.toString() ?? '', name: p['name']?.toString() ?? '')).toList(),
    note: j['note']?.toString(),
  );
}

class GroupDiets {
  const GroupDiets({required this.members, required this.profilesInUse});
  final List<MemberDiet> members;
  final List<String> profilesInUse;

  factory GroupDiets.fromJson(Json j) => GroupDiets(
    members: asList(j['members']).map(MemberDiet.fromJson).toList(),
    profilesInUse: ((j['profilesInUse'] as List?) ?? const []).map((e) => e.toString()).toList(),
  );
}

class DietIssue {
  const DietIssue({required this.level, this.food, required this.inSteps, required this.keywords, required this.reason});
  final DietVerdict level;
  final String? food;
  final bool inSteps;
  final List<String> keywords;
  final String reason;

  /// "Thịt bò - ..." hoặc "cách nấu (nước mắm) - ..."
  String get text => '${food ?? 'cách nấu (${keywords.join(', ')})'} - ${reason.isEmpty ? '' : reason[0].toLowerCase() + reason.substring(1)}';

  factory DietIssue.fromJson(Json j) => DietIssue(
    level: DietVerdict.parse(j['level']),
    food: j['food']?.toString(),
    inSteps: j['inSteps'] == true,
    keywords: ((j['keywords'] as List?) ?? const []).map((e) => e.toString()).toList(),
    reason: j['reason']?.toString() ?? '',
  );
}

class DietProfileResult {
  const DietProfileResult({required this.code, required this.name, required this.verdict, required this.issues});
  final String code;
  final String name;
  final DietVerdict verdict;
  final List<DietIssue> issues;

  factory DietProfileResult.fromJson(Json j) => DietProfileResult(
    code: j['code']?.toString() ?? '',
    name: j['name']?.toString() ?? '',
    verdict: DietVerdict.parse(j['verdict']),
    issues: asList(j['issues']).map(DietIssue.fromJson).toList(),
  );
}

/// Kết quả đánh giá một công thức theo các chế độ ăn đã chọn (luật chặt nhất).
class DietRecipeEvaluation {
  const DietRecipeEvaluation({
    required this.recipeId,
    required this.recipeName,
    required this.recipeDescription,
    required this.verdict,
    required this.byProfile,
    required this.prefers,
    required this.available,
    required this.total,
    required this.canCook,
  });

  final int recipeId;
  final String recipeName;
  final String recipeDescription;
  final DietVerdict verdict;
  final List<DietProfileResult> byProfile;
  final List<String> prefers;
  final int available;
  final int total;
  final bool canCook;

  factory DietRecipeEvaluation.fromJson(Json j) {
    final r = asJson(j['recipe']);
    final a = asJson(j['availability']);
    return DietRecipeEvaluation(
      recipeId: toInt(r['id']),
      recipeName: r['name']?.toString() ?? '',
      recipeDescription: r['description']?.toString() ?? '',
      verdict: DietVerdict.parse(j['verdict']),
      byProfile: asList(j['byProfile']).map(DietProfileResult.fromJson).toList(),
      prefers: ((j['prefers'] as List?) ?? const []).map((e) => e.toString()).toList(),
      available: toInt(a['available']),
      total: toInt(a['total']),
      canCook: a['canCook'] == true,
    );
  }
}

class DietEvaluation {
  const DietEvaluation({required this.recipes, required this.note});
  final List<DietRecipeEvaluation> recipes;
  final String note;

  factory DietEvaluation.fromJson(Json j) => DietEvaluation(
    recipes: asList(j['recipes']).map(DietRecipeEvaluation.fromJson).toList(),
    note: j['note']?.toString() ?? '',
  );
}
