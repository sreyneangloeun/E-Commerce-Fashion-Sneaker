
import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';
import '../../core/branding.dart';
import '../../core/theme/app_theme.dart';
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
    final foreground = theme.colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ResponsiveBody(
        maxWidth: 480,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: BrandLogo.stacked(size: 76),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    'Create account',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Join us and discover your style.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 26),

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

                  const SizedBox(height: 16),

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

                  const SizedBox(height: 16),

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

                  const SizedBox(height: 16),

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

                  const SizedBox(height: 16),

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

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _termsError
                            ? AppColors.danger
                            : theme.dividerColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _terms,
                          activeColor: AppColors.orange,
                          onChanged: (value) {
                            setState(() {
                              _terms = value ?? false;
                              _termsError = false;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            'I agree to the Terms & Privacy Policy.',
                            style: TextStyle(
                              fontSize: 12,
                              color: foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_termsError)
                    const Padding(
                      padding: EdgeInsets.only(top: 6, left: 8),
                      child: Text(
                        'Please accept the terms to continue.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.danger,
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      'Create Account',
                      onPressed: _submit,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Center(
                    child: Text(
                      'Your style. Your choice.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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
