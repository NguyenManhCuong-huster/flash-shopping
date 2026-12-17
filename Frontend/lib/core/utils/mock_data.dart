// import '../../features/ai/ai.dart';
// import '../../features/food/food.dart';
// import '../../features/meal/meal_plan.dart';
// import '../../features/recipe/recipe.dart';
// import '../../features/notifications/misc.dart';
// import '../../features/shopping/shopping.dart';
// import '../../features/user/user.dart';

// class MockData {
//   static final List<NamedItem> categories = [
//     NamedItem(id: 1, name: 'Rau quả'),
//     NamedItem(id: 2, name: 'Thịt'),
//     NamedItem(id: 3, name: 'Hải sản'),
//     NamedItem(id: 4, name: 'Đồ khô'),
//     NamedItem(id: 5, name: 'Sữa & trứng'),
//     NamedItem(id: 6, name: 'Gia vị'),
//   ];

//   static final List<NamedItem> units = [
//     NamedItem(id: 1, name: 'kg'),
//     NamedItem(id: 2, name: 'quả'),
//     NamedItem(id: 3, name: 'bó'),
//     NamedItem(id: 4, name: 'gói'),
//     NamedItem(id: 5, name: 'chai'),
//     NamedItem(id: 6, name: 'cái'),
//   ];

//   // =========================================================================
//   // FOOD & FOODREF
//   // =========================================================================

//   static final List<Food> foods = [
//     Food(
//       id: 1,
//       name: 'Gà',
//       imageUrl: 'https://example.com/images/ga.jpg',
//       category: categories[1],
//       unit: units[0],
//     ),
//     Food(
//       id: 2,
//       name: 'Thịt bò',
//       imageUrl: 'https://example.com/images/thit-bo.jpg',
//       category: categories[1],
//       unit: units[0],
//     ),
//     Food(
//       id: 3,
//       name: 'Cá hồi',
//       imageUrl: 'https://example.com/images/ca-hoi.jpg',
//       category: categories[2],
//       unit: units[0],
//     ),
//     Food(
//       id: 4,
//       name: 'Tôm',
//       imageUrl: 'https://example.com/images/tom.jpg',
//       category: categories[2],
//       unit: units[0],
//     ),
//     Food(
//       id: 5,
//       name: 'Trứng',
//       imageUrl: 'https://example.com/images/trung.jpg',
//       category: categories[4],
//       unit: units[1],
//     ),
//     Food(
//       id: 6,
//       name: 'Cà rốt',
//       imageUrl: 'https://example.com/images/cau-rot.jpg',
//       category: categories[0],
//       unit: units[0],
//     ),
//     Food(
//       id: 7,
//       name: 'Bông cải xanh',
//       imageUrl: 'https://example.com/images/bong-cai-xanh.jpg',
//       category: categories[0],
//       unit: units[2],
//     ),
//     Food(
//       id: 8,
//       name: 'Cà chua',
//       imageUrl: 'https://example.com/images/ca-chua.jpg',
//       category: categories[0],
//       unit: units[0],
//     ),
//     Food(
//       id: 9,
//       name: 'Hành lá',
//       imageUrl: 'https://example.com/images/hanh-la.jpg',
//       category: categories[0],
//       unit: units[2],
//     ),
//     Food(
//       id: 10,
//       name: 'Gạo',
//       imageUrl: 'https://example.com/images/gao.jpg',
//       category: categories[3],
//       unit: units[0],
//     ),
//     Food(
//       id: 11,
//       name: 'Mì khô',
//       imageUrl: 'https://example.com/images/mi-kho.jpg',
//       category: categories[3],
//       unit: units[3],
//     ),
//     Food(
//       id: 12,
//       name: 'Nấm',
//       imageUrl: 'https://example.com/images/nam.jpg',
//       category: categories[0],
//       unit: units[0],
//     ),
//   ];

//   static final List<FoodRef> foodRefs = foods
//       .map((f) => FoodRef(f.id, f.name, f.unit.name, imageUrl: f.imageUrl))
//       .toList();

//   // =========================================================================
//   // FRIDGE (tủ lạnh)
//   // =========================================================================

//   static final List<FridgeItem> fridgeItems = [
//     FridgeItem(
//       id: 1,
//       food: foods[0],
//       quantity: 0.5,
//       useWithin: DateTime.now().add(const Duration(days: 5)),
//       location: StorageLocation.cool,
//       note: 'Mua hôm qua',
//       version: 1,
//       status: FridgeItemStatus.fresh,
//       daysLeft: 5,
//       purchasedAt: DateTime.now().subtract(const Duration(days: 1)),
//       storedAt: DateTime.now().subtract(const Duration(days: 1)),
//     ),
//     FridgeItem(
//       id: 2,
//       food: foods[2],
//       quantity: 0.3,
//       useWithin: DateTime.now().add(const Duration(days: 1)),
//       location: StorageLocation.freezer,
//       note: '',
//       version: 1,
//       status: FridgeItemStatus.expiring,
//       daysLeft: 1,
//       purchasedAt: DateTime.now().subtract(const Duration(days: 2)),
//       storedAt: DateTime.now().subtract(const Duration(days: 2)),
//     ),
//     FridgeItem(
//       id: 3,
//       food: foods[5],
//       quantity: 0.4,
//       useWithin: DateTime.now().add(const Duration(days: 7)),
//       location: StorageLocation.cool,
//       note: '',
//       version: 1,
//       status: FridgeItemStatus.fresh,
//       daysLeft: 7,
//       purchasedAt: DateTime.now().subtract(const Duration(days: 1)),
//       storedAt: DateTime.now().subtract(const Duration(days: 1)),
//     ),
//     FridgeItem(
//       id: 4,
//       food: foods[6],
//       quantity: 0.2,
//       useWithin: DateTime.now().subtract(const Duration(days: 1)),
//       location: StorageLocation.cool,
//       note: 'Quá hạn',
//       version: 1,
//       status: FridgeItemStatus.expired,
//       daysLeft: -1,
//       purchasedAt: DateTime.now().subtract(const Duration(days: 5)),
//       storedAt: DateTime.now().subtract(const Duration(days: 5)),
//     ),
//     FridgeItem(
//       id: 5,
//       food: foods[4],
//       quantity: 6,
//       useWithin: DateTime.now().add(const Duration(days: 14)),
//       location: StorageLocation.cool,
//       note: 'Hộp trứng',
//       version: 1,
//       status: FridgeItemStatus.fresh,
//       daysLeft: 14,
//       purchasedAt: DateTime.now().subtract(const Duration(days: 1)),
//       storedAt: DateTime.now().subtract(const Duration(days: 1)),
//     ),
//     FridgeItem(
//       id: 6,
//       food: foods[8],
//       quantity: 0.1,
//       useWithin: DateTime.now().add(const Duration(days: 2)),
//       location: StorageLocation.cool,
//       note: '',
//       version: 1,
//       status: FridgeItemStatus.expiring,
//       daysLeft: 2,
//       purchasedAt: DateTime.now().subtract(const Duration(days: 1)),
//       storedAt: DateTime.now().subtract(const Duration(days: 1)),
//     ),
//     FridgeItem(
//       id: 7,
//       food: foods[10],
//       quantity: 3,
//       useWithin: DateTime.now().add(const Duration(days: 60)),
//       location: StorageLocation.other,
//       note: '',
//       version: 1,
//       status: FridgeItemStatus.fresh,
//       daysLeft: 60,
//       purchasedAt: DateTime.now().subtract(const Duration(days: 1)),
//       storedAt: DateTime.now().subtract(const Duration(days: 1)),
//     ),
//   ];

