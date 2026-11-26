// import 'package:flutter/material.dart';
// import 'package:lucide_flutter/lucide_flutter.dart';
// import 'package:provider/provider.dart';
// import './meal_recipe.dart';
// import './ingredients/ingredient_view_model.dart';
// import '../auth/session_service.dart';
// import '../food/food_service.dart';
// import '../../core/utils/app_colors.dart';
// import '../../core/utils/format.dart';
// import '../../core/widgets/widgets_common.dart';
// import '../../core/widgets/async_section.dart';
// import '../../core/widgets/buttons/icon_button_widget.dart';
// import '../../core/widgets/buttons/primary_button.dart';
// import '../shopping/shopping_session_detail_page.dart';

// class IngredientSection extends StatelessWidget {
//   const IngredientSection({super.key, required this.vm});

//   final IngredientsViewModel vm;

//   @override
//   Widget build(BuildContext context) {
//     final isLeader = context.watch<SessionService>().isLeader;
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const SizedBox(height: 16),
//           _buildHeader(context),
//           const SizedBox(height: 20),
//           _buildIngredientsSection(vm),
//           if (vm.missing.isNotEmpty && isLeader) ...[
//             const SizedBox(height: 24),
//             _buildAddMissingBar(context, vm),
//           ],
//           const SizedBox(height: 24),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           IconButtonWidget(
//             icon: LucideIcons.arrowLeft,
//             onTap: () => Navigator.pop(context),
//           ),
//           const Text(
//             'Kiểm tra nguyên liệu',
//             style: TextStyle(
//               color: AppColor.gray800,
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

//   Widget _buildIngredientsSection(IngredientsViewModel vm) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SectionTitle('Nguyên liệu (${vm.items.length})'),
//           const SizedBox(height: 8),
//           AsyncSection(
//             loading: vm.loading,
//             error: vm.loadError,
//             isEmpty: vm.items.isEmpty,
//             onRetry: vm.load,
//             emptyText: 'Không có nguyên liệu nào cần kiểm tra.',
//             child: ListView.separated(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               padding: EdgeInsets.zero,
//               separatorBuilder: (context, index) => const SizedBox(height: 16),
//               itemCount: vm.items.length,
//               itemBuilder: (context, index) {
//                 final ingredient = vm.items[index];
//                 return _buildIngredientCard(ingredient);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildIngredientCard(RecipeIngredientStatus ingredient) {
//     final food = FoodService.getFood(ingredient.foodId);
//     return Container(
//       padding: const EdgeInsets.all(8),
//       decoration: BoxDecoration(
//         color: AppColor.white,
//         border: Border.all(color: AppColor.gray200),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColor.gray400.withValues(alpha: 0.2),
//             blurRadius: 4,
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
//             color: ingredient.enough ? AppColor.primary : AppColor.gray400,
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   ingredient.food.name,
//                   style: const TextStyle(
//                     color: AppColor.gray800,
//                     fontSize: 24,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   'Cần: ${ingredient.requiredQuantity == null ? 'có trong tủ' : FormatUtils.formatQuantityUnit(ingredient.requiredQuantity!, ingredient.food.unit)} · Đang có: ${FormatUtils.formatQuantityUnit(ingredient.available, ingredient.food.unit)}'
//                   '${ingredient.expiringSoon ? ' · sắp hết hạn' : ''}',
//                   style: const TextStyle(
//                     color: AppColor.gray600,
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
//   }

//   Widget _buildAddMissingBar(
//     BuildContext context,
//     IngredientsViewModel vm,
//   ) {
//     return SizedBox(
//       width: double.infinity,
//       child: PrimaryButton(
//         saving: vm.saving,
//         onPressed: () => _addMissing(context, vm),
//         label:
//             'Thêm ${vm.missing.length} nguyên liệu thiếu vào danh sách mua',
//         icon: Icons.add_shopping_cart,
//       ),
//     );
//   }

//   Future<void> _addMissing(
//     BuildContext context,
//     IngredientsViewModel vm,
//   ) async {
//     final lists = await vm.openLists();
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
//     if (session != null && context.mounted) {
//       await pushPage(
//         context,
//         ShoppingSessionDetailPage(sessionId: session.id),
//       );
//     }
//   }
// }