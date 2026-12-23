import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import 'tr_text.dart';

/// "Sign in with Google" button following Google's button layout
/// (white surface, thin border, G mark + label).
/// NOTE: the "G" is drawn in code to avoid bundling an asset; swap it for the
/// official asset from Google's branding guidelines before publishing.
class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool loading;
  final String label;
  const GoogleSignInButton({
    super.key,
    this.onPressed,
    this.loading = false,
    this.label = 'Sign in with Google',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F1F1F),
          disabledBackgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFF747775)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          minimumSize: const Size.fromHeight(52),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CustomPaint(painter: _GPainter()),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.5,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _GPainter extends CustomPainter {
  const _GPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final stroke = size.width * 0.22;
    final rect = Rect.fromCircle(center: c, radius: r - stroke / 2);
    Paint p(Color col) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    double rad(double d) => d * math.pi / 180;
    canvas.drawArc(
      rect,
      rad(-45),
      rad(90 + 0),
      false,
      p(const Color(0xFF4285F4))..strokeCap = StrokeCap.butt,
    ); // right (blue)
    canvas.drawArc(
      rect,
      rad(45),
      rad(90),
      false,
      p(const Color(0xFF34A853)),
    ); // bottom (green)
    canvas.drawArc(
      rect,
      rad(135),
      rad(70),
      false,
      p(const Color(0xFFFBBC05)),
    ); // left-lower (yellow)
    canvas.drawArc(
      rect,
      rad(205),
      rad(110),
      false,
      p(const Color(0xFFEA4335)),
    ); // top-left (red)
    final bar = Paint()..color = const Color(0xFF4285F4);
    canvas.drawRect(Rect.fromLTWH(r, r - stroke / 2, r, stroke), bar);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