//   static final FridgeSummary fridgeSummary = FridgeSummary(
//     total: fridgeItems.length,
//     expiring: fridgeItems
//         .where((i) => i.status == FridgeItemStatus.expiring)
//         .length,
//     expired: fridgeItems
//         .where((i) => i.status == FridgeItemStatus.expired)
//         .length,
//   );

//   static final FridgeResult fridgeResult = FridgeResult(
//     fridgeItems,
//     fridgeSummary,
//     page: 1,
//     totalPages: 1,
//   );

//   // =========================================================================
//   // MEAL PLAN (kế hoạch bữa ăn)
//   // =========================================================================

//   static final DateTime _planBaseDate = DateTime(
//     DateTime.now().year,
//     DateTime.now().month,
//     DateTime.now().day,
//   );

//   static final List<MealIngredient> mealPlan1Ingredients = [
//     MealIngredient(
//       foodId: 1,
//       requiredQuantity: 0.5,
//       availableQuantity: 0.5,
//       missingQuantity: 0,
//       enough: false,
//     ),
//     MealIngredient(
//       foodId: 6,
//       requiredQuantity: 0.2,
//       availableQuantity: 0.2,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 8,
//       requiredQuantity: 0.05,
//       availableQuantity: 0.05,
//       missingQuantity: 0,
//       enough: true,
//     ),
//   ];

//   static final List<MealIngredient> mealPlan2Ingredients = [
//     MealIngredient(
//       foodId: 2,
//       requiredQuantity: 0.3,
//       availableQuantity: 0.3,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 6,
//       requiredQuantity: 0.2,
//       availableQuantity: 0.2,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 8,
//       requiredQuantity: 0.05,
//       availableQuantity: 0.05,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 7,
//       requiredQuantity: 0.1,
//       availableQuantity: 0.1,
//       missingQuantity: 0,
//       enough: true,
//     ),
//   ];
//   static final List<MealIngredient> mealPlan3Ingredients = [
//     MealIngredient(
//       foodId: 3,
//       requiredQuantity: 0.5,
//       availableQuantity: 0.5,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 8,
//       requiredQuantity: 0.03,
//       availableQuantity: 0.03,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 12,
//       requiredQuantity: 0.2,
//       availableQuantity: 0.2,
//       missingQuantity: 0,
//       enough: true,
//     ),
//   ];
//   static final List<MealIngredient> mealPlan4Ingredients = [
//     MealIngredient(
//       foodId: 1,
//       requiredQuantity: 0.3,
//       availableQuantity: 0.3,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 6,
//       requiredQuantity: 0.2,
//       availableQuantity: 0.2,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 8,
//       requiredQuantity: 0.05,
//       availableQuantity: 0.05,
//       missingQuantity: 0,
//       enough: true,
//     ),
//   ];
//   static final List<MealIngredient> mealPlan5Ingredients = [
//     MealIngredient(
//       foodId: 2,
//       requiredQuantity: 0.3,
//       availableQuantity: 0.3,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 12,
//       requiredQuantity: 0.2,
//       availableQuantity: 0.2,
//       missingQuantity: 0,
//       enough: true,
//     ),
//     MealIngredient(
//       foodId: 8,
//       requiredQuantity: 0.05,
//       availableQuantity: 0.05,
//       missingQuantity: 0,
//       enough: true,
//     ),
//   ];

