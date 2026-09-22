import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/storage/session_manager.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _letters = ['B', 'N', 'C', 'I'];
  static const _fullForm = 'Business Network Connection Internationaal';

  late final AnimationController _controller;
  late final List<Animation<double>> _letterAnimations;
  late final Animation<double> _taglineAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _letterAnimations = List.generate(_letters.length, (index) {
      final start = index * 0.14;
      final end = (start + 0.28).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _controller,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );
    });

    _taglineAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.62, 0.95, curve: Curves.easeOut),
    );

    // Always play letter animation on every app open (not only first install).
    _controller
      ..reset()
      ..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getNavigation();
    });
  }

  Future<void> getNavigation() async {
    // Wait until letters + full form animation finish, then route.
    await Future.delayed(const Duration(milliseconds: 3200));

    final isFirstTime = !(SessionManager.containsKey(key: Keys.isFirstTime));
    final hasToken = SessionManager.containsKey(key: Keys.token);

    if (!mounted) return;
    // Animation already played; only destination changes after first install.
    if (isFirstTime) {
      context.go('/onboard_screen');
    } else if (!hasToken) {
      context.go('/login');
    } else {
      context.go('/main_dashboard');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(_letters.length, (index) {
                        final animation = _letterAnimations[index];
                        return Opacity(
                          opacity: animation.value,
                          child: Transform.translate(
                            offset: Offset(0, 18 * (1 - animation.value)),
                            child: Text(
                              _letters[index],
                              style: GoogleFonts.inter(
                                fontSize: 56,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                letterSpacing: 2,
                                height: 1,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 18),
                    Opacity(
                      opacity: _taglineAnimation.value,
                      child: Transform.translate(
                        offset: Offset(0, 10 * (1 - _taglineAnimation.value)),
                        child: Text(
                          _fullForm,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            color: AppColors.primary.withValues(alpha: 0.75),
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
