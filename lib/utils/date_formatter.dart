import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  /// Ejemplo: "15 de octubre de 2025"
  static String formatLongEs(DateTime date) {
    final DateFormat formatter = DateFormat("d 'de' MMMM 'de' y", 'es_ES');
    return _capitalize(formatter.format(date));
  }

  /// Ejemplo: "15/10/2025"
  static String formatShort(DateTime date) => DateFormat('dd/MM/yyyy').format(date);

  /// Ejemplo: "15 oct 2025"
  static String formatShortEs(DateTime date) {
    final DateFormat formatter = DateFormat('d MMM y', 'es_ES');
    return _capitalize(formatter.format(date));
  }

  /// Ejemplo: "15 - 20 oct 2025"
  static String formatRange(DateTime start, DateTime end) {
    final String startStr = DateFormat('d MMM', 'es_ES').format(start);
    final String endStr = DateFormat('d MMM y', 'es_ES').format(end);
    return '$startStr - $endStr';
  }

  /// Ejemplo: "miércoles, 15 de octubre de 2025"
  static String formatFull(DateTime date) {
    final DateFormat formatter = DateFormat("EEEE, d 'de' MMMM 'de' y", 'es_ES');
    return _capitalize(formatter.format(date));
  }

  /// Capitaliza la primera letra (porque intl devuelve minúsculas en español)
  static String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
