import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  /// Formatea el valor numérico como moneda peruana (S/).
  static String formatSoles(num? value) {
    if (value == null) return 'S/ 0.00';

    final NumberFormat formatter = NumberFormat.currency(locale: 'es_PE', symbol: 'S/', decimalDigits: 2);

    return formatter.format(value);
  }

  /// Opción adicional si quieres solo el número (sin símbolo)
  static String formatNumber(num? value, {int decimals = 2}) {
    if (value == null) return '0.00';
    final NumberFormat formatter = NumberFormat.currency(locale: 'es_PE', symbol: '', decimalDigits: decimals);
    return formatter.format(value).trim();
  }
}
