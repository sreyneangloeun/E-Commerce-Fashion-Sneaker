import 'package:flutter/material.dart' hide Text;

import '../theme/app_theme.dart';
import '../widgets/tr_text.dart';

Future<T?> push<T>(BuildContext c, Widget page) =>
    Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => page));

Future<T?> pushReplace<T>(BuildContext c, Widget page) =>
    Navigator.of(c)
        .pushReplacement<T, void>(MaterialPageRoute(builder: (_) => page));

/// Clears the whole stack and shows [page].
void pushAndClear(BuildContext c, Widget page) {
  Navigator.of(c).pushAndRemoveUntil(
    PageRouteBuilder(
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ),
    (_) => false,
  );
}

void snack(BuildContext c, String msg, {bool error = false}) {
  final m = ScaffoldMessenger.of(c);
  final dark = Theme.of(c).brightness == Brightness.dark;
  final iconColor = dark
      ? (error ? AppColors.danger : AppColors.success)
      : (error ? const Color(0xFFFF7A7A) : const Color(0xFF3DDC97));
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            error
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            size: 20,
            color: iconColor,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(msg)),
        ],
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}

Future<bool> confirm(
  BuildContext c,
  String title,
  String message, {
  String action = 'Confirm',
  bool danger = false,
}) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).colorScheme.onSurfaceVariant,
          ),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
            foregroundColor: danger
                ? AppColors.foreground(
                    AppColors.danger,
                    Theme.of(ctx).brightness,
                  )
                : null,
          ),
          child: Text(action),
        ),
      ],
    ),
  );
  return r ?? false;
}
