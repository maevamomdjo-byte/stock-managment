import 'package:intl/intl.dart';


String formatAmountFCFA(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'FCFA',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}