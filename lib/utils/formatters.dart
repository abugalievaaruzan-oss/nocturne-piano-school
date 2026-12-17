/// 45000 -> "45 000 ₸" (неразрывный пробел между разрядами).
String formatPrice(double value) {
  final digits = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('\u00A0');
    }
  }
  return '${buffer.toString()}\u00A0₸';
}

/// 1 месяц, 2 месяца, 5 месяцев.
String pluralMonths(int n) {
  final mod10 = n % 10;
  final mod100 = n % 100;
  if (mod10 == 1 && mod100 != 11) return '$n месяц';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$n месяца';
  }
  return '$n месяцев';
}
