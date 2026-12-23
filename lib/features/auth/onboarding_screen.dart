import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nav.dart';
import '../../core/widgets/widgets.dart';
import '../../data/mock_data.dart';
import '../../services/settings_store.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  static final _pages = [
    (
      MockData.photo(3, w: 1200),
      'New season,\nnew sneakers',
      'Discover limited drops and everyday icons from Nike, Adidas, New Balance and more.',
    ),
    (
      MockData.photo(14, w: 1200),
      'Fashion that\nfits your life',
      'Curated jackets, tees, denim and accessories picked by our style team.',
    ),
    (
      MockData.photo(8, w: 1200),
      'Fast, simple\ncheckout',
      'Secure payments, live order tracking and easy returns — all in one app.',
    ),
  ];

  void _finish() {
    context.read<SettingsStore>().setOnboarded();
    pushAndClear(context, const LoginScreen());
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.black,
      body: ResponsiveBody(
        maxWidth: 560,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pc,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(_pages[i].$1),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          Colors.black.withValues(alpha: 0.92),
                        ],
                        stops: const [0.3, 0.88],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 190),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _pages[i].$2,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _pages[i].$3,
                            style: const TextStyle(
                              color: Color(0xFFD0D0D6),
                              fontSize: 15.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 0, 0),
                  child: Image.asset(
                    'assets/brand/E-Commerce Fashion Sneaker logo white text.png',
                    height: 40,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _finish,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Skip'),
                ),
              ),
            ),
            Positioned(
              left: 28,
              right: 28,
              bottom: 44,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _page ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page ? Colors.white : Colors.white60,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  PrimaryButton(
                    last ? 'Get started' : 'Next',
                    accent: true,
                    onPressed: () => last
                        ? _finish()
                        : _pc.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