//   static final List<MealPlan> mealPlans = [
//     MealPlan(
//       id: 1,
//       name: 'Trứng ốp la',
//       plannedAt: _planBaseDate.add(const Duration(hours: 7)),
//       mealPeriod: MealPeriod.breakfast,
//       recipeId: 1,
//       ingredients: mealPlan1Ingredients,
//       cookingTimeMinutes: 10,
//       servings: 1,
//     ),
//     MealPlan(
//       id: 2,
//       plannedAt: _planBaseDate.add(const Duration(hours: 12)),
//       mealPeriod: MealPeriod.lunch,
//       name: 'Gà xào cà rốt',
//       recipeId: 2,
//       ingredients: mealPlan2Ingredients,
//       cookingTimeMinutes: 20,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 3,
//       name: 'Cá hồi nướng sốt chanh',
//       plannedAt: _planBaseDate.add(const Duration(hours: 18)),
//       mealPeriod: MealPeriod.dinner,
//       recipeId: 3,
//       ingredients: mealPlan3Ingredients,
//       cookingTimeMinutes: 30,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 4,
//       name: 'Cháo gà',
//       plannedAt: _planBaseDate.add(const Duration(days: 1, hours: 7)),
//       mealPeriod: MealPeriod.breakfast,
//       recipeId: 4,
//       ingredients: mealPlan4Ingredients,
//       cookingTimeMinutes: 15,
//       servings: 1,
//     ),
//     MealPlan(
//       id: 5,
//       name: 'Thịt bò xào nấm',
//       plannedAt: _planBaseDate.add(const Duration(days: 1, hours: 12)),
//       mealPeriod: MealPeriod.lunch,
//       recipeId: 5,
//       ingredients: mealPlan5Ingredients,
//       cookingTimeMinutes: 25,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 6,
//       name: 'Tôm rang muối ớt',
//       plannedAt: _planBaseDate.add(const Duration(days: 1, hours: 18)),
//       mealPeriod: MealPeriod.dinner,
//       recipeId: 1,
//       ingredients: mealPlan1Ingredients,
//       cookingTimeMinutes: 20,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 7,
//       name: 'Mì tôm xào rau',
//       plannedAt: _planBaseDate.add(const Duration(days: 2, hours: 7)),
//       mealPeriod: MealPeriod.breakfast,
//       recipeId: 2,
//       ingredients: mealPlan2Ingredients,
//       cookingTimeMinutes: 10,
//       servings: 1,
//     ),
//     MealPlan(
//       id: 8,
//       name: 'Gà xào cà rốt',
//       plannedAt: _planBaseDate.add(const Duration(days: 2, hours: 12)),
//       mealPeriod: MealPeriod.lunch,
//       recipeId: 3,
//       ingredients: mealPlan3Ingredients,
//       cookingTimeMinutes: 20,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 9,
//       name: 'Canh cải xanh ninh',
//       plannedAt: _planBaseDate.add(const Duration(days: 2, hours: 18)),
//       mealPeriod: MealPeriod.dinner,
//       recipeId: 4,
//       ingredients: mealPlan4Ingredients,
//       cookingTimeMinutes: 15,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 10,
//       name: 'Trứng ốp la',
//       plannedAt: _planBaseDate.add(const Duration(days: 3, hours: 7)),
//       mealPeriod: MealPeriod.breakfast,
//       recipeId: 5,
//       ingredients: mealPlan5Ingredients,
//       cookingTimeMinutes: 10,
//       servings: 1,
//     ),
//     MealPlan(
//       id: 11,
//       name: 'Cà rốt luộc',
//       plannedAt: _planBaseDate.add(const Duration(days: 3, hours: 12)),
//       mealPeriod: MealPeriod.lunch,
//       recipeId: 1,
//       ingredients: mealPlan1Ingredients,
//       cookingTimeMinutes: 15,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 12,
//       name: 'Cá hồi nướng sốt chanh',
//       plannedAt: _planBaseDate.add(const Duration(days: 3, hours: 18)),
//       mealPeriod: MealPeriod.dinner,
//       recipeId: 2,
//       ingredients: mealPlan2Ingredients,
//       cookingTimeMinutes: 30,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 13,
//       name: 'Xôi gà',
//       plannedAt: _planBaseDate.add(const Duration(days: 4, hours: 7)),
//       mealPeriod: MealPeriod.breakfast,
//       recipeId: 3,
//       ingredients: mealPlan3Ingredients,
//       cookingTimeMinutes: 20,
//       servings: 1,
//     ),
//     MealPlan(
//       id: 14,
//       name: 'Thịt bò xào nấm',      plannedAt: _planBaseDate.add(const Duration(days: 4, hours: 12)),
//       mealPeriod: MealPeriod.lunch,
//       recipeId: 4,
//       ingredients: mealPlan4Ingredients,
//       cookingTimeMinutes: 25,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 15,
//       name: 'Canh cà chua trứng',
//       plannedAt: _planBaseDate.add(const Duration(days: 4, hours: 18)),
//       mealPeriod: MealPeriod.dinner,
//       recipeId: 5,
//       ingredients: mealPlan5Ingredients,
//       cookingTimeMinutes: 15,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 16,
//       name: 'Bánh mì trứng',
//       plannedAt: _planBaseDate.add(const Duration(days: 5, hours: 7)),
//       mealPeriod: MealPeriod.breakfast,
//       recipeId: 1,
//       ingredients: mealPlan1Ingredients,
//       cookingTimeMinutes: 10,
//       servings: 1,
//     ),
//     MealPlan(
//       id: 17,
//       name: 'Tôm hấp',
//       plannedAt: _planBaseDate.add(const Duration(days: 5, hours: 12)),
//       mealPeriod: MealPeriod.lunch,
//       recipeId: 2,
//       ingredients: mealPlan2Ingredients,
//       cookingTimeMinutes: 20,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 18,
//       name: 'Gà xào cà rốt',
//       plannedAt: _planBaseDate.add(const Duration(days: 5, hours: 18)),
//       mealPeriod: MealPeriod.dinner,
//       recipeId: 3,
//       ingredients: mealPlan3Ingredients,
//       cookingTimeMinutes: 20,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 19,
//       name: 'Cháo cá',
//       plannedAt: _planBaseDate.add(const Duration(days: 6, hours: 7)),
//       mealPeriod: MealPeriod.breakfast,
//       recipeId: 4,
//       ingredients: mealPlan4Ingredients,
//       cookingTimeMinutes: 15,
//       servings: 2,
//     ),
//     MealPlan(
//       id: 20,
//       name: 'Cá hồi nướng sốt chanh',
//       plannedAt: _planBaseDate.add(const Duration(days: 6, hours: 12)),
//       mealPeriod: MealPeriod.lunch,
//       recipeId: 5,
//       ingredients: mealPlan5Ingredients,
//       cookingTimeMinutes: 30,
//       servings: 2,
//     ),
//   ];

//   // =========================================================================
//   // RECIPE (công thức)
//   // =========================================================================

//   static final List<RecipeIngredient> recipe1Ingredients = [
//     RecipeIngredient(foodId: 5, quantity: 0.2),
//     RecipeIngredient(foodId: 8, quantity: 0.05),
//     RecipeIngredient(foodId: 9, quantity: 0.02),
//   ];

//   static final List<RecipeIngredient> recipe2Ingredients = [
//     RecipeIngredient(foodId: 0, quantity: 0.3),
//     RecipeIngredient(foodId: 5, quantity: 0.2),
//     RecipeIngredient(foodId: 8, quantity: 0.05),
//     RecipeIngredient(foodId: 6, quantity: 0.1),
//   ];

//   static final List<RecipeIngredient> recipe3Ingredients = [
//     RecipeIngredient(foodId: 2, quantity: 0.5),
//     RecipeIngredient(foodId: 8, quantity: 0.03),
//     RecipeIngredient(foodId: 7, quantity: 0.2),
//   ];

//   static final List<RecipeIngredient> recipe4Ingredients = [
//     RecipeIngredient(foodId: 1, quantity: 0.4),
//     RecipeIngredient(foodId: 11, quantity: 0.2),
//     RecipeIngredient(foodId: 8, quantity: 0.05),
//   ];

//   static final List<RecipeIngredient> recipe5Ingredients = [
//     RecipeIngredient(foodId: 3, quantity: 0.4),
//     RecipeIngredient(foodId: 10, quantity: 1),
//     RecipeIngredient(foodId: 6, quantity: 0.2),
//     RecipeIngredient(foodId: 5, quantity: 0.1),
//   ];

//   static final List<RecipeIngredient> recipe6Ingredients = [
//     RecipeIngredient(foodId: 4, quantity: 2),
//     RecipeIngredient(foodId: 7, quantity: 0.3),
//   ];

