import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Text;

import 'tr_text.dart';
import '../utils/l10n.dart';

import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

bool isDarkCtx(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color cardColor(BuildContext c) =>
    isDarkCtx(c) ? AppColors.darkCard : AppColors.white;
Color borderColor(BuildContext c) => Theme.of(c).colorScheme.outline;

/// Centers content without losing the available height for scroll views.
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ResponsiveBody({super.key, required this.child, this.maxWidth = 840});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

/// Network image with shimmer-like placeholder and a branded fallback.
class AppImage extends StatefulWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? radius;
  final IconData fallbackIcon;
  const AppImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.radius,
    this.fallbackIcon = Icons.image_not_supported_outlined,
  });

  @override
  State<AppImage> createState() => _AppImageState();
}

class _AppImageState extends State<AppImage> {
  int _attempt = 0; // bumping it forces a fresh download after a failure

  @override
  Widget build(BuildContext context) {
    final dark = isDarkCtx(context);
    final base = dark ? const Color(0xFF26262A) : AppColors.gray100;
    final fallbackColor = AppColors.foreground(
      AppColors.gray600,
      Theme.of(context).brightness,
    );
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final w = widget.width, h = widget.height;
    // Decode at display size (not full size) to save memory on phones.
    final cacheW = (w != null && w.isFinite)
        ? (w * dpr).round().clamp(64, 1600)
        : 900;

    Widget fallback({bool retry = false}) => GestureDetector(
      onTap: retry ? () => setState(() => _attempt++) : null,
      child: Container(
        width: w,
        height: h,
        color: base,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              retry ? Icons.refresh_rounded : widget.fallbackIcon,
              color: fallbackColor,
              size: 26,
            ),
            if (retry && (h == null || h > 90))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Tap to retry',
                  style: TextStyle(fontSize: 11, color: fallbackColor),
                ),
              ),
          ],
        ),
      ),
    );

    final img = widget.url.isEmpty
        ? fallback()
        : CachedNetworkImage(
            key: ValueKey('${widget.url}#$_attempt'),
            imageUrl: widget.url,
            fit: widget.fit,
            width: w,
            height: h,
            memCacheWidth: cacheW,
            maxWidthDiskCache: 1200,
            fadeInDuration: const Duration(milliseconds: 220),
            progressIndicatorBuilder: (_, _, p) => Container(
              width: w,
              height: h,
              color: base,
              alignment: Alignment.center,
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: p.progress,
                  color: fallbackColor,
                ),
              ),
            ),
            errorWidget: (_, _, _) => fallback(retry: true),
          );
    return widget.radius == null
        ? img
        : ClipRRect(borderRadius: widget.radius!, child: img);
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool accent;
  const PrimaryButton(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: accent || loading
          ? ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              disabledBackgroundColor: loading ? AppColors.primary : null,
              disabledForegroundColor: loading ? Colors.white : null,
            )
          : null,
      child: child,
    );
  }
}

class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? formatters;
  final TextInputAction? action;
  final String? initialValue;
  final bool enabled;
  const AppTextField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.obscure = false,
    this.keyboard,
    this.validator,
    this.maxLines = 1,
    this.onChanged,
    this.formatters,
    this.action,
    this.initialValue,
    this.enabled = true,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hide = widget.obscure;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 2),
          child: Text(
            widget.label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
        TextFormField(
          controller: widget.controller,
          initialValue: widget.controller == null ? widget.initialValue : null,
          obscureText: _hide,
          keyboardType: widget.keyboard,
          validator: widget.validator == null
              ? null
              : (v) {
                  final r = widget.validator!(v);
                  return r == null ? null : trs(r);
                },
          maxLines: widget.obscure ? 1 : widget.maxLines,
          onChanged: widget.onChanged,
          inputFormatters: widget.formatters,
          textInputAction: widget.action,
          enabled: widget.enabled,
          decoration: InputDecoration(
            hintText: widget.hint == null ? null : trs(widget.hint!),
            prefixIcon: widget.icon == null
                ? null
                : Icon(widget.icon, size: 20),
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: trs(_hide ? 'Show password' : 'Hide password'),
                    icon: Icon(
                      _hide
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.gray400,
                    ),
                    onPressed: () => setState(() => _hide = !_hide),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xl,
      AppSpacing.lg,
      AppSpacing.md,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              action!,
              style: TextStyle(
                color: AppColors.foreground(
                  AppColors.primary,
                  Theme.of(context).brightness,
                ),
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
      ],
    ),
  );
}

class Price extends StatelessWidget {
  final double price;
  final double? original;
  final double size;
  const Price(this.price, {super.key, this.original, this.size = 15});
  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      Text(
        money(price),
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w800,
          color: AppColors.foreground(
            AppColors.primary,
            Theme.of(context).brightness,
          ),
        ),
      ),
      if (original != null && original! > price)
        Text(
          money(original!),
          style: TextStyle(
            fontSize: size - 2.5,
            color: Theme.of(context).textTheme.bodySmall?.color,
            decoration: TextDecoration.lineThrough,
          ),
        ),
    ],
  );
}

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  final bool showValue;
  final int? count;
  const RatingStars(
    this.rating, {
    super.key,
    this.size = 14,
    this.showValue = true,
    this.count,
  });
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          rating >= i
              ? Icons.star_rounded
              : (rating >= i - 0.5
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded),
          size: size,
          color: AppColors.foreground(
            AppColors.warning,
            Theme.of(context).brightness,
          ),
        ),
      if (showValue) ...[
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(fontSize: size - 1, fontWeight: FontWeight.w700),
        ),
      ],
      if (count != null)
        Text(
          ' ($count)',
          style: TextStyle(
            fontSize: size - 2,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
    ],
  );
}

