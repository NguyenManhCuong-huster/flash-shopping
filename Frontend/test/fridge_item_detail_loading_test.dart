import 'dart:async';

import 'package:di_cho_tien_loi/core/api_client.dart';
import 'package:di_cho_tien_loi/features/food/food.dart';
import 'package:di_cho_tien_loi/features/fridge/fridge_item.dart';
import 'package:di_cho_tien_loi/features/fridge/fridge_item_service.dart';
import 'package:di_cho_tien_loi/features/fridge/fridge_item_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class _FoodService implements FridgeItemService {
  final requests = <int>[];
  final responses = <Completer<FridgeItem>>[];

  @override
  Future<FridgeItem> fridgeItem(int id) {
    requests.add(id);
    final response = Completer<FridgeItem>();
    responses.add(response);
    return response.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

FridgeItem _item() => FridgeItem(
  id: 41,
  food: const Food(
    id: 31,
    name: 'Cà rốt',
    category: NamedItem(id: 3, name: 'Rau'),
    unit: NamedItem(id: 1, name: 'kg'),
  ),
  quantity: 3,
  useWithin: DateTime(2030),
  location: StorageLocation.cool,
  version: 1,
  status: FridgeItemStatus.fresh,
  daysLeft: 10,
);

void main() {
  setUpAll(() async => initializeDateFormatting('vi'));

  testWidgets('loads the selected item before displaying its details', (
    tester,
  ) async {
    final service = _FoodService();
    await tester.pumpWidget(
      Provider<FridgeItemService>.value(
        value: service,
        child: const MaterialApp(home: FridgeItemDetailPage(fridgeItemId: 41)),
      ),
    );

    expect(service.requests, [41]);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Cà rốt'), findsNothing);
    expect(find.text('Vứt bỏ / hỏng'), findsNothing);

    service.responses.single.complete(_item());
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Cà rốt'), findsOneWidget);
    expect(find.text('Chưa có lịch sử sử dụng.'), findsOneWidget);
  });

  testWidgets('shows a loading error and retries the same item', (
    tester,
  ) async {
    final service = _FoodService();
    await tester.pumpWidget(
      Provider<FridgeItemService>.value(
        value: service,
        child: const MaterialApp(home: FridgeItemDetailPage(fridgeItemId: 41)),
      ),
    );

    service.responses.single.completeError(
      ApiException('test', 'Không tải được'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Không tải được'), findsOneWidget);
    expect(find.text('Vứt bỏ / hỏng'), findsNothing);

    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    expect(service.requests, [41, 41]);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    service.responses.last.complete(_item());
    await tester.pumpAndSettle();
    expect(find.text('Cà rốt'), findsOneWidget);
  });
}
