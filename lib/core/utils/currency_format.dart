/// Helpers to format naira amounts and coin counts for the wallet screens.
String formatGrouped(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}$buffer';
}

/// `125750` becomes `₦125,750.00`. Set [showCents] to false to drop `.00`
/// for whole amounts, for example package prices.
String formatNaira(double value, {bool showCents = true}) {
  final negative = value < 0;
  final abs = value.abs();
  final whole = abs.floor();
  final cents = ((abs - whole) * 100).round();
  final sign = negative ? '-' : '';
  if (!showCents && cents == 0) {
    return '$sign₦${formatGrouped(whole)}';
  }
  final centsText = (cents == 100 ? 0 : cents).toString().padLeft(2, '0');
  final wholeValue = cents == 100 ? whole + 1 : whole;
  return '$sign₦${formatGrouped(wholeValue)}.$centsText';
}