//   static final List<RecipeStep> recipe1Steps = [
//     RecipeStep(
//       stepNumber: 1,
//       title: 'Đập trứng ra chảo.',
//       description:
//           'Làm nóng chảo với một ít dầu ăn. Đập trứng vào chảo, giữ lửa vừa để trứng không bị cháy.',
//     ),
//     RecipeStep(
//       stepNumber: 2,
//       title: 'Chiên trứng.',
//       description:
//           'Chiên trứng trong khoảng 2 đến 3 phút cho đến khi lòng trắng chín và lòng đỏ vẫn còn mềm. Nêm một ít muối và tiêu.',
//     ),
//     RecipeStep(
//       stepNumber: 3,
//       title: 'Hoàn thành.',
//       description:
//           'Dùng thìa hoặc xẻng lấy trứng ra đĩa. Có thể trang trí với một ít hành lá cắt nhỏ trước khi thưởng thức.',
//     ),
//   ];

//   static final List<RecipeStep> recipe2Steps = [
//     RecipeStep(
//       stepNumber: 1,
//       title: 'Ướp gà 15 phút.',
//       description:
//           'Rửa sạch thịt gà, thái miếng vừa ăn. Ướp với nước mắm, hạt nêm, tiêu và một ít tỏi băm trong 15 phút để thịt thấm gia vị.',
//     ),
//     RecipeStep(
//       stepNumber: 2,
//       title: 'Xào cà rốt và hành lá.',
//       description:
//           'Gọt vỏ cà rốt, thái sợi hoặc lát mỏng. Phi thơm hành với dầu ăn, cho cà rốt vào xào khoảng 3 phút rồi thêm hành lá.',
//     ),
//     RecipeStep(
//       stepNumber: 3,
//       title: 'Cho gà vào xào chín.',
//       description:
//           'Cho thịt gà đã ướp vào chảo, đảo đều trên lửa vừa. Xào đến khi thịt gà chín hoàn toàn, thấm gia vị và có màu vàng đẹp mắt.',
//     ),
//   ];

//   static final List<RecipeStep> recipe3Steps = [
//     RecipeStep(
//       stepNumber: 1,
//       title: 'Muối cá 10 phút.',
//       description:
//           'Rửa sạch cá, để ráo nước rồi ướp với muối, tiêu và một ít nước mắm. Để khoảng 10 phút cho cá thấm gia vị.',
//     ),
//     RecipeStep(
//       stepNumber: 2,
//       title: 'Pha sốt chanh.',
//       description:
//           'Vắt nước cốt chanh vào bát, thêm một ít đường, muối, tiêu và dầu oliu. Khuấy đều cho hỗn hợp hòa quyện.',
//     ),
//     RecipeStep(
//       stepNumber: 3,
//       title: 'Nướng cá 20 phút.',
//       description:
//           'Làm nóng lò nướng ở 180°C. Phết một lớp sốt chanh lên cá, đặt cá vào khay và nướng khoảng 20 phút đến khi cá chín vàng.',
//     ),
//   ];

//   static final List<RecipeStep> recipe4Steps = [
//     RecipeStep(
//       stepNumber: 1,
//       title: 'Bảo hành thịt bò.',
//       description:
//           'Rửa sạch thịt bò, để ráo rồi thái thành lát mỏng ngang thớ. Ướp thịt với dầu hào, nước tương, tiêu và một ít tỏi băm khoảng 15 phút.',
//     ),
//     RecipeStep(
//       stepNumber: 2,
//       title: 'Xào nấm với dầu oliu.',
//       description:
//           'Rửa sạch nấm, cắt bỏ phần gốc và thái miếng vừa ăn. Làm nóng chảo với dầu oliu, cho nấm vào xào khoảng 3–4 phút.',
//     ),
//     RecipeStep(
//       stepNumber: 3,
//       title: 'Cho thịt vào xào.',
//       description:
//           'Cho thịt bò đã ướp vào chảo nấm, đảo nhanh trên lửa lớn đến khi thịt vừa chín tới. Nêm nếm lại gia vị và tắt bếp.',
//     ),
//   ];

//   static final List<RecipeStep> recipe5Steps = [
//     RecipeStep(
//       stepNumber: 1,
//       title: 'Luộc mì khô.',
//       description:
//           'Đun sôi một nồi nước, cho mì khô vào luộc theo thời gian hướng dẫn trên bao bì. Khi mì mềm, vớt ra để ráo và trộn với một ít dầu ăn.',
//     ),
//     RecipeStep(
//       stepNumber: 2,
//       title: 'Xào tôm và rau.',
//       description:
//           'Rửa sạch tôm, bóc vỏ và bỏ chỉ lưng. Rau củ rửa sạch, cắt nhỏ. Phi thơm tỏi, cho tôm vào xào đến khi chuyển màu rồi thêm rau củ vào đảo đều.',
//     ),
//     RecipeStep(
//       stepNumber: 3,
//       title: 'Trộn mì với tôm.',
//       description:
//           'Cho mì đã luộc vào chảo tôm và rau. Thêm nước tương, dầu hào và một ít tiêu, đảo đều khoảng 2–3 phút để mì thấm gia vị.',
//     ),
//   ];

//   static final List<RecipeStep> recipe6Steps = [
//     RecipeStep(
//       stepNumber: 1,
//       title: 'Trứng đánh chung.',
//       description:
//           'Đập trứng vào bát, thêm một ít muối, tiêu và nước mắm. Dùng đũa hoặc phới đánh đều cho lòng trắng và lòng đỏ hòa quyện.',
//     ),
//     RecipeStep(
//       stepNumber: 2,
//       title: 'Xào cà chua.',
//       description:
//           'Rửa sạch cà chua, bỏ cuống và thái múi cau. Phi thơm hành với dầu ăn, cho cà chua vào xào đến khi mềm và tiết ra nước sốt.',
//     ),
//     RecipeStep(
//       stepNumber: 3,
//       title: 'Cho trứng vào xào chín.',
//       description:
//           'Đổ trứng đã đánh vào chảo cà chua, đảo nhẹ tay để trứng kết hợp với cà chua. Xào đến khi trứng chín hoàn toàn, nêm nếm lại và thêm hành lá.',
//     ),
//   ];

