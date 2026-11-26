import 'package:flutter_test/flutter_test.dart';

import '../lib/features/meal/meal_service.dart';
import '../lib/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email('a@b.com'), isNull);
      expect(Validators.email('abc'), isNotNull);
    });

    test('mật khẩu 6-20 ký tự', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('số lượng dương, chấp nhận dấu phẩy', () {
      expect(Validators.quantity('1,5'), isNull);
      expect(Validators.parseQuantity('1,5'), 1.5);
      expect(Validators.quantity('0'), isNotNull);
      expect(Validators.quantity('abc'), isNotNull);
    });

    test('username', () {
      expect(Validators.username('lan_01'), isNull);
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('có dấu'), isNotNull);
    });
  });

  test('isoDate', () {
    expect(isoDate(DateTime(2026, 3, 5)), '2026-03-05');
    expect(parseIsoDate('2026-03-05'), DateTime(2026, 3, 5));
  });

}