class QtyStepper extends StatelessWidget {
  final int qty;
  final ValueChanged<int> onChanged;
  final bool compact;
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onChanged,
    this.compact = false,
  });
  @override
  Widget build(BuildContext context) {
    Widget btn(IconData i, VoidCallback f) => IconButton(
      tooltip: trs(
        i == Icons.remove ? 'Decrease quantity' : 'Increase quantity',
      ),
      onPressed: f,
      constraints: BoxConstraints.tightFor(
        width: compact ? 40 : 48,
        height: 48,
      ),
      padding: EdgeInsets.zero,
      icon: Icon(i, size: 18),
    );
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor(context)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove, () => onChanged(qty - 1)),
          SizedBox(
            width: compact ? 26 : 34,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          btn(Icons.add, () => onChanged(qty + 1)),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? action;
  final VoidCallback? onAction;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.onAction,
  });
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: isDarkCtx(context)
                  ? const Color(0xFF491B22)
                  : AppColors.orangeSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 40,
              color: AppColors.foreground(
                AppColors.primary,
                Theme.of(context).brightness,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (action != null) ...[
            const SizedBox(height: 22),
            SizedBox(
              width: 220,
              child: PrimaryButton(action!, onPressed: onAction),
            ),
          ],
        ],
      ),
    ),
  );
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip(this.label, this.color, {super.key});
  @override
  Widget build(BuildContext context) {
    final foreground = AppColors.foreground(
      color,
      Theme.of(context).brightness,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: isDarkCtx(context) ? 0.12 : 0.08),
        border: Border.all(color: foreground.withValues(alpha: 0.24)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const Pill(
    this.text, {
    super.key,
    this.bg = AppColors.orange,
    this.fg = Colors.white,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: fg,
        fontSize: 10.5,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.5,
      ),
    ),
  );
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const SummaryRow(
    this.label,
    this.value, {
    super.key,
    this.bold = false,
    this.color,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
              color: bold
                  ? null
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: bold ? 18 : 14,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              color: color == null
                  ? null
                  : AppColors.foreground(color!, Theme.of(context).brightness),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Selectable list tile used for radio-style choices (delivery, payment...).
class ChoiceTile extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailing;
  const ChoiceTile({
    super.key,
    required this.selected,
    required this.onTap,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });
  @override
  Widget build(BuildContext context) {
    final selectedAccent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    final iconColor = selected
        ? selectedAccent
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected
              ? (isDarkCtx(context)
                    ? const Color(0xFF491B22)
                    : AppColors.orangeSoft)
              : cardColor(context),
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(
            color: selected ? selectedAccent : borderColor(context),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected
                    ? selectedAccent.withValues(alpha: 0.12)
                    : Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 21),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            const SizedBox(width: 8),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected
                  ? selectedAccent
                  : Theme.of(context).iconTheme.color,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: cardColor(context),
    elevation: isDarkCtx(context) ? 0 : 1.5,
    shadowColor: AppColors.black.withValues(alpha: 0.07),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: BorderSide(color: borderColor(context)),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? color;
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.color,
  });
  @override
  Widget build(BuildContext context) {
    final foreground = color == null
        ? null
        : AppColors.foreground(color!, Theme.of(context).brightness);
    final iconForeground =
        foreground ??
        AppColors.foreground(AppColors.primary, Theme.of(context).brightness);
    final tint = iconForeground.withValues(
      alpha: isDarkCtx(context) ? 0.16 : 0.08,
    );
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(icon, size: 21, color: iconForeground),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w700, color: foreground),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing:
          trailing ??
          (onTap == null
              ? null
              : Icon(
                  Icons.chevron_right_rounded,
                  color: Theme.of(context).iconTheme.color,
                )),
    );
  }
}

class AvatarCircle extends StatelessWidget {
  final String initials;
  final double size;
  final String? photoUrl;
  const AvatarCircle(this.initials, {super.key, this.size = 44, this.photoUrl});
  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );
    if (photoUrl == null || photoUrl!.isEmpty) return fallback;
    final data = Uri.tryParse(photoUrl!)?.data;
    if (data != null) {
      try {
        return ClipOval(
          child: Image.memory(
            data.contentAsBytes(),
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => fallback,
          ),
        );
      } catch (_) {
        return fallback;
      }
    }
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: photoUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  final int count;
  final Widget child;
  const CountBadge({super.key, required this.count, required this.child});
  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: count > 0,
    label: Text(count > 99 ? '99+' : '$count'),
    backgroundColor: AppColors.orange,
    textColor: Colors.white,
    child: child,
  );
}
