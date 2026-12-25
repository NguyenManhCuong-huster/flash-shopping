import 'package:di_cho_tien_loi/core/widgets/info_box.dart';
import 'package:di_cho_tien_loi/features/diet/diet.dart';
import 'package:di_cho_tien_loi/features/diet/diet_detail_page.dart';
import 'package:di_cho_tien_loi/features/diet/diet_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _DietService implements DietService {
  @override
  Future<DietType> guideline(String code) async => const DietType(
    code: 'test',
    name: 'Chế độ ăn',
    kind: DietKind.medical,
    summary: '',
    guideline: '''
# Chế độ ăn
> Cảnh báo chung
## Mục tiêu
- Ăn **đa dạng**.
- Uống đủ nước.
## Nên ăn
- Rau xanh.
## Mục trống
''',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('groups each guideline heading and its contents in a card', (tester) async {
    await tester.pumpWidget(
      Provider<DietService>.value(
        value: _DietService(),
        child: const MaterialApp(
          home: DietDetailPage(code: 'test', title: 'Chế độ ăn'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Finder cardFor(String heading) => find.ancestor(
      of: find.text(heading),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.padding == const EdgeInsets.all(8) &&
            widget.decoration is BoxDecoration,
      ),
    );

    final goalCard = cardFor('Mục tiêu');
    final foodCard = cardFor('Nên ăn');
    final emptyCard = cardFor('Mục trống');
    expect(goalCard, findsOneWidget);
    expect(foodCard, findsOneWidget);
    expect(emptyCard, findsOneWidget);
    expect(find.descendant(of: goalCard, matching: find.byType(Divider)), findsOneWidget);
    expect(find.descendant(of: foodCard, matching: find.byType(Divider)), findsOneWidget);
    expect(find.descendant(of: emptyCard, matching: find.byType(Divider)), findsNothing);
    expect(find.descendant(of: goalCard, matching: find.text('Ăn đa dạng.', findRichText: true)), findsOneWidget);
    expect(find.descendant(of: goalCard, matching: find.text('Uống đủ nước.', findRichText: true)), findsOneWidget);
    expect(find.descendant(of: foodCard, matching: find.text('Rau xanh.', findRichText: true)), findsOneWidget);
    expect(find.descendant(of: goalCard, matching: find.byType(InfoBox)), findsNothing);
    expect(find.text('Cảnh báo chung'), findsOneWidget);
  });
}
