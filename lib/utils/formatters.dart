import 'package:intl/intl.dart';

String formatMoney(double value, {String symbol = '₹'}) {
  final formatter = NumberFormat.currency(
    locale: symbol == '₹' ? 'en_IN' : 'en_US',
    symbol: symbol,
    decimalDigits: value % 1 == 0 ? 0 : 2,
  );
  return formatter.format(value);
}

String formatCompactMoney(double value, {String symbol = '₹'}) =>
    NumberFormat.compactCurrency(
      locale: symbol == '₹' ? 'en_IN' : 'en_US',
      symbol: symbol,
      decimalDigits: 1,
    ).format(value);

String formatDate(DateTime value) => DateFormat('dd MMM yyyy').format(value);
