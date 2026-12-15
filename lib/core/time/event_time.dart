
String formatWithOffset(DateTime time) {
  final local = time.toLocal();
  final offset = local.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final abs = offset.abs();
  String two(int n) {
    return n.toString().padLeft(2, '0');
  }

  final date =
      '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}';
  final clock = '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  final zone = '$sign${two(abs.inHours)}:${two(abs.inMinutes % 60)}';
  return '${date}T$clock$zone';
}
