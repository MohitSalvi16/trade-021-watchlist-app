/// Number → Indian-style grouped string (e.g. 147625.00 → "1,47,625.00").
///
/// 021 Trade is an Indian brokerage, so prices follow the Indian numbering
/// system: groups of 2 after the first group of 3.
extension IndianNumberFormatting on num {
  String toIndianFormatted({int decimals = 2}) {
    final neg = this < 0;
    final abs = this.abs();
    final fixed = abs.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? parts[1] : '';

    final grouped = _groupIndian(intPart);
    final result = decPart.isNotEmpty ? '$grouped.$decPart' : grouped;
    return neg ? '-$result' : result;
  }

  String toSignedString({int decimals = 2}) {
    final formatted = toIndianFormatted(decimals: decimals);
    if (this > 0) return formatted;
    return formatted; // negatives already carry their '-'
  }

  String toPercentString({int decimals = 2}) {
    final formatted = abs().toStringAsFixed(decimals);
    final sign = this < 0 ? '-' : '';
    return '$sign$formatted%';
  }
}

String _groupIndian(String intPart) {
  if (intPart.length <= 3) return intPart;
  final last3 = intPart.substring(intPart.length - 3);
  final rest = intPart.substring(0, intPart.length - 3);
  final buffer = StringBuffer();
  // Walk the remaining digits right-to-left in chunks of 2.
  for (int i = rest.length; i > 0; i -= 2) {
    final start = (i - 2).clamp(0, rest.length);
    final chunk = rest.substring(start, i);
    if (buffer.isEmpty) {
      buffer.write(chunk);
    } else {
      buffer.write(',');
      buffer.write(chunk);
    }
  }
  final reversed = buffer.toString().split(',').reversed.join(',');
  return '$reversed,$last3';
}
