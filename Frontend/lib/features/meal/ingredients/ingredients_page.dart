// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:lucide_flutter/lucide_flutter.dart';
// import '../meal_service.dart';
// import '../../auth/session_service.dart';
// import '../../shopping/shopping_service.dart';
// import '../meal_recipe.dart';
// import '../../../core/utils/app_colors.dart';
// import '../../../core/utils/format.dart';
// import '../../../core/utils/mock_data.dart';
// import '../../../core/widgets/async_section.dart';
// import '../../../core/widgets/widgets_common.dart';
// import '../../../core/widgets/buttons/primary_button.dart';
// import '../../../core/widgets/buttons/icon_button_widget.dart';
// import '../../shopping/shopping_session_detail_page.dart';
// import 'ingredient_view_model.dart';

// class IngredientsPage extends StatelessWidget {
//   const IngredientsPage({super.key, this.mealPlan, this.day});
//   final MealPlan? mealPlan;
//   final DateTime? day;

//   @override
//   Widget build(BuildContext context) => ChangeNotifierProvider(
//     create: (c) => IngredientsViewModel(
//       c.read<MealService>(),
//       c.read<ShoppingService>(),
//       mealPlan: mealPlan,
//       day: day,
//     )..load(),
//     child: _IngredientView(mealPlan: mealPlan),
//   );
// }

// class _IngredientView extends StatefulWidget {
//   const _IngredientView({super.key, this.mealPlan});
//   final MealPlan? mealPlan;
//   @override
//   State<_IngredientView> createState() => _IngredientViewState();
// }

// class _IngredientViewState extends State<_IngredientView> {
//   @override
//   Widget build(BuildContext context) {
//     final vm = context.watch<IngredientsViewModel>();
//     final isLeader = context.watch<SessionService>().isLeader;
//     // final items = vm.items;
//     final mealPlan = widget.mealPlan;
//     final items = MockData.recipeIngredientStatuses
//         .where((s) => mealPlan != null && s.foodId == mealPlan.recipe.food.id)
//         .toList();
//     return Scaffold(
//       backgroundColor: AppThemeColors.background.resolve(context),
//       bottomNavigationBar: vm.missing.isNotEmpty && isLeader
//           ? SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: PrimaryButton(
//                   saving: vm.saving,
//                   onPressed: () => _addMissing(context, vm),
//                   label:
//                       'Thêm ${vm.missing.length} nguyên liệu thiếu vào danh sách mua',
//                   icon: Icons.add_shopping_cart,
//                 ),
//               ),
//             )
//           : null,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               const SizedBox(height: 16),
//               _buildHeader(context, vm),
//               const SizedBox(height: 16),
//               _buildIngredientsSection(items, vm),
//               //   child: ListView(
//               //     children: [
//               //       Padding(
//               //         padding: const EdgeInsets.all(16),
//               //         child: Text(
//               //           vm.missing.isEmpty
//               //               ? 'Tủ lạnh đã đủ nguyên liệu.'
//               //               : 'Còn thiếu ${vm.missing.length}/${vm.items.length} nguyên liệu.',
//               //           style: TextStyle(
//               //             fontWeight: FontWeight.bold,
//               //             color: vm.missing.isEmpty
//               //                 ? AppThemeColors.primary.resolve(context)
//               //                 : AppColor.warning,
//               //           ),
//               //         ),
//               //       ),
//               //       for (final i in vm.items)
//               //         Card(
//               //           child: ListTile(
//               //             leading: Icon(
//               //               i.enough ? Icons.check_circle : Icons.error_outline,
//               //               color: i.enough ? AppThemeColors.primary.resolve(context) : AppColor.warning,
//               //             ),
//               //             title: Text(i.food.name),
//               //             subtitle: Text(
//               //               'Cần: ${i.requiredQuantity == null ? 'có trong tủ' : FormatUtils.formatQuantityUnit(i.requiredQuantity!, i.food.unit)} · Đang có: ${FormatUtils.formatQuantityUnit(i.available, i.food.unit)}'
//               //               '${i.expiringSoon ? ' · sắp hết hạn' : ''}',
//               //             ),
//               //             trailing: i.enough
//               //                 ? null
//               //                 : NumText(
//               //                     'Thiếu ${FormatUtils.formatQuantityUnit(i.missing, i.food.unit)}',
//               //                     style: const TextStyle(
//               //                       color: AppColor.warning,
//               //                       fontWeight: FontWeight.bold,
//               //                     ),
//               //                   ),
//               //           ),
//               //         ),
//               //     ],
//               //   ),
//               // ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(BuildContext context, IngredientsViewModel vm) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           IconButtonWidget(
//             icon: LucideIcons.arrowLeft,
//             onTap: () {
//               Navigator.pop(context);
//             },
//           ),
//           const Text(
//             'Kiểm tra nguyên liệu',
//             style: TextStyle(
//               color: AppThemeColors.text.resolve(context),
//               fontSize: 24,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           IconButtonWidget(
//             icon: LucideIcons.shoppingCartPlus,
//             onTap: () => _addMissing(context, vm),
//           ),
//         ],
//       ),
//     );
//   }


