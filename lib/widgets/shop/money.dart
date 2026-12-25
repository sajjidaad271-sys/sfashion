/// Prices are kept as whole cents, so that sums are always exact.
library;

const String currency = r'$';

/// `$120` for whole prices and `$69.99` for the others. With [exact], the
/// decimals are always written.
String formatCents(int cents, {bool exact = false}) {
  final int value = cents.abs();
  final String text = value % 100 == 0 && !exact
      ? '${value ~/ 100}'
      : '${value ~/ 100}.${'${value % 100}'.padLeft(2, '0')}';
  return '${cents < 0 ? '-' : ''}$currency$text';
}

/// Reads `69.99`, `69,99` or `$69.99`; null when it is not a price.
int? parseCents(String text) {
  final String clean =
      text.replaceAll(currency, '').replaceAll(',', '.').trim();
  if (!RegExp(r'^\d{1,7}(\.\d{1,2})?$').hasMatch(clean)) return null;
  return (double.parse(clean) * 100).round();
}
