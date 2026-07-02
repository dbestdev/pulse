import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter._();

  static final DateFormat _listFormat = DateFormat('d MMM yyyy');
  static final DateFormat _detailFormat = DateFormat('d MMM yyyy, h:mm a');

  static String short(DateTime date) => _listFormat.format(date.toLocal());

  static String full(DateTime date) => _detailFormat.format(date.toLocal());
}
