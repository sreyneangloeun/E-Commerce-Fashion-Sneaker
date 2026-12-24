import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/holiday_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();

  bool _terms = false;
  bool _termsError = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  void _submit() {
    final valid = _form.currentState!.validate();

    setState(() {
      _termsError = !_terms;
    });

    if (!valid || !_terms) return;

    push(
      context,
      OtpScreen(
        purpose: OtpPurpose.register,
        email: _email.text.trim(),
        registration: (
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        password: _pw.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final foreground = theme.colorScheme.onSurface;
    final accent = AppColors.foreground(AppColors.primary, theme.brightness);
    final holiday = HolidayTheme.current();

    // Shorter phones get tighter spacing so the form fits on one screen.
    final compact = MediaQuery.sizeOf(context).height < 760;
    final gap = compact ? 6.0 : 10.0;

    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    final fieldTheme = theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: compact ? 10 : 13,
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF252B36) : const Color(0xFFF6F7F9),
        border: outline(Colors.transparent),
        enabledBorder: outline(Colors.transparent),
        focusedBorder: outline(AppColors.primary, 1.5),
      ),
    );

    return Scaffold(
      backgroundColor: isDark ? theme.scaffoldBackgroundColor : Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [
              isDark ? holiday.darkTint : holiday.tint,
              isDark ? theme.scaffoldBackgroundColor : Colors.white,
            ],
          ),
        ),
        child: ResponsiveBody(
          maxWidth: 480,
          child: SafeArea(
            // Scrolls only if needed, for example when the keyboard is open.
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 8),
              child: Theme(
                data: fieldTheme,
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const BackButton(),
                          const Spacer(),
                          for (final (icon, color)
                          in holiday.decorations.take(3)) ...[
                            Icon(icon, size: 20, color: color),
                            const SizedBox(width: 8),
                          ],
                          const BrandLogo.symbol(size: 44),
                        ],
                      ),

                      Text(
                        'Create account',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: holiday.isHoliday
                              ? AppColors.foreground(
                            holiday.accent,
                            theme.brightness,
                          )
                              : foreground,
                          fontFamily: holiday.isHoliday ? 'serif' : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        holiday.subtitle ?? 'Join us and discover your style.',
                        style: theme.textTheme.bodySmall,
                      ),
                      SizedBox(height: gap + 4),

                      AppTextField(
                        controller: _name,
                        label: 'Full name',
                        hint: 'Enter your full name',
                        icon: Icons.person_outline_rounded,
                        keyboard: TextInputType.name,
                        action: TextInputAction.next,
                        validator: (value) =>
                        (value ?? '').trim().length < 2
                            ? 'Enter your full name'
                            : null,
                      ),

                      SizedBox(height: gap),

                      AppTextField(
                        controller: _email,
                        label: 'Email address',
                        hint: 'Enter your email',
                        icon: Icons.mail_outline_rounded,
                        keyboard: TextInputType.emailAddress,
                        action: TextInputAction.next,
                        validator: (value) =>
                        !isEmail(value ?? '')
                            ? 'Enter a valid email'
                            : null,
                      ),

                      SizedBox(height: gap),

                      AppTextField(
                        controller: _phone,
                        label: 'Phone number',
                        hint: 'Enter your phone number',
                        icon: Icons.phone_outlined,
                        keyboard: TextInputType.phone,
                        action: TextInputAction.next,
                        validator: (value) =>
                        RegExp(r'^[+\d][\d\s-]{7,}$')
                            .hasMatch((value ?? '').trim())
                            ? null
                            : 'Enter a valid phone number',
                      ),

                      SizedBox(height: gap),

                      AppTextField(
                        controller: _pw,
                        label: 'Password',
                        hint: 'At least 8 characters',
                        icon: Icons.lock_outline_rounded,
                        obscure: true,
                        action: TextInputAction.next,
                        validator: (value) {
                          final password = value ?? '';

                          if (password.length < 8) {
                            return 'Minimum 8 characters required';
                          }

                          if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
                              !RegExp(r'\d').hasMatch(password)) {
                            return 'Include letters and numbers';
                          }

                          return null;
                        },
                      ),

                      SizedBox(height: gap),

                      AppTextField(
                        controller: _pw2,
                        label: 'Confirm password',
                        hint: 'Re-enter your password',
                        icon: Icons.lock_outline_rounded,
                        obscure: true,
                        validator: (value) =>
                        value != _pw.text
                            ? 'Passwords do not match'
                            : null,
                      ),

                      SizedBox(height: gap),

                      Row(
                        children: [
                          Checkbox(
                            value: _terms,
                            activeColor: AppColors.primary,
                            isError: _termsError,
                            visualDensity: VisualDensity.compact,
                            onChanged: (value) {
                              setState(() {
                                _terms = value ?? false;
                                _termsError = false;
                              });
                            },
                          ),
                          Expanded(
                            child: Text(
                              _termsError
                                  ? 'Please accept the terms to continue.'
                                  : 'I agree to the Terms & Privacy Policy.',
                              style: TextStyle(
                                fontSize: 12,
                                color: _termsError
                                    ? AppColors.danger
                                    : foreground,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: gap),

                      SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          'Create Account',
                          accent: true,
                          onPressed: _submit,
                        ),
                      ),

                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(foregroundColor: accent),
                          child: const Text(
                            'Already have an account? Sign in',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }
}