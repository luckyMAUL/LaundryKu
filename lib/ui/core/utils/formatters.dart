String _groupDigits(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    final remaining = digits.length - index;
    buffer.write(digits[index]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('.');
    }
  }
  return value < 0 ? '-$buffer' : buffer.toString();
}

String formatNumber(int value) => _groupDigits(value);

String formatRupiah(int amount) => 'Rp ${_groupDigits(amount)}';
