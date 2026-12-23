import 'package:flutter/material.dart' hide Text;

import 'widgets/tr_text.dart';
import '../core/theme/app_theme.dart';

/// Single source of truth for the brand. Change the name, tagline or any
/// asset path here and the whole app (and the invoice PDF) follows.
/// The original supplied artwork is shared by the UI and PDF documents.
class Brand {
  Brand._();

  static const name = 'E-Commerce';
  static const tagline = 'Fashion & Sneaker';
  static const fullName = 'E-Commerce Fashion & Sneaker';

  static const _dir = 'assets/brand/';
  static const logo = '${_dir}E-Commerce Fashion Sneaker logo.png';
  static const symbolOnDark = '${_dir}ecommerce_symbol.png';
  static const symbolOnLight = symbolOnDark;
  static const lockupOnDark = '${_dir}ecommerce_lockup_white.png';
  static const lockupOnLight = '${_dir}ecommerce_lockup_light.png';
  static const stackedOnDark =
      '${_dir}E-Commerce Fashion Sneaker logo white text.png';
  static const stackedOnLight = logo;
  static const monoBlack = '${_dir}ecommerce_symbol_black.png';
  static const monoWhite = '${_dir}ecommerce_symbol_white.png';
}

/// Logo widget. Never stretches: only one of width/height drives the size.
class BrandLogo extends StatelessWidget {
  final String _light, _dark;
  final double? width, height;
  final bool? onDark; // null = follow the current theme

  const BrandLogo._(
    this._light,
    this._dark, {
    this.width,
    this.height,
    this.onDark,
    super.key,
  });

  /// Square app symbol.
  const BrandLogo.symbol({Key? key, double size = 48, bool? onDark})
    : this._(
        Brand.symbolOnLight,
        Brand.symbolOnDark,
        width: size,
        height: size,
        onDark: onDark,
        key: key,
      );

  /// Horizontal logo lockup sized to fit a header.
  const BrandLogo.lockup({Key? key, double height = 44, bool? onDark})
    : this._(
        Brand.lockupOnLight,
        Brand.lockupOnDark,
        height: height,
        onDark: onDark,
        key: key,
      );

  /// Symbol above the name (splash screens).
  const BrandLogo.stacked({Key? key, double size = 200, bool? onDark})
    : this._(
        Brand.stackedOnLight,
        Brand.stackedOnDark,
        width: size,
        height: size,
        onDark: onDark,
        key: key,
      );

  /// Compact logo; retains the original artwork and colors.
  const BrandLogo.mono({Key? key, double size = 32, bool? onDark})
    : this._(
        Brand.monoBlack,
        Brand.monoWhite,
        width: size,
        height: size,
        onDark: onDark,
        key: key,
      );

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      dark ? _dark : _light,
      width: width,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: Brand.fullName,
      errorBuilder: (context, _, _) => SizedBox(
        width: width,
        height: height,
        child: Icon(
          Icons.storefront_rounded,
          color: AppColors.foreground(
            AppColors.primary,
            Theme.of(context).brightness,
          ),
        ),
      ),
    );
  }
}

/// Branded loading indicator: the logo with a spinning ring.
class BrandLoader extends StatelessWidget {
  final double size;
  final bool? onDark;
  final String? label;
  const BrandLoader({super.key, this.size = 56, this.onDark, this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size + 24,
          height: size + 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size + 24,
                height: size + 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.foreground(
                    AppColors.primary,
                    Theme.of(context).brightness,
                  ),
                ),
              ),
              BrandLogo.symbol(size: size, onDark: onDark),
            ],
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 14),
          Text(label!, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }
}
