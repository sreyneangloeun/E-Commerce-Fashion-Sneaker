import 'package:flutter/material.dart';

/// One holiday look: greeting, colors and decorations.
class HolidayTheme {
  final String? title;
  final String? subtitle;
  final Color accent;
  final Color tint;
  final Color darkTint;
  final List<(IconData, Color)> decorations;

  const HolidayTheme._({
    this.title,
    this.subtitle,
    this.accent = const Color(0xFFB91C1C),
    this.tint = const Color(0xFFFFE0E0),
    this.darkTint = const Color(0xFF3A171C),
    this.decorations = const [],
  });

  bool get isHoliday => title != null;

  /// For testing, set to 'christmas', 'chinese', 'khmer', 'pchumben',
  /// 'water' or 'normal'. Keep null to follow the date.
  static const String? testHoliday = null;

  static const _normal = HolidayTheme._();

  static const _christmas = HolidayTheme._(
    title: 'Merry Christmas',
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

  static HolidayTheme current([DateTime? date]) {
    switch (testHoliday) {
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
      case 'normal':
        return _normal;
    }

    final now = date ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool between(DateTime start, DateTime end) =>
        !today.isBefore(start) && !today.isAfter(end);

    if (today.month == 12) return _christmas;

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