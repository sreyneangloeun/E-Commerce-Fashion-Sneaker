import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/branding.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../services/auth_store.dart';
import '../../services/settings_store.dart';
import '../admin/admin_shell.dart';
import '../shell/customer_shell.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2200), _go);
  }

  void _go() {
    if (!mounted) return;
    final s = context.read<SettingsStore>();
    final a = context.read<AuthStore>();
    final Widget next;
    if (a.isLoggedIn) {
      next = a.current!.isAdmin ? const AdminShell() : const CustomerShell();
    } else if (!s.onboarded) {
      next = const OnboardingScreen();
    } else {
      next = const LoginScreen();
    }
    pushAndClear(context, next);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0).animate(fade),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogo.stacked(size: 260, onDark: true),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
