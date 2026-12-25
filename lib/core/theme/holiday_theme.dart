import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The kind of moving decoration.
enum ThemeEffect { none, snow, petals, bubbles, sparkle, hearts, confetti }

/// One holiday look: greeting, colors and decorations.
class HolidayTheme {
  final String? title;
  final String? subtitle;
  final Color accent;
  final Color tint;
  final Color darkTint;
  final List<(IconData, Color)> decorations;
  final ThemeEffect effect;
  final List<Color> particles;
  final List<String> emojis;

  const HolidayTheme._({
    this.title,
    this.subtitle,
    this.accent = const Color(0xFFB91C1C),
    this.tint = const Color(0xFFFFE0E0),
    this.darkTint = const Color(0xFF3A171C),
    this.decorations = const [],
    this.effect = ThemeEffect.none,
    this.particles = const [],
    this.emojis = const [],
  });

  bool get isHoliday => title != null;

  static const _key = 'holiday_theme';

  /// 'christmas', 'chinese', 'khmer', 'pchumben', 'water', 'newyear',
  /// 'valentine', 'sakura', 'galaxy' or 'normal'.
  /// Null follows the date. Screens listen to this to update at once.
  /// The saved choice is loaded the first time it is used.
  static final ValueNotifier<String?> notifier = _createNotifier();

  static String? get selected => notifier.value;

  static ValueNotifier<String?> _createNotifier() {
    final value = ValueNotifier<String?>(null);
    SharedPreferences.getInstance().then((prefs) {
      value.value = prefs.getString(_key);
    });
    return value;
  }

  /// The look for one theme, used by the preview cards.
  static HolidayTheme preview(String? name) => switch (name) {
    'christmas' => _christmas,
    'chinese' => _chineseNewYear,
    'khmer' => _khmerNewYear,
    'pchumben' => _pchumBen,
    'water' => _waterFestival,
    'newyear' => _newYear,
    'valentine' => _valentine,
    'sakura' => _sakura,
    'galaxy' => _galaxy,
    'normal' => _normal,
    _ => current(),
  };

