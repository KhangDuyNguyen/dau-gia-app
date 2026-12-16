import 'package:intl/intl.dart';

/// Định dạng tiền và thời gian dùng chung.
class Formatters {
  Formatters._();

  static final NumberFormat _vnd = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );
  static final DateFormat _dateTime = DateFormat('HH:mm dd/MM/yyyy');

  static String currency(num value) => _vnd.format(value);

  static String dateTime(DateTime value) => _dateTime.format(value);

  /// Ví dụ: "2 ngày 03:15:09" hoặc "00:05:30".
  static String duration(Duration d) {
    if (d.isNegative) return '00:00:00';
    final days = d.inDays;
    final h = (d.inHours % 24).toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return days > 0 ? '$days ngày $h:$m:$s' : '$h:$m:$s';
  }
}
