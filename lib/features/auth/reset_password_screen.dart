
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/auth_store.dart';
import 'login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();

  @override
  void dispose() {
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;

    context.read<AuthStore>().resetPassword(widget.email, _pw.text);
    snack(context, 'Password updated. Please sign in.');
    pushAndClear(context, const LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ResponsiveBody(
        maxWidth: 560,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New password',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose a strong password for ${widget.email}.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 28),
                  AppTextField(
                    controller: _pw,
                    label: 'New password',
                    hint: 'e.g. Fashion123',
                    icon: Icons.lock_outline_rounded,
                    obscure: true,
                    validator: (v) {
                      final s = v ?? '';
                      if (s.length < 8) return 'At least 8 characters';
                      if (!RegExp(r'[A-Za-z]').hasMatch(s) ||
                          !RegExp(r'\d').hasMatch(s)) {
                        return 'Use letters and numbers';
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
                    validator: (v) =>
                    v != _pw.text ? 'Passwords do not match' : null,
                  ),
                  const SizedBox(height: 26),
                  PrimaryButton('Update password', onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