//   Widget _buildIngredientsSection(
//     List<RecipeIngredientStatus> ingredients,
//     IngredientsViewModel vm,
//   ) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SectionTitle('Nguyên liệu (${ingredients.length})'),
//           const SizedBox(height: 8),
//           AsyncSection(
//             loading: vm.loading,
//             error: vm.loadError,
//             isEmpty: ingredients.isEmpty,
//             onRetry: vm.load,
//             emptyText: 'Không có nguyên liệu nào cần kiểm tra.',
//             child: ListView.separated(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               padding: EdgeInsets.zero,
//               separatorBuilder: (context, index) => const SizedBox(height: 16),
//               itemCount: ingredients.length,
//               itemBuilder: (context, index) {
//                 final ingredient = ingredients[index];
//                 return _buildIngredientCard(ingredient);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildIngredientCard(RecipeIngredientStatus ingredient) {
//     return Container(
//       padding: const EdgeInsets.all(6),
//       decoration: BoxDecoration(
//         color: AppThemeColors.surface.resolve(context),
//         border: Border.all(color: AppThemeColors.slateBorder.resolve(context)),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColor.gray500.withValues(alpha: 0.1),
//             blurRadius: 2,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             ingredient.enough
//                 ? LucideIcons.squareCheck
//                 : LucideIcons.square,
//             size: 32,
//             color: ingredient.enough ? AppThemeColors.primary.resolve(context) : AppColor.gray400,
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   ingredient.food.name,
//                   style: const TextStyle(
//                     color: AppThemeColors.text.resolve(context),
//                     fontSize: 24,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   'Cần: ${ingredient.requiredQuantity == null ? 'có trong tủ' : FormatUtils.formatQuantityUnit(ingredient.requiredQuantity!, ingredient.food.unit)} · Đang có: ${FormatUtils.formatQuantityUnit(ingredient.available, ingredient.food.unit)}'
//                   '${ingredient.expiringSoon ? ' · sắp hết hạn' : ''}',
//                   style: const TextStyle(
//                     color: AppThemeColors.muted.resolve(context),
//                     fontSize: 16,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           if (!ingredient.enough)
//             Text(
//               'Thiếu ${FormatUtils.formatQuantityUnit(ingredient.missing, ingredient.food.unit)}',
//               style: const TextStyle(
//                 color: AppColor.warning,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 16,
//               ),
//             ),
//         ],
//       ),
//     );
//     // ListTile(
//     //   leading: Icon(
//     //     ingredient.enough ? Icons.check_circle : Icons.error_outline,
//     //     color: ingredient.enough ? AppThemeColors.primary.resolve(context) : AppColor.warning,
//     //   ),
//     //   title: Text(ingredient.food.name),
//     //   subtitle: Text(
//     //     'Cần: ${ingredient.requiredQuantity == null ? 'có trong tủ' : FormatUtils.formatQuantityUnit(ingredient.requiredQuantity!, ingredient.food.unit)} · Đang có: ${FormatUtils.formatQuantityUnit(ingredient.available, ingredient.food.unit)}'
//     //     '${ingredient.expiringSoon ? ' · sắp hết hạn' : ''}',
//     //   ),
//     //   trailing: ingredient.enough
//     //       ? null
//     //       : NumText(
//     //           'Thiếu ${FormatUtils.formatQuantityUnit(ingredient.missing, ingredient.food.unit)}',
//     //           style: const TextStyle(
//     //             color: AppColor.warning,
//     //             fontWeight: FontWeight.bold,
//     //           ),
//     //         ),
//     // );
//   }

//   Future<void> _addMissing(
//     BuildContext context,
//     IngredientsViewModel vm,
//   ) async {
//     final lists = await runAction(context, vm.openLists) ?? [];
//     if (!context.mounted) return;
//     final choice = await showModalBottomSheet<int>(
//       context: context,
//       builder: (ctx) => SafeArea(
//         child: ListView(
//           shrinkWrap: true,
//           children: [
//             const ListTile(
//               title: Text(
//                 'Thêm vào danh sách nào?',
//                 style: TextStyle(fontWeight: FontWeight.bold),
//               ),
//             ),
//             ListTile(
//               leading: const Icon(Icons.add),
//               title: const Text('Tạo danh sách mới'),
//               onTap: () => Navigator.pop(ctx, 0),
//             ),
//             for (final l in lists)
//               ListTile(
//                 leading: const Icon(Icons.shopping_cart_outlined),
//                 title: Text(l.name),
//                 subtitle: Text(FormatUtils.formatDateTime(l.createdAt)),
//                 onTap: () => Navigator.pop(ctx, l.id),
//               ),
//           ],
//         ),
//       ),
//     );
//     if (choice == null || !context.mounted) return;
//     final session = await runAction(
//       context,
//       () => vm.addMissing(sessionId: choice == 0 ? null : choice),
//       success: 'Đã thêm nguyên liệu còn thiếu vào danh sách mua',
//     );
//     if (session != null && context.mounted)
//       await pushPage(context, ShoppingSessionDetailPage(sessionId: session.id));
//   }
// }
