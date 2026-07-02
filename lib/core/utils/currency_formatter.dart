import 'package:intl/intl.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static final NumberFormat _naira = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'NGN ',
    decimalDigits: 2,
  );

  static const int _koboPerNaira = 100;

  static String formatKobo(int amountKobo) {
    return _naira.format(amountKobo / _koboPerNaira);
  }
}
