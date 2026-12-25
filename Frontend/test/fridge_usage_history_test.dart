import 'package:di_cho_tien_loi/features/food/food.dart';
import 'package:di_cho_tien_loi/features/food/food_service.dart';
import 'package:di_cho_tien_loi/features/fridge/fridge_item.dart';
import 'package:di_cho_tien_loi/features/fridge/fridge_item_service.dart';
import 'package:di_cho_tien_loi/features/fridge/fridge_item_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class _FoodService implements FridgeItemService {
  int loads = 0;
  bool consumed = false;

  FridgeItem _item({bool includeHistory = false}) => FridgeItem(
    id: 41,
    food: const Food(
      id: 31,
      name: 'Cà rốt',
      category: NamedItem(id: 3, name: 'Rau'),
      unit: NamedItem(id: 1, name: 'kg'),
    ),
    quantity: consumed ? 1.75 : 3,
    useWithin: DateTime(2030),
    location: StorageLocation.cool,
    version: consumed ? 2 : 1,
    status: FridgeItemStatus.fresh,
    daysLeft: 10,
    purchasedAt: DateTime(2026, 1, 1),
    storedAt: DateTime(2026, 1, 1),
    usageHistory: includeHistory && consumed
        ? [
            FridgeUsage(
              quantity: 1.25,
              remainingQuantity: 1.75,
              unitName: 'kg',
              occurredAt: DateTime(2026, 1, 2, 14, 30),
            ),
          ]
        : [],
  );

  @override
  Future<FridgeItem> fridgeItem(int id) async {
    loads++;
    return _item(includeHistory: true);
  }

  @override
  Future<FridgeItem?> consume(
    FridgeItem item,
    double quantity, {
    bool discard = false,
    String? note,
  }) async {
    expect(quantity, 1.25);
    consumed = true;
    return _item();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async => initializeDateFormatting('vi'));

  test('parses usage quantities and timestamp from the API', () {
    final usage = FridgeUsage.fromJson({
      'quantity': 1.25,
      'remainingQuantity': 0,
      'unitName': 'kg',
      'occurredAt': '2026-01-02T07:30:00Z',
    });
    expect(usage.quantity, 1.25);
    expect(usage.remainingQuantity, 0);
    expect(usage.unitName, 'kg');
    expect(usage.occurredAt.toUtc(), DateTime.utc(2026, 1, 2, 7, 30));
  });

  testWidgets(
    'shows empty history and refreshes it after partial consumption',
    (tester) async {
      final service = _FoodService();
      await tester.pumpWidget(
        Provider<FridgeItemService>.value(
          value: service,
          child: const MaterialApp(
            home: FridgeItemDetailPage(fridgeItemId: 41),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa có lịch sử sử dụng.'), findsOneWidget);

      await tester.ensureVisible(find.text('Đã dùng'));
      await tester.tap(find.text('Đã dùng'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '1.25');
      await tester.tap(find.text('Xác nhận'));
      await tester.pumpAndSettle();

      expect(service.loads, 2);
      expect(find.text('Chưa có lịch sử sử dụng.'), findsNothing);
      expect(find.text('14:30 - 02/01/2026'), findsOneWidget);
      expect(find.text('1,25 kg'), findsOneWidget);
      expect(find.text('1,75 kg'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    },
  );
}
