import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'holiday_theme.dart';

/// Draws the theme's moving decorations on top of [child].
/// It never blocks taps, and stays off if the phone disables animations.
class HolidayEffect extends StatefulWidget {
  final HolidayTheme theme;
  final Widget child;
  final int count;

  const HolidayEffect({
    super.key,
    required this.theme,
    required this.child,
    this.count = 24,
  });

  @override
  State<HolidayEffect> createState() => _HolidayEffectState();
}

class _HolidayEffectState extends State<HolidayEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(HolidayEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  bool get _enabled =>
      widget.theme.effect != ThemeEffect.none &&
          !MediaQuery.disableAnimationsOf(context);

  // Runs the animation only when there is something to show.
  void _sync() {
    if (!_enabled) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_enabled)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _EffectPainter(
                    animation: _controller,
                    effect: widget.theme.effect,
                    colors: widget.theme.particles,
                    emojis: widget.theme.emojis,
                    // Emoji are bigger than dots, so show fewer of them.
                    count: widget.theme.emojis.isEmpty
                        ? widget.count
                        : math.min(widget.count, 14),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EffectPainter extends CustomPainter {
  final Animation<double> animation;
  final ThemeEffect effect;
  final List<Color> colors;
  final List<String> emojis;
  final int count;

  // Each emoji and size is laid out once, then reused on every frame.
  static final Map<String, TextPainter> _cache = {};

  _EffectPainter({
    required this.animation,
    required this.effect,
    required this.colors,
    required this.emojis,
    required this.count,
  }) : super(repaint: animation);

  TextPainter _emoji(String emoji, int size) => _cache.putIfAbsent(
    '$emoji$size',
        () => TextPainter(
      text: TextSpan(
        text: emoji,
        style: TextStyle(fontSize: size.toDouble()),
      ),
      textDirection: TextDirection.ltr,
    )..layout(),
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty) return;

    // A fixed seed keeps every particle in its own lane.
    final random = math.Random(7);
    final t = animation.value;
    final rising = effect == ThemeEffect.bubbles || effect == ThemeEffect.hearts;

    canvas.clipRect(Offset.zero & size);

    for (var i = 0; i < count; i++) {
      final startX = random.nextDouble();
      final startY = random.nextDouble();
      final radius = 2.0 + random.nextDouble() * 4;
      // Whole numbers make the loop repeat without a jump.
      final speed = 1 + random.nextInt(2);
      final phase = random.nextDouble() * math.pi * 2;

      var y = (startY + t * speed) % 1.0;
      if (rising) y = 1.0 - y;

      final sway = math.sin(t * math.pi * 2 * speed + phase) * 14;
      final center = Offset(startX * size.width + sway, y * size.height);
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 0.75);
      final angle = t * math.pi * 2 * speed + phase;

      if (emojis.isNotEmpty) {
        final picture = _emoji(
          emojis[i % emojis.length],
          (10 + radius * 2).round(),
        );
        // Stars stay in place and pulse; everything else drifts and rocks.
        final twinkle = effect == ThemeEffect.sparkle;
        final spot = twinkle
            ? Offset(startX * size.width, startY * size.height)
            : center;
        final scale = twinkle
            ? 0.7 + 0.3 * math.sin(t * math.pi * 8 + phase)
            : 1.0;

        canvas.save();
        canvas.translate(spot.dx, spot.dy);
        canvas.rotate(math.sin(angle * 2) * 0.3);
        canvas.scale(scale);
        picture.paint(
          canvas,
          Offset(-picture.width / 2, -picture.height / 2),
        );
        canvas.restore();
        continue;
      }

      switch (effect) {
        case ThemeEffect.snow:
          canvas.drawCircle(center, radius * 0.8, paint);
        case ThemeEffect.petals:
          canvas.save();
          canvas.translate(center.dx, center.dy);
          canvas.rotate(angle);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: radius * 2.6,
              height: radius * 1.3,
            ),
            paint,
          );
          canvas.restore();
        case ThemeEffect.bubbles:
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4;
          canvas.drawCircle(center, radius * 1.3, paint);
        case ThemeEffect.sparkle:
        // Stars stay in place and twinkle.
          final glow = (math.sin(t * math.pi * 8 + phase) + 1) / 2;
          final r = radius * (0.5 + glow);
          final spot = Offset(startX * size.width, startY * size.height);
          final star = Path()
            ..moveTo(spot.dx, spot.dy - r * 1.8)
            ..quadraticBezierTo(spot.dx, spot.dy, spot.dx + r * 1.8, spot.dy)
            ..quadraticBezierTo(spot.dx, spot.dy, spot.dx, spot.dy + r * 1.8)
            ..quadraticBezierTo(spot.dx, spot.dy, spot.dx - r * 1.8, spot.dy)
            ..quadraticBezierTo(spot.dx, spot.dy, spot.dx, spot.dy - r * 1.8);
          canvas.drawPath(star, paint);
        case ThemeEffect.hearts:
          final x = center.dx;
          final cy = center.dy;
          final s = radius * 1.5;
          final heart = Path()
            ..moveTo(x, cy + s)
            ..cubicTo(x - s * 1.8, cy - s * 0.2, x - s * 0.7, cy - s * 1.4, x,
                cy - s * 0.4)
            ..cubicTo(x + s * 0.7, cy - s * 1.4, x + s * 1.8, cy - s * 0.2, x,
                cy + s);
          canvas.drawPath(heart, paint);
        case ThemeEffect.confetti:
          canvas.save();
          canvas.translate(center.dx, center.dy);
          canvas.rotate(angle * 2);
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: radius * 2,
              height: radius,
            ),
            paint,
          );
          canvas.restore();
        case ThemeEffect.none:
          break;
      }
    }
  }

  @override
  bool shouldRepaint(_EffectPainter old) =>
      old.effect != effect ||
          old.count != count ||
          old.colors != colors ||
          old.emojis != emojis;
}