import 'package:intl/intl.dart';

/// Formats numeric prices into BDT (৳) for UI display only.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _bdtFormat = NumberFormat.currency(
    locale: 'en_BD',
    symbol: '৳',
    decimalDigits: 0,
  );

  static final NumberFormat _bdtDecimalFormat = NumberFormat.currency(
    locale: 'en_BD',
    symbol: '৳',
    decimalDigits: 2,
  );

  static String formatBdt(double amount) {
    if (amount == amount.roundToDouble()) {
      return _bdtFormat.format(amount);
    }
    return _bdtDecimalFormat.format(amount);
  }
}
