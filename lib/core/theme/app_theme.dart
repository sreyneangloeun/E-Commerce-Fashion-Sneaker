import 'package:flutter/material.dart';

import 'holiday_theme.dart';

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppRadius {
  static const control = 16.0;
  static const card = 22.0;
  static const panel = 28.0;
}

class AppColors {
  static const black = Color(0xFF1F2937);
  static const white = Color(0xFFFFFFFF);
  static Color get primary => HolidayTheme.current().accent;
  static Color get primaryHover {
    final holiday = HolidayTheme.current();
    return holiday.isHoliday
        ? Color.lerp(holiday.accent, Colors.black, 0.18)!
        : const Color(0xFFB91C1C);
  }

  static Color get secondary => primary;
  static const background = gray50;
  static const card = white;
  static const textPrimary = black;
  static const textSecondary = gray600;
  static const border = Color(0xFF818B9B);
  static const warningText = Color(0xFF92400E);
  static Color get orange => primary;
  static Color get orangeSoft => HolidayTheme.current().tint;
  static const gray50 = Color(0xFFF8FAFC);
  static const gray100 = Color(0xFFF1F5F9);
  static const gray200 = Color(0xFFE5E7EB);
  static const gray400 = Color(0xFF6B7280);
  static const gray600 = Color(0xFF475569);
  static const darkSurface = Color(0xFF0B1220);
  static const darkCard = Color(0xFF162033);
  static const success = Color(0xFF15803D);
  static const danger = Color(0xFFB91C1C);
  static const warning = Color(0xFFF59E0B);
  static const neutral = Color(0xFF475569);
  static const info = Color(0xFF2563EB);
  static const purple = Color(0xFF6D28D9);

  /// Resolve semantic foreground colors for readable text on themed surfaces.
  static Color foreground(Color color, Brightness brightness) {
    final holiday = HolidayTheme.current();
    if (color == primary) {
      if (brightness == Brightness.light) return primaryHover;
      return holiday.isHoliday
          ? Color.lerp(color, Colors.white, 0.48)!
          : const Color(0xFFFCA5A5);
    }
    if (brightness == Brightness.light) {
      if (color == warning || color == warningText) return warningText;
      if (color == danger) return primaryHover;
      return color;
    }
    if (color == gray400 || color == gray600 || color == neutral) {
      return const Color(0xFFCBD5E1);
    }
    if (color == black) return const Color(0xFFF8FAFC);
    if (color == success) return const Color(0xFF86EFAC);
    if (color == danger) return const Color(0xFFFCA5A5);
    if (color == warning || color == warningText) {
      return const Color(0xFFFCD34D);
    }
    if (color == info) return const Color(0xFF93C5FD);
    if (color == purple) return const Color(0xFFC4B5FD);
    return color;
  }
}

class AppTheme {
  static ThemeData light([HolidayTheme? holiday]) =>
      _build(Brightness.light, holiday ?? HolidayTheme.current());
  static ThemeData dark([HolidayTheme? holiday]) =>
      _build(Brightness.dark, holiday ?? HolidayTheme.current());

