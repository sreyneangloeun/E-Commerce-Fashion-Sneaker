import 'package:flutter/material.dart' as m;
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../services/settings_store.dart';
import '../utils/l10n.dart';
import '../theme/app_theme.dart';

/// Drop-in replacement for [m.Text] that translates its string into the
/// current app language. Import material with `hide Text` and this file to use it.
class Text extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextScaler? textScaler;
  final String? semanticsLabel;
  final StrutStyle? strutStyle;

  const Text(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textScaler,
    this.semanticsLabel,
    this.strutStyle,
  });

  @override
  Widget build(BuildContext context) {
    // Rebuild when the language changes.
    context.watch<SettingsStore>();
    final km = Lang.isKm;
    var st = style;
    if (st?.color case final color?) {
      st = st!.copyWith(
        color: AppColors.foreground(color, m.Theme.of(context).brightness),
      );
    }
    if (km) {
      // Khmer glyphs have tall stacked marks; give them room so they never clip.
      final h = st?.height;
      st = (st ?? const TextStyle()).copyWith(
        height: h == null ? 1.45 : (h < 1.35 ? 1.45 : h),
        letterSpacing: 0,
      );
    }
    return m.Text(
      trs(data),
      style: st,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textScaler: textScaler,
      semanticsLabel: semanticsLabel,
      strutStyle: strutStyle,
    );
  }
}
