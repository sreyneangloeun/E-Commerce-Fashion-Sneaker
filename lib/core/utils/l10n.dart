import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../services/settings_store.dart';
import '../l10n/km_strings.dart';

/// Languages offered in the app. English is the source language; Khmer is
/// provided by [kmExact] / [kmPatterns]. Anything without a translation
/// falls back to English instead of breaking.
const supportedLanguages = {'en': 'English', 'km': 'ភាសាខ្មែរ (Khmer)'};

/// Current language code. Kept in sync by [SettingsStore] so plain functions
/// (snackbars, validators, notifications) can translate without a context.
class Lang {
  Lang._();
  static String code = 'en';
  static bool get isKm => code == 'km';
}

final _sep = RegExp(r'\s*·\s*');
final _tail = RegExp(r'^(.+?) \(([^()]+)\)$');
final _groupRef = RegExp(r'\{(\*?)(\d)\}|\{\?(\d)\|([^}]*)\}');

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Translate [s] into the current language (identity for English).
String trs(String s) => Lang.isKm ? _km(s) : s;

String _kmExact(String s) => kmExact[s] ?? kmExact[_cap(s)] ?? s;

String _km(String s) {
  if (s.trim().isEmpty) return s;
  final direct = kmExact[s];
  if (direct != null) return direct;

  // 1) Parts joined with a middle dot: "Nike · Black · M"
  if (s.contains('·') && !s.startsWith('·')) {
    final out = StringBuffer();
    var last = 0;
    for (final m in _sep.allMatches(s)) {
      out.write(_km(s.substring(last, m.start)));
      out.write(m.group(0));
      last = m.end;
    }
    out.write(_km(s.substring(last)));
    final r = out.toString();
    if (r != s) return r;
  }

  // 2) Regex patterns for interpolated text
  for (final (re, tpl) in kmPatterns) {
    final m = re.firstMatch(s);
    if (m == null) continue;
    if (tpl == '@KEEP') return s;
    return tpl.replaceAllMapped(_groupRef, (g) {
      if (g[3] != null) {
        final idx = int.parse(g[3]!);
        return (m.groupCount >= idx && m.group(idx) != null) ? g[4]! : '';
      }
      final idx = int.parse(g[2]!);
      final raw = m.groupCount >= idx ? (m.group(idx) ?? '') : '';
      return g[1] == '*' ? _kmExact(raw) : raw;
    });
  }

  // 3) "Title (3)" / "Title (SUMMER20)"
  final t = _tail.firstMatch(s);
  if (t != null) {
    final head = _km(t.group(1)!);
    if (head != t.group(1)) return '$head (${t.group(2)})';
  }

  // 4) Trailing full stop on an otherwise known sentence.
  if (s.endsWith('.') && s.length > 3) {
    final base = s.substring(0, s.length - 1);
    final r = _km(base);
    if (r != base) return '$r។';
  }
  return s;
}

extension TrX on BuildContext {
  /// Translate [key] using the current app language (reactive).
  String tr(String key) {
    watch<SettingsStore>();
    return trs(key);
  }
}
