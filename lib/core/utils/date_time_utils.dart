import 'package:intl/intl.dart';

class DateTimeUtils {
  static final DateFormat _displayFormat =
      DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _timeOnlyFormat = DateFormat('hh:mm:ss a');

  static String formatDisplay(DateTime value) => _displayFormat.format(value);
  static String formatTimeOnly(DateTime value) => _timeOnlyFormat.format(value);

  static String formatIso(DateTime value) => value.toIso8601String();
}
