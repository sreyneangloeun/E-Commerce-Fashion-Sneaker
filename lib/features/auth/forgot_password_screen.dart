
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/widgets/tr_text.dart';
import '../../core/utils/format.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/auth_store.dart';
import 'otp_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;

    if (!context.read<AuthStore>().emailExists(_email.text)) {
      snack(context, 'No account found with that email.', error: true);
      return;
    }

    push(
      context,
      OtpScreen(purpose: OtpPurpose.reset, email: _email.text.trim()),
    );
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
                    'Forgot password?',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Enter your email and we'll send a 6-digit verification code.",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 30),
                  AppTextField(
                    controller: _email,
                    label: 'Email',
                    hint: 'e.g. sreyneang@gmail.com',
                    icon: Icons.mail_outline_rounded,
                    keyboard: TextInputType.emailAddress,
                    validator: (v) => !isEmail(v ?? '')
                        ? 'Enter a valid email address'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton('Send code', onPressed: _submit),
                ],

              ),
            ),
          ),
        ),
      ),
    );
  }
}
