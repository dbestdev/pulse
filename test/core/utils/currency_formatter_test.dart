import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter.formatKobo', () {
    test('formats whole naira with the NGN symbol and grouping', () {
      expect(CurrencyFormatter.formatKobo(1250000), 'NGN 12,500.00');
    });

    test('keeps the kobo remainder as two decimal places', () {
      expect(CurrencyFormatter.formatKobo(1255050), 'NGN 12,550.50');
    });

    test('formats zero', () {
      expect(CurrencyFormatter.formatKobo(0), 'NGN 0.00');
    });

    test('formats small amounts below one naira', () {
      expect(CurrencyFormatter.formatKobo(500), 'NGN 5.00');
      expect(CurrencyFormatter.formatKobo(50), 'NGN 0.50');
    });
  });
}
