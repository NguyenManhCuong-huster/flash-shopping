import '../../core/model_common.dart';

/// Mức đánh giá món ăn theo chế độ ăn (skill "diet" ở backend).
enum DietVerdict {
  ok('Phù hợp'),
  limit('Dùng hạn chế'),
  avoid('Không phù hợp');

  const DietVerdict(this.label);
  final String label;

  static DietVerdict parse(dynamic v) => switch (v?.toString()) {
    'avoid' => DietVerdict.avoid,
    'limit' => DietVerdict.limit,
    _ => DietVerdict.ok,
  };
}

/// Chế độ ăn: ăn chay, thuần chay, tiểu đường, cao huyết áp, gout, mỡ máu cao...
class DietProfile {
  const DietProfile({
    required this.code,
    required this.name,
    required this.kind,
    required this.summary,
    this.indicators = const [],
    this.guideline = '',
  });

  final String code;
  final String name;

  /// lifestyle (lối sống) | medical (bệnh lý)
  final String kind;
  final String summary;
  final List<DietIndicator> indicators;

  /// Hướng dẫn chi tiết dạng markdown đơn giản.
  final String guideline;

  bool get isMedical => kind == 'medical';

  factory DietProfile.fromJson(Json j) => DietProfile(
    code: j['code']?.toString() ?? '',
    name: j['name']?.toString() ?? '',
    kind: j['kind']?.toString() ?? 'lifestyle',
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

class FamilyDietMember {
  const FamilyDietMember({required this.userId, required this.name, required this.profiles, this.note});
  final int userId;
  final String name;

  /// (mã, tên) chế độ ăn
  final List<({String code, String name})> profiles;
  final String? note;

  factory FamilyDietMember.fromJson(Json j) => FamilyDietMember(
    userId: toInt(j['userId']),
    name: j['name']?.toString() ?? '',
    profiles: asList(j['profiles']).map((p) => (code: p['code']?.toString() ?? '', name: p['name']?.toString() ?? '')).toList(),
    note: j['note']?.toString(),
  );
}

class FamilyDiets {
  const FamilyDiets({required this.members, required this.profilesInUse});
  final List<FamilyDietMember> members;
  final List<String> profilesInUse;

  factory FamilyDiets.fromJson(Json j) => FamilyDiets(
    members: asList(j['members']).map(FamilyDietMember.fromJson).toList(),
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
