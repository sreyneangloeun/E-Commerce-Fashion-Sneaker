import 'package:intl/intl.dart';

import 'l10n.dart';

// Always format money the same way ("$12.50"), whatever the app language.
final _money = NumberFormat.currency(
  locale: 'en_US',
  symbol: '\$',
  decimalDigits: 2,
);
final _moneyCompact = NumberFormat.compactCurrency(
  locale: 'en_US',
  symbol: '\$',
  decimalDigits: 1,
);

String money(num v) => _money.format(v);
String moneyShort(num v) => _moneyCompact.format(v);
String dateShort(DateTime d) => DateFormat('MMM d, y').format(d);
// Khmer uses 24-hour time to avoid locale-specific AM/PM markers.
String dateTime(DateTime d) => Lang.isKm
    ? DateFormat('MMM d, y · HH:mm').format(d)
    : DateFormat('MMM d, y · h:mm a').format(d);

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return dateShort(d);
}

final _emailRe = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
bool isEmail(String v) => _emailRe.hasMatch(v.trim());
