import 'package:intl/intl.dart';

abstract final class AppDateFormat {
  static final pickerFirst = DateTime(1990);
  static final pickerLast = DateTime(2100, 12, 31);
  static final _api = DateFormat('yyyy-MM-dd');
  static final _display = DateFormat('MMM d, yyyy');
  static final _year = DateFormat('yyyy');
  static final _instant = DateFormat('MMM d, yyyy · HH:mm');

  static DateTime? parseApi(String? value) =>
      value == null || value.isEmpty ? null : _api.tryParseStrict(value);

  static String? toApi(DateTime? value) => value == null ? null : _api.format(value);

  static String display(DateTime value) => _display.format(value);

  static String year(DateTime value) => _year.format(value);

  static String displayInstant(String value) {
    final parsed = DateTime.tryParse(value);
    return parsed == null ? value : _instant.format(parsed.toLocal());
  }
}
