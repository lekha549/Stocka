/// Formats monetary values concisely without pulling in heavy locale bundles.
class CurrencyFormatter {
  const CurrencyFormatter._();

  static String format(double amount, {String symbol = r'$'}) {
    final negative = amount < 0;
    final abs = amount.abs();
    final parts = abs.toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final posFromEnd = intPart.length - i;
      buffer.write(intPart[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }

    return '${negative ? '-' : ''}$symbol$buffer.$decPart';
  }

  static String compact(double amount, {String symbol = r'$'}) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000) {
      return '$sign$symbol${(abs / 1000000).toStringAsFixed(1)}M';
    }
    if (abs >= 1000) {
      return '$sign$symbol${(abs / 1000).toStringAsFixed(1)}k';
    }
    return format(amount, symbol: symbol);
  }
}
