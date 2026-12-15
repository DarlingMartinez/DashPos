import 'package:intl/intl.dart';

import '../constants/app_strings.dart';

/// Formateadores estándar de moneda y fecha para DashPos.
abstract final class AppFormatters {
  static String currency(
    num value, {
    String currencyCode = AppStrings.defaultCurrency,
  }) {
    final decimalDigits = currencyCode == 'COP' ? 0 : 2;
    final symbol = currencyCode == 'COP' ? r'$' : '$currencyCode ';
    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(value);
  }

  static String shortDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String dateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
}
