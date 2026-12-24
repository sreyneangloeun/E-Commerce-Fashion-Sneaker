import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/holiday_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/google_auth_service.dart';
import '../../services/auth_store.dart';

import '../admin/admin_shell.dart';
import '../shell/customer_shell.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // The holiday look follows the date. See holiday_theme.dart.
  HolidayTheme get _holiday => HolidayTheme.current();

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pw = TextEditingController();

  bool _loading = false;
  bool _googleLoading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);

    if (!_form.currentState!.validate()) return;

    setState(() => _loading = true);

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    final auth = context.read<AuthStore>();
    final err = auth.login(_email.text, _pw.text);

    if (err != null) {
      setState(() {
        _loading = false;
        _error = err;
      });
      return;
    }

    pushAndClear(
      context,
      auth.current!.isAdmin ? const AdminShell() : const CustomerShell(),
    );
  }

  Future<void> _google() async {
    setState(() {
      _error = null;
      _googleLoading = true;
    });

    final r = await GoogleAuthService.signIn();

    if (!mounted) return;

    setState(() => _googleLoading = false);

    switch (r.outcome) {
      case GoogleAuthOutcome.notConfigured:
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Google Sign-In not configured'),
            content: const SingleChildScrollView(
              child: Text(
                'The Google integration is built in, but this build has no Google client ID.\n\n'
                '1. Google Cloud Console → APIs & Services → Credentials.\n'
                '2. Create an Android OAuth client using your package name and SHA-1.\n'
                '3. Create a Web application OAuth client.\n'
                '4. Rebuild with:\n'
                '--dart-define=GOOGLE_SERVER_CLIENT_ID=<web client id>\n\n'
                'See GOOGLE_SIGNIN_SETUP.md.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );

      case GoogleAuthOutcome.cancelled:
        snack(context, 'Google sign-in cancelled');

      case GoogleAuthOutcome.failed:
        setState(() {
          _error = r.message ?? 'Google sign-in failed.';
        });

      case GoogleAuthOutcome.success:
        var created = false;

        final err = context.read<AuthStore>().loginWithGoogle(
          r,
          onDone: (c) => created = c,
        );

        if (err != null) {
          setState(() => _error = err);
          return;
        }

        snack(
          context,
          created ? 'Account created with Google' : 'Welcome back!',
        );

        pushAndClear(context, const CustomerShell());
    }
  }

  void _fill(String email, String password) {
    _email.text = email;
    _pw.text = password;
    setState(() => _error = null);
  }

  // Facebook and Apple sign-in are not connected yet.
  void _notReady(String provider) {
    snack(context, '$provider sign-in is not set up yet');
  }

  Widget _socialButton({
    required String label,
    required Widget icon,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: const Size(56, 56),
        backgroundColor: cardColor(context),
        side: BorderSide(color: borderColor(context)),
        shape: const CircleBorder(),
      ),
      icon: icon,
    );
  }

  Widget _demoLink(String label, String email, String password) {
    return TextButton(
      onPressed: () => _fill(email, password),
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(48, 36),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }

  // One decoration placed in the header. It never blocks taps.
  Widget _ornament(
    IconData icon,
    Color color,
    double size, {
    double? left,
    double? right,
    required double top,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Icon(icon, size: size, color: color),
        ),
      ),
    );
  }

  Widget _header(bool compact) {
    final logoSize = compact ? 70.0 : 92.0;

    final theme = Theme.of(context);

    final content = SizedBox(
      width: double.infinity,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            compact ? 12 : 24,
            24,
            compact ? 16 : 28,
          ),
          child: Column(
            children: [
              Container(
                width: logoSize,
                height: logoSize,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/brand/E-Commerce Fashion Sneaker logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.shopping_bag_outlined,
                    size: 34,
                    color: AppColors.primary,
                  ),
                ),
              ),
              SizedBox(height: compact ? 8 : 14),
              Text(
                _holiday.title ?? 'Welcome Back',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _holiday.isHoliday
                      ? AppColors.foreground(_holiday.accent, theme.brightness)
                      : theme.colorScheme.onSurface,
                  fontFamily: _holiday.isHoliday ? 'serif' : null,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _holiday.subtitle ?? 'Sign in to continue shopping with us.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!_holiday.isHoliday) return content;

    final d = _holiday.decorations;

    return Stack(
      children: [
        content,
        _ornament(d[0].$1, d[0].$2, 22, left: 30, top: 46),
        _ornament(d[0].$1, d[0].$2, 14, left: 82, top: 96),
        _ornament(d[0].$1, d[0].$2, 18, right: 40, top: 52),
        _ornament(d[1].$1, d[1].$2, 20, right: 86, top: 96),
        _ornament(d[1].$1, d[1].$2, 12, left: 64, top: 150),
        _ornament(d[2].$1, d[2].$2, 34, left: 22, top: 122),
        _ornament(d[3].$1, d[3].$2, 28, right: 26, top: 128),
        _ornament(d[0].$1, d[0].$2, 12, right: 70, top: 170),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final errorColor = AppColors.foreground(AppColors.danger, theme.brightness);
    final accent = AppColors.foreground(AppColors.primary, theme.brightness);
    final muted = theme.colorScheme.onSurfaceVariant;

    // Shorter phones get a smaller header and tighter spacing.
    final compact = MediaQuery.sizeOf(context).height < 760;
    final gap = compact ? 10.0 : 16.0;

    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    final fieldTheme = theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: isDark ? const Color(0xFF252B36) : const Color(0xFFF6F7F9),
        border: outline(Colors.transparent),
        enabledBorder: outline(Colors.transparent),
        focusedBorder: outline(AppColors.primary, 1.5),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Status bar icons that stay readable on the soft red background.
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? theme.scaffoldBackgroundColor : Colors.white,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [
                isDark ? _holiday.darkTint : _holiday.tint,
                isDark ? theme.scaffoldBackgroundColor : Colors.white,
              ],
            ),
          ),
          child: ResponsiveBody(
            maxWidth: 560,
            // Scrolls only if needed, for example when the keyboard is open.
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _header(compact),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, gap + 4, 24, 8),
                      child: Theme(
                        data: fieldTheme,
                        child: Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppTextField(
                                controller: _email,
                                label: 'Email Address',
                                hint: 'Enter your email',
                                icon: Icons.mail_outline_rounded,
                                keyboard: TextInputType.emailAddress,
                                action: TextInputAction.next,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Email is required';
                                  }
                                  if (!isEmail(v)) {
                                    return 'Enter a valid email address';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: compact ? 10 : 14),
                              AppTextField(
                                controller: _pw,
                                label: 'Password',
                                hint: 'Enter your password',
                                icon: Icons.lock_outline_rounded,
                                obscure: true,
                                action: TextInputAction.done,
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Password is required';
                                  }
                                  if (v.length < 6) {
                                    return 'At least 6 characters';
                                  }
                                  return null;
                                },
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => push(
                                    context,
                                    const ForgotPasswordScreen(),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: accent,
                                  ),
                                  child: const Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              if (_error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.error_outline,
                                        color: errorColor,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _error!,
                                          style: TextStyle(
                                            color: errorColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              PrimaryButton(
                                'Sign in',
                                accent: true,
                                loading: _loading,
                                onPressed: _submit,
                              ),
                              SizedBox(height: gap),
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(color: borderColor(context)),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'Or continue with',
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(color: borderColor(context)),
                                  ),
                                ],
                              ),
                              SizedBox(height: gap),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _socialButton(
                                    label: 'Google',
                                    onPressed: _googleLoading ? null : _google,
                                    icon: _googleLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text(
                                            'G',
                                            style: TextStyle(
                                              color: Color(0xFF4285F4),
                                              fontSize: 24,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 18),
                                  _socialButton(
                                    label: 'Facebook',
                                    onPressed: () => _notReady('Facebook'),
                                    icon: const Icon(
                                      Icons.facebook,
                                      color: Color(0xFF1877F2),
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  _socialButton(
                                    label: 'Apple',
                                    onPressed: () => _notReady('Apple'),
                                    icon: Icon(
                                      Icons.apple,
                                      color: theme.colorScheme.onSurface,
                                      size: 28,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: compact ? 4 : 10),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    "Don't have an account?",
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        push(context, const RegisterScreen()),
                                    child: Text(
                                      'Create Account',
                                      style: TextStyle(
                                        color: accent,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Small demo shortcuts. Remove before release.
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Demo:',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  _demoLink(
                                    'Customer',
                                    'customer@demo.com',
                                    'Customer123',
                                  ),
                                  _demoLink(
                                    'Admin',
                                    'admin@demo.com',
                                    'Admin123',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
