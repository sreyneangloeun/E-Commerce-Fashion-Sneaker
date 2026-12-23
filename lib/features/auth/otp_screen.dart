import 'dart:async';

import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../services/auth_store.dart';
import '../shell/customer_shell.dart';
import 'login_screen.dart';
import 'reset_password_screen.dart';

enum OtpPurpose { register, reset }

typedef Registration = ({String name, String phone, String password});

class OtpScreen extends StatefulWidget {
  final OtpPurpose purpose;
  final String email;
  final Registration? registration;
  const OtpScreen({
    super.key,
    required this.purpose,
    required this.email,
    this.registration,
  });
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _left = 30;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _left = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_ctrl.text.length < 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    if (_ctrl.text != AuthStore.demoOtp) {
      setState(() {
        _busy = false;
        _error = 'Incorrect code. Please try again.';
      });
      return;
    }
    final auth = context.read<AuthStore>();
    if (widget.purpose == OtpPurpose.register) {
      final r = widget.registration!;
      final err = auth.register(r.name, widget.email, r.phone, r.password);
      if (err != null) {
        setState(() {
          _busy = false;
          _error = err;
        });
        return;
      }
      pushAndClear(context, const CustomerShell());
    } else {
      pushReplace(context, ResetPasswordScreen(email: widget.email));
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    final errorAccent = AppColors.foreground(
      AppColors.danger,
      Theme.of(context).brightness,
    );
    return Scaffold(
      appBar: AppBar(),
      body: ResponsiveBody(
        maxWidth: 560,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verify your email',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'We sent a 6-digit code to ${widget.email}.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDarkCtx(context)
                        ? const Color(0xFF491B22)
                        : AppColors.orangeSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: accent),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Demo mode: use code ${AuthStore.demoOtp}',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: () => _focus.requestFocus(),
                  child: Stack(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < 6; i++)
                            AnimatedBuilder(
                              animation: Listenable.merge([_ctrl, _focus]),
                              builder: (_, _) {
                                final t = _ctrl.text;
                                final active = _focus.hasFocus && t.length == i;
                                return Container(
                                  width: 48,
                                  height: 60,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: cardColor(context),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: _error != null
                                          ? errorAccent
                                          : (active || i < t.length
                                                ? accent
                                                : borderColor(context)),
                                      width: active ? 2 : 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    i < t.length ? t[i] : '',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0,
                          child: TextField(
                            controller: _ctrl,
                            focusNode: _focus,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            maxLength: 6,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (v) {
                              setState(() => _error = null);
                              if (v.length == 6) _verify();
                            },
                            decoration: const InputDecoration(counterText: ''),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: errorAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(height: 28),
                PrimaryButton('Verify', loading: _busy, onPressed: _verify),
                const SizedBox(height: 14),
                Center(
                  child: _left > 0
                      ? Text(
                          'Resend code in 0:${_left.toString().padLeft(2, '0')}',
                          style: Theme.of(context).textTheme.bodySmall,
                        )
                      : TextButton(
                          onPressed: () {
                            _startTimer();
                            snack(
                              context,
                              'A new code was sent (demo: ${AuthStore.demoOtp}).',
                            );
                          },
                          child: const Text('Resend code'),
                        ),
                ),
                if (widget.purpose == OtpPurpose.register)
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          pushAndClear(context, const LoginScreen()),
                      child: const Text('Back to sign in'),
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