//   static final List<Recipe> recipes = [
//     Recipe(
//       id: 1,
//       name: 'Trứng ốp la',
//       description: 'Món trứng ốp la đơn giản và nhanh chóng.',
//       createdById: 1,
//       createdByName: 'Người dùng',
//       cookingTimeMinutes: 10,
//       servings: 1,
//       ingredients: recipe1Ingredients,
//       steps: recipe1Steps,
//     ),
//     Recipe(
//       id: 2,
//       name: 'Gà xào cà rốt',
//       description: 'Món gà xào với cà rốt và rau củ.',
//       createdById: 1,
//       createdByName: 'Người dùng',
//       cookingTimeMinutes: 20,
//       servings: 2,
//       ingredients: recipe2Ingredients,
//       steps: recipe2Steps,
//     ),
//     Recipe(
//       id: 3,
//       name: 'Cá hồi nướng sốt chanh',
//       description: 'Cá hồi nướng với sốt chanh.',
//       createdById: 1,
//       createdByName: 'Người dùng',
//       cookingTimeMinutes: 30,
//       servings: 2,
//       ingredients: recipe2Ingredients,
//       steps: recipe2Steps,
//     ),
//     Recipe(
//       id: 4,
//       name: 'Thịt bò xào nấm',
//       description: 'Thịt bò xào nấm shiitake.',
//       createdById: 1,
//       createdByName: 'Người dùng',
//       cookingTimeMinutes: 25,
//       servings: 2,
//       ingredients: recipe3Ingredients,
//       steps: recipe3Steps,
//     ),
//     Recipe(
//       id: 5,
//       name: 'Mì tôm xào rau',
//       description: 'Mì khô xào tôm và rau củ.',
//       createdById: 1,
//       createdByName: 'Người dùng',
//       cookingTimeMinutes: 15,
//       servings: 2,
//       ingredients: recipe4Ingredients,
//       steps: recipe4Steps,
//     ),
//     Recipe(
//       id: 6,
//       name: 'Trứng cà chua xào',
//       description: 'Trứng xào cà chua.',
//       createdById: 1,
//       createdByName: 'Người dùng',
//       cookingTimeMinutes: 15,
//       servings: 2,
//       ingredients: recipe5Ingredients,
//       steps: recipe5Steps,
//     ),
//   ];

//   // =========================================================================
//   // INGREDIENT STATUS & RECIPE SUGGESTION
//   // =========================================================================

//   static final List<MealIngredient> mealIngredients = [
//     MealIngredient(
//       foodId: 0,
//       requiredQuantity: 0.3,
//       availableQuantity: 0.5,
//       missingQuantity: 0,
//       enough: true,
//       expiringSoon: false,
//     ),
//     MealIngredient(
//       foodId: 2,
//       requiredQuantity: 0.5,
//       availableQuantity: 0.3,
//       missingQuantity: 0.2,
//       enough: false,
//       expiringSoon: true,
//     ),
//     MealIngredient(
//       foodId: 5,
//       requiredQuantity: 0.2,
//       availableQuantity: 0.4,
//       missingQuantity: 0,
//       enough: true,
//       expiringSoon: false,
//     ),
//     MealIngredient(
//       foodId: 6,
//       requiredQuantity: 0.1,
//       availableQuantity: 0.2,
//       missingQuantity: 0,
//       enough: true,
//       expiringSoon: false,
//     ),
//     MealIngredient(
//       foodId: 8,
//       requiredQuantity: 0.05,
//       availableQuantity: 0.1,
//       missingQuantity: 0,
//       enough: true,
//       expiringSoon: true,
//     ),
//     MealIngredient(
//       foodId: 10,
//       requiredQuantity: 1,
//       availableQuantity: 3,
//       missingQuantity: 0,
//       enough: true,
//       expiringSoon: false,
//     ),
//     MealIngredient(
//       foodId: 3,
//       requiredQuantity: 0.4,
//       availableQuantity: 0.2,
//       missingQuantity: 0.2,
//       enough: false,
//       expiringSoon: false,
//     ),
//     MealIngredient(
//       foodId: 4,
//       requiredQuantity: 6,
//       availableQuantity: 6,
//       missingQuantity: 0,
//       enough: true,
//       expiringSoon: false,
//     ),
//   ];

//   static final List<RecipeSuggestion> recipeSuggestions = [
//     RecipeSuggestion(
//       recipe: recipes[0],
//       total: recipe1Ingredients.length,
//       available: 4,
//       canCook: true,
//       expiring: [],
//       ingredients: mealIngredients
//           .where(
//             (e) => [
//               foodRefs[0],
//               foodRefs[5],
//               foodRefs[6],
//               foodRefs[8],
//             ].contains(e.foodId),
//           )
//           .toList(),
//     ),
//     RecipeSuggestion(
//       recipe: recipes[1],
//       total: recipe2Ingredients.length,
//       available: 2,
//       canCook: false,
//       expiring: ['Cá hồi', 'Hành lá'],
//       ingredients: mealIngredients
//           .where(
//             (e) => [foodRefs[2], foodRefs[8], foodRefs[7]].contains(e.foodId),
//           )
//           .toList(),
//     ),
//     RecipeSuggestion(
//       recipe: recipes[4],
//       total: recipe5Ingredients.length,
//       available: 2,
//       canCook: true,
//       expiring: [],
//       ingredients: mealIngredients
//           .where((e) => [foodRefs[4], foodRefs[7]].contains(e.foodId))
//           .toList(),
//     ),
//   ];

//   // =========================================================================
//   // SHOPPING (danh sách mua sắm)
//   // =========================================================================

//   static final List<ShoppingItem> shoppingItems = [
//     ShoppingItem(
//       id: 1,
//       food: foods[2],
//       quantity: 0.5,
//       status: ShoppingStatus.pending,
//     ),
//     ShoppingItem(
//       id: 2,
//       food: foods[3],
//       quantity: 0.4,
//       status: ShoppingStatus.pending,
//     ),
//     ShoppingItem(
//       id: 3,
//       food: foods[0],
//       quantity: 0.3,
//       status: ShoppingStatus.bought,
//       purchasedQuantity: 0.3,
//       purchasedByName: 'Người dùng',
//       purchasedAt: DateTime.now().subtract(const Duration(hours: 2)),
//     ),
//     ShoppingItem(
//       id: 4,
//       food: foods[6],
//       quantity: 0.2,
//       status: ShoppingStatus.bought,
//       purchasedQuantity: 0.2,
//       purchasedByName: 'Người dùng',
//       purchasedAt: DateTime.now().subtract(const Duration(hours: 5)),
//     ),
//     ShoppingItem(
//       id: 5,
//       food: foods[1],
//       quantity: 0.4,
//       status: ShoppingStatus.pending,
//     ),
//   ];

