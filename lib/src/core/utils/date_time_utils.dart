import 'package:intl/intl.dart';

class DateTimeUtils {
  const DateTimeUtils._();

  static final _dateFormat = DateFormat('yyyy-MM-dd');
  static final _timeFormat = DateFormat('HH:mm');
  static final _dateTimeFormat = DateFormat('yyyy-MM-ddTHH:mm:ss');

  static String formatDate(DateTime value) => _dateFormat.format(value);

  static String formatTime(DateTime value) => _timeFormat.format(value);

  static String formatDateTime(DateTime value) => _dateTimeFormat.format(value);

  static DateTime combine(DateTime date, DateTime time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  static int calculateDurationInSeconds(DateTime start, DateTime end) {
    return end.difference(start).inSeconds.clamp(0, 999999999);
  }
}

