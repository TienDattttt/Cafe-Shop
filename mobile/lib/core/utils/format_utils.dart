import 'package:intl/intl.dart';

class FormatUtils {
  static String currency(num value) =>
      NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0)
          .format(value);

  /// Định dạng ngày ngắn gọn: 29/10/2025 14:30
  static String shortDate(dynamic date, {String pattern = 'dd/MM/yyyy HH:mm'}) {
    if (date == null) return '';

    DateTime? dt;
    if (date is DateTime) {
      dt = date;
    } else if (date is String) {
      try {
        dt = DateTime.parse(date);
      } catch (_) {
        // fallback: SQL-style "yyyy-MM-dd HH:mm:ss"
        try {
          dt = DateFormat('yyyy-MM-dd HH:mm:ss').parse(date);
        } catch (_) {}
      }
    } else if (date is int) {
      // timestamp: auto-detect milliseconds/seconds
      dt = date > 10000000000
          ? DateTime.fromMillisecondsSinceEpoch(date)
          : DateTime.fromMillisecondsSinceEpoch(date * 1000);
    }

    if (dt == null) return '';
    return DateFormat(pattern).format(dt);
  }
}