//   static final List<ShoppingSession> shoppingSessions = [
//     ShoppingSession(
//       id: 1,
//       name: 'Danh sách chợ tuần này',
//       note: 'Mua đầy đủ cho bữa ăn tuần',
//       createdAt: DateTime.now(),
//       assignedTo: members[0],
//       shoppingItems: shoppingItems.take(3).toList(),
//       totalItems: 3,
//       completedAt: null,
//       purchasedItemsCount: 1,
//       done: false,
//     ),
//     ShoppingSession(
//       id: 2,
//       name: 'Danh sách chợ tuần trước',
//       note: 'Đã mua xong',
//       createdAt: DateTime.now().subtract(const Duration(days: 7)),
//       assignedTo: members[1],
//       shoppingItems: shoppingItems.skip(3).take(2).toList(),
//       totalItems: 2,
//       completedAt: DateTime.now().subtract(const Duration(days: 6)),
//       purchasedItemsCount: 2,
//       done: true,
//     ),
//   ];

//   static final ItemBatchResult itemBatchResultSuccess = ItemBatchResult(
//     3,
//     [],
//     shoppingSessions[0],
//   );

//   static final ItemBatchResult itemBatchResultFailed = ItemBatchResult(1, [
//     (foodName: 'Cá hồi', message: 'Không tìm thấy thực phẩm'),
//     (foodName: 'Tôm', message: 'Số lượng quá lớn'),
//   ], null);

//   static final List<PurchaseItem> purchaseItems = [
//     PurchaseItem(itemId: 1, purchasedQuantity: 0.5),
//     PurchaseItem(itemId: 2, purchasedQuantity: 0.4),
//   ];

//   // =========================================================================
//   // USER & GROUP & AUTH
//   // =========================================================================

//   static final GroupRef userGroupRef = GroupRef(1, 'Gia đình Nguyễn', 'leader');

//   static final User currentUser = User(
//     id: 1,
//     email: 'nguyen.van.a@example.com',
//     name: 'Nguyễn Văn A',
//     username: 'nguyenvana',
//     language: Language.vi,
//     timezone: 'Asia/Ho_Chi_Minh',
//     imageUrl: 'https://example.com/avatars/user1.jpg',
//     systemRole: 'user',
//     isActive: true,
//     group: userGroupRef,
//     groupId: 1,
//     groupRole: 'leader',
//   );

//   static final List<User> users = [
//     currentUser,
//     User(
//       id: 2,
//       email: 'tran.thi.b@example.com',
//       name: 'Trần Thị B',
//       username: 'tranthib',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user2.jpg',
//       systemRole: 'user',
//       isActive: true,
//       group: userGroupRef,
//       groupId: 1,
//       groupRole: 'member',
//     ),
//     User(
//       id: 3,
//       email: 'le.van.c@example.com',
//       name: 'Lê Văn C',
//       username: 'levanc',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user3.jpg',
//       systemRole: 'user',
//       isActive: true,
//       group: userGroupRef,
//       groupId: 1,
//       groupRole: 'member',
//     ),
//     User(
//       id: 4,
//       email: 'pham.thi.d@example.com',
//       name: 'Phạm Thị D',
//       username: 'phamthid',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user4.jpg',
//       systemRole: 'user',
//       isActive: true,
//     ),
//     User(
//       id: 5,
//       email: 'nguyen.thi.e@example.com',
//       name: 'Nguyễn Thị E',
//       username: 'nguyenthi e',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user5.jpg',
//       systemRole: 'user',
//       isActive: true,
//     ),
//     User(
//       id: 6,
//       email: 'tran.van.f@example.com',
//       name: 'Trần Văn F',
//       username: 'tranvanf',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user6.jpg',
//       systemRole: 'user',
//       isActive: true,
//     ),
//     User(
//       id: 7,
//       email: 'le.thi.g@example.com',
//       name: 'Lê Thị G',
//       username: 'lethig',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user7.jpg',
//       systemRole: 'user',
//       isActive: true,
//     ),
//     User(
//       id: 8,
//       email: 'pham.van.h@example.com',
//       name: 'Phạm Văn H',
//       username: 'phamvanh',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user8.jpg',
//       systemRole: 'user',
//       isActive: true,
//     ),
//     User(
//       id: 9,
//       email: 'nguyen.thi.i@example.com',
//       name: 'Nguyễn Thị I',
//       username: 'nguyenthi i',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user9.jpg',
//       systemRole: 'user',
//       isActive: true,
//     ),
//     User(
//       id: 10,
//       email: 'tran.thi.j@example.com',
//       name: 'Trần Thị J',
//       username: 'tranthij',
//       language: Language.vi,
//       timezone: 'Asia/Ho_Chi_Minh',
//       imageUrl: 'https://example.com/avatars/user10.jpg',
//       systemRole: 'user',
//       isActive: true,
//     ),
//   ];

//   static final List<Member> members = [
//     Member(
//       id: 1,
//       name: 'Nguyễn Văn A',
//       username: 'nguyenvana',
//       imageUrl: 'https://example.com/avatars/user1.jpg',
//       role: 'leader',
//     ),
//     Member(
//       id: 2,
//       name: 'Trần Thị B',
//       username: 'tranthib',
//       imageUrl: 'https://example.com/avatars/user2.jpg',
//       role: 'member',
//     ),
//     Member(
//       id: 3,
//       name: 'Lê Văn C',
//       username: 'levanc',
//       imageUrl: 'https://example.com/avatars/user3.jpg',
//       role: 'member',
//     ),
//   ];

//   static final Group group = Group(
//     id: 1,
//     name: 'Nhóm Gia đình ',
//     groupCode: 'ABCD2345',
//     createdAt: DateTime(2026, 1, 1),
//     members: members,
//   );

//   static final AuthTokens authTokens = AuthTokens(
//     'access_token_mock_123456',
//     'refresh_token_mock_789012',
//     currentUser,
//   );

//   // =========================================================================
//   // NOTIFICATION
//   // =========================================================================

