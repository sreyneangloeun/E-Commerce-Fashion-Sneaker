import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../core/widgets/google_button.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = theme.colorScheme.outline;
    final errorColor = AppColors.foreground(AppColors.danger, theme.brightness);
    final demoButtons = [
      OutlinedButton.icon(
        onPressed: () => _fill('customer@demo.com', 'Customer123'),
        icon: const Icon(Icons.person_outline, size: 17),
        label: const Text('Customer'),
      ),
      OutlinedButton.icon(
        onPressed: () => _fill('admin@demo.com', 'Admin123'),
        icon: const Icon(Icons.admin_panel_settings_outlined, size: 17),
        label: const Text('Admin'),
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: ResponsiveBody(
        maxWidth: 560,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // APP LOGO
                      Center(
                        child: SizedBox(
                          width: 112,
                          height: 112,
                          child: Image.asset(
                            'assets/brand/E-Commerce Fashion Sneaker logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.image_not_supported_outlined,
                                size: 48,
                                color: theme.colorScheme.error,
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // TITLE
                      Text(
                        'Welcome Back',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Sign in to continue shopping with us.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                      ),

                      const SizedBox(height: 30),

                      // EMAIL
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

                      const SizedBox(height: 17),

                      // PASSWORD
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

                      // FORGOT PASSWORD
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            push(context, const ForgotPasswordScreen());
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 8,
                            ),
                            foregroundColor: AppColors.foreground(
                              AppColors.primary,
                              theme.brightness,
                            ),
                          ),
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),

                      // ERROR
                      if (_error != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: errorColor.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: errorColor,
                                size: 19,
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

                      // LOGIN BUTTON
                      PrimaryButton(
                        'Sign in',
                        loading: _loading,
                        onPressed: _submit,
                      ),

                      const SizedBox(height: 22),

                      // DIVIDER
                      Row(
                        children: [
                          Expanded(child: Divider(color: border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'OR',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: border)),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // GOOGLE
                      GoogleSignInButton(
                        loading: _googleLoading,
                        onPressed: _google,
                      ),

                      const SizedBox(height: 22),

                      // REGISTER
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: theme.textTheme.bodySmall,
                          ),
                          TextButton(
                            onPressed: () {
                              push(context, const RegisterScreen());
                            },
                            child: Text(
                              'Create Account',
                              style: TextStyle(
                                color: AppColors.foreground(
                                  AppColors.primary,
                                  theme.brightness,
                                ),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // DEMO ACCOUNTS
                      AppCard(
                        child: Column(
                          children: [
                            Text(
                              'Quick Demo Access',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final stacked =
                                    constraints.maxWidth < 360 ||
                                    MediaQuery.textScalerOf(context).scale(1) >
                                        1.15;
                                return stacked
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          demoButtons[0],
                                          const SizedBox(height: 8),
                                          demoButtons[1],
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Expanded(child: demoButtons[0]),
                                          const SizedBox(width: 10),
                                          Expanded(child: demoButtons[1]),
                                        ],
                                      );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
