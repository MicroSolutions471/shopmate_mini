class CurrencyFormatter {
  /// Formats a double value according to the rules:
  /// - 145.00 -> 145
  /// - 145.50 -> 145.5
  /// - 145.56 -> 145.56
  /// - 145.09 -> 145.09
  static String format(double value) {
    // Convert to string with max 2 decimal places to handle precision issues
    String str = value.toStringAsFixed(2);

    // If it ends with .00, remove it completely
    if (str.endsWith('.00')) {
      return str.substring(0, str.length - 3);
    }

    // If it ends with a 0 after a decimal point (e.g. .50), remove the trailing 0
    if (str.endsWith('0') && str.contains('.')) {
      return str.substring(0, str.length - 1);
    }

    return str;
  }
}