//   static final List<AppNotification> notifications = [
//     AppNotification(
//       id: 1,
//       type: NotificationType.fridgeItemExpiring,
//       title: 'Cá hồi sắp hết hạn',
//       body: 'Cá hồi trong tủ lạnh sẽ hết hạn trong 1 ngày. Hãy sử dụng nó sớm.',
//       data: {'fridgeItemId': 2},
//       isRead: false,
//       createdAt: DateTime.now().subtract(const Duration(hours: 3)),
//     ),
//     AppNotification(
//       id: 2,
//       type: NotificationType.fridgeItemExpired,
//       title: 'Bông cải xanh đã hết hạn',
//       body:
//           'Bông cải xanh đã quá hạn 1 ngày. Hãy loại bỏ nó để tránh nguy cơ sức khỏe.',
//       data: {'fridgeItemId': 4},
//       isRead: false,
//       createdAt: DateTime.now().subtract(const Duration(hours: 6)),
//     ),
//     AppNotification(
//       id: 3,
//       type: NotificationType.shoppingSessionReminder,
//       title: 'Nhắc nhở mua sắm',
//       body: 'Đến ngày đi chợ, hãy kiểm tra danh sách mua sắm.',
//       data: {},
//       isRead: true,
//       createdAt: DateTime.now().subtract(const Duration(days: 1)),
//     ),
//     AppNotification(
//       id: 4,
//       type: NotificationType.mealPlan,
//       title: 'Kế hoạch bữa ăn mới',
//       body: 'Bạn có kế hoạch bữa ăn mới cho ngày mai.',
//       data: {},
//       isRead: true,
//       createdAt: DateTime.now().subtract(const Duration(days: 2)),
//     ),
//     AppNotification(
//       id: 5,
//       type: NotificationType.group,
//       title: 'Thành viên mới đã tham gia nhóm',
//       body: 'Lê Văn C đã tham gia nhóm Gia đình Nguyễn.',
//       data: {},
//       isRead: false,
//       createdAt: DateTime.now().subtract(const Duration(hours: 12)),
//     ),
//   ];

//   // =========================================================================
//   // STATS (thống kê)
//   // =========================================================================

//   static final List<FoodStat> foodStats = [
//     FoodStat('Gà', 'kg', 'Thịt', 2.0, 2.0, 1.5, 0.5),
//     FoodStat('Cá hồi', 'kg', 'Hải sản', 1.0, 1.0, 0.7, 0.3),
//     FoodStat('Cà rốt', 'kg', 'Rau quả', 1.0, 1.0, 0.8, 0.2),
//     FoodStat('Trứng', 'quả', 'Sữa & trứng', 12.0, 12.0, 10.0, 2.0),
//   ];

//   static final List<CategoryStat> categoryStats = [
//     CategoryStat('Thịt', 2, 5, 1),
//     CategoryStat('Hải sản', 1, 2, 1),
//     CategoryStat('Rau quả', 3, 8, 2),
//     CategoryStat('Sữa & trứng', 1, 10, 2),
//   ];

//   static final StatsReport statsReport = StatsReport(
//     from: '2026-01-01',
//     to: '2026-01-31',
//     totals: {'purchased': 10, 'consumed': 8, 'discarded': 2},
//     wasteRate: 0.2,
//     lists: 4,
//     items: 12,
//     purchasedItems: 8,
//     byFood: foodStats,
//     byCategory: categoryStats,
//   );

//   // =========================================================================
//   // STOCK EVENT & AUDIT LOG
//   // =========================================================================

//   static final List<StockEvent> stockEvents = [
//     StockEvent(
//       id: 1,
//       type: StockEventType.purchase,
//       foodName: 'Gà',
//       unit: 'kg',
//       quantity: 0.5,
//       actorName: 'Nguyễn Văn A',
//       note: 'Mua từ siêu thị',
//       occurredAt: DateTime.now().subtract(const Duration(days: 1)),
//     ),
//     StockEvent(
//       id: 2,
//       type: StockEventType.consume,
//       foodName: 'Gà',
//       unit: 'kg',
//       quantity: 0.2,
//       actorName: 'Nguyễn Văn A',
//       note: 'Nấu gà xào cà rốt',
//       occurredAt: DateTime.now().subtract(const Duration(hours: 10)),
//     ),
//     StockEvent(
//       id: 3,
//       type: StockEventType.discard,
//       foodName: 'Bông cải xanh',
//       unit: 'bó',
//       quantity: 0.2,
//       actorName: 'Nguyễn Văn A',
//       note: 'Quá hạn',
//       occurredAt: DateTime.now().subtract(const Duration(hours: 20)),
//     ),
//     StockEvent(
//       id: 4,
//       type: StockEventType.add,
//       foodName: 'Trứng',
//       unit: 'quả',
//       quantity: 6,
//       actorName: 'Trần Thị B',
//       note: 'Thêm từ tủ lạnh',
//       occurredAt: DateTime.now().subtract(const Duration(days: 2)),
//     ),
//   ];

//   static final List<AuditLog> auditLogs = [
//     AuditLog(
//       id: 1,
//       action: 'create_meal_plan',
//       entityType: 'MealPlan',
//       entityId: 1,
//       source: 'app',
//       actorName: 'Nguyễn Văn A',
//       actorEmail: 'nguyen.van.a@example.com',
//       occurredAt: DateTime.now().subtract(const Duration(hours: 5)),
//       metadata: {'meal': 'breakfast', 'date': '2026-01-15'},
//     ),
//     AuditLog(
//       id: 2,
//       action: 'update_recipe',
//       entityType: 'Recipe',
//       entityId: 2,
//       source: 'app',
//       actorName: 'Nguyễn Văn A',
//       actorEmail: 'nguyen.van.a@example.com',
//       occurredAt: DateTime.now().subtract(const Duration(days: 1)),
//       metadata: {'field': 'description'},
//     ),
//     AuditLog(
//       id: 3,
//       action: 'delete_shopping_item',
//       entityType: 'ShoppingItem',
//       entityId: 99,
//       source: 'app',
//       actorName: 'Trần Thị B',
//       actorEmail: 'tran.thi.b@example.com',
//       occurredAt: DateTime.now().subtract(const Duration(days: 2)),
//       metadata: {'reason': 'duplicate'},
//     ),
//   ];

//   // =========================================================================
//   // AI
//   // =========================================================================
//   static final List<AiMessage> aiMessages1 = [
//     AiMessage(
//       id: 1,
//       role: 'user',
//       text: 'Tôi có gà và cà rốt, nấu món gì tốt?',
//     ),
//     AiMessage(
//       id: 2,
//       role: 'assistant',
//       text: 'Bạn có thể nấu gà xào cà rốt, món này dễ làm và dinh dưỡng.',
//       toolCalls: const ['suggest_recipe'],
//       attachmentCount: 0,
//     ),
//   ];

//   static final List<AiMessage> aiMessages2 = [
//     AiMessage(id: 3, role: 'user', text: 'Tủ lạnh của tôi có gì sắp hết hạn?'),
//     AiMessage(
//       id: 4,
//       role: 'assistant',
//       text: 'Cá hồi sắp hết hạn trong 1 ngày và hành lá trong 2 ngày.',
//       toolCalls: const ['check_fridge'],
//       attachmentCount: 0,
//     ),
//   ];

