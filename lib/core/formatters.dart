/// Lightweight formatting helpers (no external packages required).
abstract final class Formatters {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// 289000 -> "UGX 289,000"
  static String price(num amount) => 'UGX ${number(amount.round())}';

  /// 1150000 -> "1,150,000"
  static String number(int value) {
    if (value == 0) {
      return '0';
    }
    final negative = value < 0;
    var remaining = value.abs();
    final groups = <String>[];
    while (remaining > 0) {
      final group = remaining % 1000;
      remaining ~/= 1000;
      groups.add(remaining > 0 ? group.toString().padLeft(3, '0') : '$group');
    }
    final joined = groups.reversed.join(',');
    return negative ? '-$joined' : joined;
  }

  /// 1240 -> "1.2k", 23000 -> "23k", 999 -> "999"
  static String compact(int value) {
    if (value < 1000) {
      return '$value';
    }
    final thousands = value / 1000;
    if (thousands >= 100) {
      return '${thousands.round()}k';
    }
    return '${thousands.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}k';
  }

  static String two(int value) => value.toString().padLeft(2, '0');

  /// 30 Nov 2026
  static String date(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// 14:30
  static String time(DateTime date) => '${two(date.hour)}:${two(date.minute)}';

  /// 30 Nov 2026, 14:30
  static String dateTime(DateTime date) => '${date(date)}, ${time(date)}';

  /// 3 items / 1 item
  static String count(int value, String singular, [String? plural]) =>
      '$value ${value == 1 ? singular : (plural ?? '${singular}s')}';

  /// "Abisayi Kusasira" -> "AK"
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Hour-of-day greeting.
  static String greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }
}
