import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/storage/session_manager.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    // TODO: implement initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getNavigation();
    });
    super.initState();
  }

  Future<void> getNavigation()async{
    await Future.delayed(const Duration(seconds: 3));

    final isFirstTime = !(SessionManager.containsKey(key: Keys.isFirstTime));
    final hasToken = SessionManager.containsKey(key: Keys.token);

    if (!mounted) return;
    if (isFirstTime) {
      context.go('/onboard_screen');
    } else if (!hasToken) {
      context.go('/login');
    } else {
      context.go('/main_dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppIcons.bnciLogo,
                  width: 180, // Added width constraint
                  height: 45, // Reduced height
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 20),
                BodyTextHint(
                  title: 'Where Connections Drive Growth!',
                  fontSize: 20,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