//   static final List<AiAction> aiActions1 = [
//     AiAction(
//       id: 1,
//       tool: 'suggest_recipe',
//       riskLevel: 'read',
//       summary: 'Đề xuất công thức nấu ăn từ nguyên liệu có sẵn',
//       status: 'executed',
//       resultCode: 'success',
//       expiresAt: null,
//     ),
//     AiAction(
//       id: 2,
//       tool: 'add_shopping_items',
//       riskLevel: 'write',
//       summary: 'Thêm cá hồi vào danh sách mua sắm',
//       status: 'proposed',
//       dependsOn: 1,
//       expiresAt: DateTime.now().add(const Duration(hours: 24)),
//     ),
//     AiAction(
//       id: 3,
//       tool: 'delete_expired_food',
//       riskLevel: 'destructive',
//       summary: 'Xóa bông cải xanh đã hết hạn khỏi tủ lạnh',
//       status: 'rejected',
//       resultCode: 'user_rejected',
//       expiresAt: null,
//     ),
//   ];
//   static final List<AiConversation> aiConversations = [
//     AiConversation(
//       id: 1,
//       title: 'Cách nấu gà xào cà rốt',
//       updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
//       messages: aiMessages1,
//       actions: aiActions1,
//     ),
//     AiConversation(
//       id: 2,
//       title: 'Thực phẩm sắp hết hạn trong tủ lạnh',
//       updatedAt: DateTime.now().subtract(const Duration(days: 1)),
//       messages: aiMessages2,
//       actions: aiActions1,
//     ),
//     AiConversation(
//       id: 3,
//       title: 'Đề xuất món ăn cho tuần tới',
//       updatedAt: DateTime.now().subtract(const Duration(days: 3)),
//       messages: [],
//       actions: [],
//     ),
//   ];

//   static final AiChatResult aiChatResult = AiChatResult(
//     1,
//     'Bạn có thể nấu gà xào cà rốt với nguyên liệu có sẵn.',
//     aiActions1.where((a) => a.status == 'proposed').toList(),
//   );

//   static final AiConversationDetail aiConversationDetail = AiConversationDetail(
//     aiConversations[0],
//     aiMessages1,
//     aiActions1.where((a) => a.status != 'rejected').toList(),
//   );

//   static final AiSettings aiSettings = AiSettings(
//     enabled: true,
//     autoExecuteLevel: 'read',
//     dailyTokenLimit: 1000,
//     available: true,
//   );

//   static final List<AiSuggestion> aiSuggestions = [
//     AiSuggestion(1, AiSuggestionType.recipe, 'Gợi ý nấu ăn từ tủ lạnh'),
//     AiSuggestion(2, AiSuggestionType.shopping, 'Gợi ý danh sách mua sắm'),
//     AiSuggestion(
//       3,
//       AiSuggestionType.food,
//       'Gợi ý giảm thiểu thực phẩm thải bỏ',
//     ),
//   ];

//   static final AiActionResult aiActionResultSuccess = AiActionResult(
//     1,
//     'success',
//     'Đã thực hiện thành công.',
//   );

//   static final AiActionResult aiActionResultFailed = AiActionResult(
//     2,
//     'failed',
//     'Không thể kết nối đến máy chủ AI.',
//   );

//   // =========================================================================
//   // HÀM TIỆN ÍCH
//   // =========================================================================
//   static User getCurrentUser() {
//     return currentUser;
//   }

//   static Group getCurrentGroup() {
//     return group;
//   }

//   static List<AiSuggestion> getAiSuggestions() {
//     return aiSuggestions;
//   }

//   static MealPlan getRandomMealPlan() {
//     final index = DateTime.now().millisecond % mealPlans.length;
//     return mealPlans[index];
//   }

//   static List<FridgeItem> getFridgeItemsExpiringSoon() {
//     return fridgeItems.where((i) => i.daysLeft > 0 && i.daysLeft <= 2).toList();
//   }

//   static List<FridgeItem> getFridgeItemsExpired() {
//     return fridgeItems.where((i) => i.daysLeft < 0).toList();
//   }

//   static List<FridgeItem> getFridgeItemsFresh() {
//     return fridgeItems.where((i) => i.daysLeft > 2).toList();
//   }

//   static List<MealPlan> getMealPlansByDate(DateTime date) {
//     return mealPlans.where((meal) => meal.plannedAt == date).toList();
//   }

//   static List<MealPlan> getMealPlansByPeriod(MealPeriod slot) {
//     return mealPlans.where((p) => p.mealPeriod == slot).toList();
//   }

//   static Recipe getRecipeByMealPlanId(int mealPlanId) {
//     final mealPlan = mealPlans.firstWhere((p) => p.id == mealPlanId);
//     return recipes.firstWhere((r) => r.id == mealPlan.recipeId);
//   }

//   static Food getFoodById(int foodId) {
//     return foods.firstWhere((f) => f.id == foodId);
//   }

//   static List<RecipeSuggestion> getCookableSuggestions() {
//     return recipeSuggestions.where((s) => s.canCook).toList();
//   }

//   static List<RecipeSuggestion> getNotCookableSuggestions() {
//     return recipeSuggestions.where((s) => !s.canCook).toList();
//   }

//   static ShoppingSession getCurrentShoppingSession(int id) {
//     return shoppingSessions.firstWhere((s) => s.id == id);
//   }

//   static List<ShoppingItem> getPendingShoppingItems() {
//     return shoppingItems
//         .where((i) => i.status == ShoppingStatus.pending)
//         .toList();
//   }

//   static List<ShoppingItem> getBoughtShoppingItems() {
//     return shoppingItems
//         .where((i) => i.status != ShoppingStatus.pending)
//         .toList();
//   }

//   static List<AppNotification> getNotificationsUnread() {
//     return notifications.where((n) => !n.isRead).toList();
//   }

//   static ShoppingSession getShoppingSessionById(int id) {
//     return shoppingSessions.firstWhere((l) => l.id == id);
//   }

//   static List<Food> getFoodsByCategoryId(int categoryId) {
//     return foods.where((f) => f.category.id == categoryId).toList();
//   }

//   static List<Food> getFoodsByUnitId(int unitId) {
//     return foods.where((f) => f.unit.id == unitId).toList();
//   }

//   static int getTotalFoods() {
//     return foods.length;
//   }

//   static AiConversation? getAiConversationById(int id) {
//     for (final c in aiConversations) {
//       if (c.id == id) return c;
//     }
//     return null;
//   }
// }