  static ThemeData _build(Brightness b, HolidayTheme holiday) {
    final dark = b == Brightness.dark;
    final baseBg = dark ? AppColors.darkSurface : AppColors.gray50;
    final fg = dark ? AppColors.white : AppColors.black;
    final baseCard = dark ? AppColors.darkCard : AppColors.white;
    final bg = holiday.isHoliday
        ? Color.lerp(
            baseBg,
            dark ? holiday.darkTint : holiday.tint,
            dark ? 0.28 : 0.12,
          )!
        : baseBg;
    final card = holiday.isHoliday
        ? Color.lerp(
            baseCard,
            dark ? holiday.darkTint : holiday.tint,
            dark ? 0.32 : 0.08,
          )!
        : baseCard;
    final primary = holiday.accent;
    final primaryHover = holiday.isHoliday
        ? Color.lerp(primary, Colors.black, 0.18)!
        : const Color(0xFFB91C1C);
    final primaryContainer = dark ? holiday.darkTint : holiday.tint;
    final primaryForeground = holiday.isHoliday
        ? (dark ? Color.lerp(primary, Colors.white, 0.48)! : primaryHover)
        : (dark ? const Color(0xFFFCA5A5) : primaryHover);
    final actionForeground = holiday.isHoliday
        ? primaryForeground
        : (dark ? const Color(0xFFFCA5A5) : primary);
    final secondaryText = dark ? const Color(0xFFCBD5E1) : AppColors.gray600;
    final border = dark ? const Color(0xFF64748B) : AppColors.border;
    final disabledText = dark ? const Color(0xFFCBD5E1) : AppColors.gray600;
    final disabledBackground = dark
        ? const Color(0xFF334155)
        : AppColors.gray200;
    final errorColor = dark ? const Color(0xFFFCA5A5) : AppColors.danger;
    final scheme = ColorScheme.fromSeed(seedColor: primary, brightness: b)
        .copyWith(
          primary: primary,
          onPrimary: Colors.white,
          surface: card,
          onSurface: fg,
          onSurfaceVariant: secondaryText,
          secondary: AppColors.secondary,
          onSecondary: Colors.white,
          primaryContainer: primaryContainer,
          onPrimaryContainer: dark ? Colors.white : primaryHover,
          outline: border,
          outlineVariant: border,
          error: errorColor,
          onError: dark ? AppColors.darkSurface : Colors.white,
          errorContainer: dark
              ? const Color(0xFF4A2026)
              : const Color(0xFFFEE2E2),
          onErrorContainer: dark ? const Color(0xFFFCA5A5) : AppColors.danger,
        );
    OutlineInputBorder ob(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: c, width: w),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: border,
      disabledColor: disabledText,
      iconTheme: IconThemeData(color: secondaryText),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.22),
        selectionHandleColor: primary,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bg,
        selectedItemColor: primary,
        unselectedItemColor: secondaryText,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(color: fg, fontSize: 14),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(card),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        textStyle: TextStyle(color: fg, fontSize: 14),
      ),
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: card,
        foregroundColor: fg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: fg,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w900,
          height: 1.2,
          color: fg,
        ),
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: fg,
          height: 1.25,
        ),
        headlineSmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: fg, height: 1.4),
        bodyMedium: TextStyle(fontSize: 14, color: fg, height: 1.4),
        bodySmall: TextStyle(fontSize: 13, color: secondaryText, height: 1.5),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: fg,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: dark ? 0 : 1,
        shadowColor: AppColors.black.withValues(alpha: 0.06),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: ob(border),
        enabledBorder: ob(border),
        focusedBorder: ob(primary, 1.8),
        errorBorder: ob(errorColor),
        focusedErrorBorder: ob(errorColor, 1.6),
        hintStyle: TextStyle(color: secondaryText),
        labelStyle: TextStyle(color: secondaryText),
        floatingLabelStyle: TextStyle(color: actionForeground),
        disabledBorder: ob(border),
        errorMaxLines: 3,
        prefixIconColor: secondaryText,
        suffixIconColor: secondaryText,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: disabledBackground,
              disabledForegroundColor: disabledText,
              minimumSize: const Size.fromHeight(54),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                letterSpacing: 0.4,
              ),
            ).copyWith(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.disabled)) {
                  return disabledBackground;
                }
                if (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)) {
                  return dark ? primary : primaryHover;
                }
                return primary;
              }),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          disabledForegroundColor: disabledText,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: border, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: actionForeground,
          disabledForegroundColor: disabledText,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabledBackground;
          return states.contains(WidgetState.selected) ? primary : card;
        }),
        backgroundColor: holiday.isHoliday
            ? card
            : (dark ? const Color(0xFF30202A) : Colors.white),
        selectedColor: primary,
        surfaceTintColor: Colors.transparent,
        checkmarkColor: Colors.white,
        labelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.disabled)
                ? disabledText
                : states.contains(WidgetState.selected)
                ? Colors.white
                : fg,
            fontWeight: FontWeight.w600,
          ),
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? primary
                : (dark ? const Color(0xFF7890B1) : const Color(0xFF8192AB)),
            width: states.contains(WidgetState.selected) ? 1.6 : 1,
          ),
        ),
        secondaryLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.disabled)
                ? disabledText
                : states.contains(WidgetState.selected)
                ? Colors.white
                : fg,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: IconThemeData(color: secondaryText, size: 18),
        deleteIconColor: secondaryText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.panel),
        ),
        showCheckmark: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: holiday.isHoliday
            ? primaryContainer
            : holiday.tint.withValues(alpha: dark ? 0.15 : 1),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        height: 76,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 11.5,
            color: s.contains(WidgetState.selected)
                ? primaryForeground
                : secondaryText,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? primaryForeground
                : secondaryText,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: card,
        indicatorColor: primaryContainer,
        selectedIconTheme: IconThemeData(color: primaryForeground),
        unselectedIconTheme: IconThemeData(color: secondaryText),
        selectedLabelTextStyle: TextStyle(
          color: primaryForeground,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: secondaryText,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? Colors.white : AppColors.black,
        contentTextStyle: TextStyle(color: dark ? Colors.black : Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        constraints: const BoxConstraints(maxWidth: 640),
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.panel),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: const TextStyle(fontWeight: FontWeight.w800),
        labelColor: holiday.isHoliday
            ? primaryForeground
            : (dark ? const Color(0xFFFCA5A5) : primary),
        unselectedLabelColor: dark
            ? const Color(0xFFCBD5E1)
            : AppColors.gray600,
        indicatorColor: primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: border,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primary : null,
        ),
        checkColor: WidgetStateProperty.all(Colors.white),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primary
              : AppColors.gray400,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        thumbColor: primary,
        inactiveTrackColor: border,
        overlayColor: primary.withValues(alpha: 0.12),
        valueIndicatorColor: primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : AppColors.gray400,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 13),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: secondaryText,
        textColor: fg,
        subtitleTextStyle: TextStyle(
          color: secondaryText,
          fontSize: 13,
          height: 1.5,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          disabledBackgroundColor: disabledBackground,
          disabledForegroundColor: disabledText,
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
        ),
      ),
    );
  }
}
