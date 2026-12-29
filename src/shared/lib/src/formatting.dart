
library;

String formatScore(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}

int rankOf(int value, Iterable<int> rankedValues) {
  final better = rankedValues.where((other) => other > value).length;
  return better + 1;
}
