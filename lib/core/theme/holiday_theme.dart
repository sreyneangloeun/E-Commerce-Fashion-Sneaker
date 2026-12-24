import 'package:flutter/material.dart';

typedef _HolidayWindow = ({
  int startMonth,
  int startDay,
  int endMonth,
  int endDay,
  HolidayTheme holiday,
});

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

  static const _normal = HolidayTheme._(
    accent: Color(0xFFDC2626),
    tint: Color(0xFFFEE2E2),
    darkTint: Color(0xFF491B22),
  );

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

  // Update these date windows annually from the published holiday calendar.
  static const Map<int, List<_HolidayWindow>> _movableWindows = {
    2026: [
      (
        startMonth: 2,
        startDay: 15,
        endMonth: 2,
        endDay: 19,
        holiday: _chineseNewYear,
      ),
      (
        startMonth: 10,
        startDay: 10,
        endMonth: 10,
        endDay: 12,
        holiday: _pchumBen,
      ),
      (
        startMonth: 11,
        startDay: 24,
        endMonth: 11,
        endDay: 26,
        holiday: _waterFestival,
      ),
    ],
    2027: [
      (
        startMonth: 2,
        startDay: 1,
        endMonth: 2,
        endDay: 8,
        holiday: _chineseNewYear,
      ),
      (
        startMonth: 9,
        startDay: 22,
        endMonth: 10,
        endDay: 1,
        holiday: _pchumBen,
      ),
      (
        startMonth: 11,
        startDay: 7,
        endMonth: 11,
        endDay: 14,
        holiday: _waterFestival,
      ),
    ],
  };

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

    if (today.month == 12) return _christmas;
    if (today.month == 4 && today.day >= 13 && today.day <= 16) {
      return _khmerNewYear;
    }

    for (final window in _movableWindows[today.year] ?? const []) {
      final start = DateTime(today.year, window.startMonth, window.startDay);
      final end = DateTime(today.year, window.endMonth, window.endDay);
      if (!today.isBefore(start) && !today.isAfter(end)) {
        return window.holiday;
      }
    }

    return _normal;
  }
}
