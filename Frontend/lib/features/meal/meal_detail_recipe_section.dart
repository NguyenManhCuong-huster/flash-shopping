// import 'package:flutter/material.dart';
// import './meal_service.dart';
// import './meal_recipe.dart';
// import '../../core/utils/app_colors.dart';
// import '../../core/utils/format.dart';
// import '../../core/widgets/widgets_common.dart';

// /// Section nội dung tab "Công thức" của MealDetailPage.
// /// Tách từ RecipeDetailPage (loại bỏ Scaffold/AppBar).
// class RecipeSection extends StatelessWidget {
//   const RecipeSection({
//     super.key,
//     required this.recipe,
//     required this.loading,
//     required this.loadError,
//     required this.onRetry,
//   });

//   final Recipe? recipe;
//   final bool loading;
//   final String? loadError;
//   final VoidCallback onRetry;

//   @override
//   Widget build(BuildContext context) {
//     if (loading && recipe == null) {
//       return const Center(child: CircularProgressIndicator());
//     }
//     if (recipe == null) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.error_outline, size: 48, color: AppColor.danger),
//             const SizedBox(height: 12),
//             Text(
//               loadError ?? 'Không tìm thấy công thức',
//               style: const TextStyle(color: AppColor.danger, fontSize: 16),
//             ),
//             const SizedBox(height: 12),
//             FilledButton(onPressed: onRetry, child: const Text('Thử lại')),
//           ],
//         ),
//       );
//     }

//     final r = recipe!;
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(r.description, style: const TextStyle(fontSize: 15)),
//           if (r.createdByName != null) ...[
//             const SizedBox(height: 8),
//             Padding(
//               padding: const EdgeInsets.only(top: 4),
//               child: Text(
//                 'Người tạo: ${r.createdByName}',
//                 style: const TextStyle(color: AppColor.muted, fontSize: 14),
//               ),
//             ),
//           ],
//           const SizedBox(height: 20),
//           const SectionTitle('Nguyên liệu'),
//           const SizedBox(height: 8),
//           ListTile(
//             dense: true,
//             leading: const Icon(Icons.star, color: AppColor.warning),
//             title: Text('${r.food.name} (nguyên liệu chính)'),
//           ),
//           for (final i in r.ingredients)
//             ListTile(
//               dense: true,
//               leading: const Icon(Icons.circle, size: 8),
//               title: Text(i.food.name),
//               trailing: i.quantity == null
//                   ? null
//                   : NumText(
//                       FormatUtils.formatQuantityUnit(
//                         i.quantity!,
//                         i.food.unit,
//                       ),
//                     ),
//             ),
//           const SizedBox(height: 20),
//           const SectionTitle('Cách làm'),
//           const SizedBox(height: 8),
//           Text(
//             MealService.htmlToText(r.htmlContent),
//             style: const TextStyle(height: 1.5),
//           ),
//           const SizedBox(height: 24),
//         ],
//       ),
//     );
//   }
// }