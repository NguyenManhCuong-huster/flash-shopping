import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:di_cho_tien_loi/core/model_common.dart';
import 'package:di_cho_tien_loi/features/food/food.dart';
import 'package:di_cho_tien_loi/features/food/food_service.dart';
import 'package:di_cho_tien_loi/features/foodStorage/food_storage_page.dart';
import 'package:di_cho_tien_loi/features/shopping/shopping.dart';
import 'package:di_cho_tien_loi/features/shopping/shopping_service.dart';

class _ShoppingService implements ShoppingService {
  int requests = 0;

  @override
  Future<Paged<ShoppingSession>> sessions({
    bool? done = false,
    bool assignedToMe = false,
    String query = '',
    int page = 1,
  }) async {
    requests++;
    final session = ShoppingSession.fromJson({
      'id': 1,
      'name': 'Mua sắm',
      'assignedTo': <String, dynamic>{},
      'items': [
        _item(1, 'Cà rốt', 1, 'Rau củ'),
        _item(2, 'Cà chua', 1, 'Rau củ'),
        _item(3, 'Táo', 2, 'Trái cây'),
      ],
    });
    return Paged([session]);
  }

  Map<String, dynamic> _item(int id, String name, int categoryId, String category) => {
    'id': id,
    'sessionId': 1,
    'status': 'bought',
    'quantity': 1,
    'food': {
      'id': id,
      'name': name,
      'category': {'id': categoryId, 'name': category},
      'unit': {'id': 1, 'name': 'kg'},
    },
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FoodService implements FoodService {
  @override
  Future<List<NamedItem>> categories({bool refresh = false}) async => [
    const NamedItem(id: 1, name: 'Rau củ'),
    const NamedItem(id: 2, name: 'Trái cây'),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('search and category filters combine without reloading', (tester) async {
    final shopping = _ShoppingService();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ShoppingService>.value(value: shopping),
          Provider<FoodService>.value(value: _FoodService()),
        ],
        child: const MaterialApp(home: FoodStoragePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cà rốt'), findsOneWidget);
    expect(find.text('Táo'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  CÀ  ');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Cà rốt'), findsOneWidget);
    expect(find.text('Cà chua'), findsOneWidget);
    expect(find.text('Táo'), findsNothing);

    await tester.tap(find.text('Trái cây'));
    await tester.pump();
    expect(find.text('Cà rốt'), findsNothing);
    expect(find.text('Chưa có thực phẩm nào trong kho.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Táo'), findsOneWidget);
    expect(find.text('Cà rốt'), findsNothing);

    await tester.tap(find.text('Tất cả'));
    await tester.pump();
    expect(find.text('Cà rốt'), findsOneWidget);
    expect(find.text('Táo'), findsOneWidget);
    expect(shopping.requests, 1);
  });
}