  /// Reads the choice saved on this phone.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    notifier.value = prefs.getString(_key);
  }

  /// Saves the choice. Pass null to follow the date again.
  static Future<void> choose(String? value) async {
    notifier.value = value;
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, value);
    }
  }

  static const _normal = HolidayTheme._();

  static const _christmas = HolidayTheme._(
    title: 'Merry Christmas',
    emojis: ['🎄', '⛄', '🎅', '🎁', '🔔', '🧦', '❄️'],
    effect: ThemeEffect.snow,
    particles: [Color(0xFFE7A1A1), Color(0xFF93C5FD), Color(0xFF86EFAC)],
    subtitle: 'Enjoy the holiday shopping season.',
    decorations: [
      (Icons.ac_unit, Color(0xFFE7A1A1)),
      (Icons.star_rounded, Color(0xFFD99A1E)),
      (Icons.park_rounded, Color(0xFF15803D)),
      (Icons.card_giftcard_rounded, Color(0xFF15803D)),
    ],
  );

  static const _chineseNewYear = HolidayTheme._(
    title: 'Happy Chinese New Year',
    emojis: ['🏮', '🧧', '🐉', '🧨', '🍊', '🫖'],
    effect: ThemeEffect.sparkle,
    particles: [Color(0xFFD99A1E), Color(0xFFDC2626)],
    subtitle: 'Wishing you luck and prosperity.',
    tint: Color(0xFFFFDDD2),
    decorations: [
      (Icons.auto_awesome, Color(0xFFD99A1E)),
      (Icons.star_rounded, Color(0xFFD99A1E)),
      (Icons.celebration_rounded, Color(0xFFDC2626)),
      (Icons.redeem_rounded, Color(0xFFDC2626)),
    ],
  );

  static const _khmerNewYear = HolidayTheme._(
    title: 'Happy Khmer New Year',
    emojis: ['🌼', '🙏', '🌾', '🛕', '🥥', '🐍', '🌸'],
    effect: ThemeEffect.petals,
    particles: [Color(0xFFF59E0B), Color(0xFFDB2777), Color(0xFFE0A100)],
    subtitle: 'Wishing you a joyful new year.',
    accent: Color(0xFFB45309),
    tint: Color(0xFFFFEDC2),
    darkTint: Color(0xFF3B2A10),
    decorations: [
      (Icons.local_florist_rounded, Color(0xFFE0A100)),
      (Icons.wb_sunny_rounded, Color(0xFFF59E0B)),
      (Icons.spa_rounded, Color(0xFFDB2777)),
      (Icons.water_drop_rounded, Color(0xFF0EA5E9)),
    ],
  );

  static const _pchumBen = HolidayTheme._(
    title: 'Happy Pchum Ben',
    emojis: ['🛕', '🙏', '🕯️', '🍚', '🌼', '🌸'],
    effect: ThemeEffect.petals,
    particles: [Color(0xFFD99A1E), Color(0xFFF3C969)],
    subtitle: 'A time to honor family and ancestors.',
    accent: Color(0xFF92600A),
    tint: Color(0xFFFFF1CF),
    darkTint: Color(0xFF332A14),
    decorations: [
      (Icons.spa_rounded, Color(0xFFD99A1E)),
      (Icons.local_florist_rounded, Color(0xFFE0A100)),
      (Icons.temple_buddhist_rounded, Color(0xFFB45309)),
      (Icons.spa_rounded, Color(0xFFD99A1E)),
    ],
  );

  static const _waterFestival = HolidayTheme._(
    title: 'Happy Water Festival',
    emojis: ['🚣', '🌕', '🎆', '💧', '🐟', '🏮'],
    effect: ThemeEffect.bubbles,
    particles: [Color(0xFF0EA5E9), Color(0xFF38BDF8)],
    subtitle: 'Celebrate Bon Om Touk with us.',
    accent: Color(0xFF0369A1),
    tint: Color(0xFFD6EEFF),
    darkTint: Color(0xFF0F2A3D),
    decorations: [
      (Icons.water_drop_rounded, Color(0xFF38BDF8)),
      (Icons.nightlight_round, Color(0xFFD99A1E)),
      (Icons.sailing_rounded, Color(0xFF0369A1)),
      (Icons.waves_rounded, Color(0xFF0EA5E9)),
    ],
  );

  static const _newYear = HolidayTheme._(
    title: 'Happy New Year',
    emojis: ['🎆', '🎉', '🥂', '✨', '🎊', '🎁'],
    subtitle: 'A fresh year, a fresh style.',
    accent: Color(0xFF6D28D9),
    tint: Color(0xFFEDE4FF),
    darkTint: Color(0xFF241A3D),
    effect: ThemeEffect.confetti,
    particles: [Color(0xFF8B5CF6), Color(0xFFF59E0B), Color(0xFFEC4899), Color(0xFF10B981)],
    decorations: [
      (Icons.celebration_rounded, Color(0xFF8B5CF6)),
      (Icons.star_rounded, Color(0xFFF59E0B)),
      (Icons.auto_awesome, Color(0xFFEC4899)),
      (Icons.redeem_rounded, Color(0xFF10B981)),
    ],
  );

  static const _valentine = HolidayTheme._(
    title: 'Happy Valentine\'s Day',
    emojis: ['❤️', '🌹', '💝', '🍫', '🎀', '💌'],
    subtitle: 'Find something they will love.',
    accent: Color(0xFFBE185D),
    tint: Color(0xFFFFE0EC),
    darkTint: Color(0xFF3D1526),
    effect: ThemeEffect.hearts,
    particles: [Color(0xFFF43F5E), Color(0xFFEC4899), Color(0xFFFDA4AF)],
    decorations: [
      (Icons.favorite_rounded, Color(0xFFF43F5E)),
      (Icons.auto_awesome, Color(0xFFEC4899)),
      (Icons.card_giftcard_rounded, Color(0xFFFDA4AF)),
      (Icons.favorite_rounded, Color(0xFFF43F5E)),
    ],
  );

  static const _sakura = HolidayTheme._(
    title: 'Spring Bloom',
    emojis: ['🌸', '🌷', '🦋', '🍃', '🌼'],
    subtitle: 'Soft colors for a new season.',
    accent: Color(0xFF9D174D),
    tint: Color(0xFFFFE4F1),
    darkTint: Color(0xFF351B2A),
    effect: ThemeEffect.petals,
    particles: [Color(0xFFF9A8D4), Color(0xFFF472B6), Color(0xFFFBCFE8)],
    decorations: [
      (Icons.local_florist_rounded, Color(0xFFF9A8D4)),
      (Icons.spa_rounded, Color(0xFFF472B6)),
      (Icons.eco_rounded, Color(0xFFFBCFE8)),
      (Icons.local_florist_rounded, Color(0xFFF9A8D4)),
    ],
  );

  static const _galaxy = HolidayTheme._(
    title: 'Galaxy Night',
    emojis: ['🌙', '⭐', '🪐', '🚀', '✨'],
    subtitle: 'Shop under the stars.',
    accent: Color(0xFF4338CA),
    tint: Color(0xFFE0E4FF),
    darkTint: Color(0xFF15163A),
    effect: ThemeEffect.sparkle,
    particles: [Color(0xFF6366F1), Color(0xFFA855F7), Color(0xFF0EA5E9)],
    decorations: [
      (Icons.nightlight_round, Color(0xFF6366F1)),
      (Icons.star_rounded, Color(0xFFA855F7)),
      (Icons.rocket_launch_rounded, Color(0xFF0EA5E9)),
      (Icons.auto_awesome, Color(0xFF6366F1)),
    ],
  );

  static HolidayTheme current([DateTime? date]) {
    switch (selected) {
      case 'christmas':
        return _christmas;
      case 'chinese':
        return _chineseNewYear;
      case 'khmer':
        return _khmerNewYear;
      case 'pchumben':
        return _pchumBen;
      case 'water':
        return _waterFestival;
      case 'newyear':
        return _newYear;
      case 'valentine':
        return _valentine;
      case 'sakura':
        return _sakura;
      case 'galaxy':
        return _galaxy;
      case 'normal':
        return _normal;
    }

    final now = date ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool between(DateTime start, DateTime end) =>
        !today.isBefore(start) && !today.isAfter(end);

    if ((today.month == 12 && today.day == 31) ||
        (today.month == 1 && today.day <= 3)) {
      return _newYear;
    }
    if (today.month == 12) return _christmas;
    if (today.month == 2 && today.day >= 9 && today.day <= 14) {
      return _valentine;
    }

    // These holidays move each year. Update the dates once a year.
    if (between(DateTime(2027, 2, 1), DateTime(2027, 2, 8))) {
      return _chineseNewYear;
    }
    if (between(DateTime(2027, 4, 7), DateTime(2027, 4, 16))) {
      return _khmerNewYear;
    }
    if (between(DateTime(2027, 9, 22), DateTime(2027, 10, 1))) {
      return _pchumBen;
    }
    if (between(DateTime(2027, 11, 7), DateTime(2027, 11, 14))) {
      return _waterFestival;
    }

    return _normal;
  }
}