import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/views/auth_screens/login.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final formKey = GlobalKey<FormState>();
  late AuthController authController;
  late TextEditingController _otpController;

  Timer? _timer;
  int _remainingTime = 35;

  @override
  void initState() {
    // TODO: implement initState
    authController = context.read<AuthController>();
    _otpController = TextEditingController();
    startTimer();
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void startTimer() {
    _remainingTime = 35;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_remainingTime > 0) {
            _remainingTime--;
          } else {
            timer.cancel();
          }
        });
      }
    });
  }

  final defaultPinTheme = PinTheme(
    width: 80,
    height: 56,
    textStyle: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.darkText,
    ),
    decoration: BoxDecoration(
      border: Border.all(
        color: AppColors.darkText,
        width: 1,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
  );

  @override
  Widget build(BuildContext context) {
    authController = context.watch<AuthController>();
    return CustomSafeArea(
      color: AppColors.primary,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                AuthTopContainer(),
                HeaderTextBlack(
                  title: 'Forgot Password',
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text:
                            'Enter OTP sent to your registered email id ',
                        style: AppTextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                          color: AppColors.secondaryColor,
                        ).textStyle,
                      ),
                      TextSpan(
                        text: 'ubc@gmail.com',
                        style: AppTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.primary,
                        ).textStyle,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Pinput(
                  length: 4,
                  controller: _otpController,
                  defaultPinTheme: defaultPinTheme.copyWith(
                    decoration: defaultPinTheme.decoration!.copyWith(
                      border: Border.all(
                        color: AppColors.textFieldBorderColor,
                      ),
                    ),
                  ),
                  focusedPinTheme: defaultPinTheme.copyWith(
                    decoration: defaultPinTheme.decoration!.copyWith(
                      border: Border.all(
                        color: AppColors.primary,
                        width: 1,
                      ),
                    ),
                  ),
                  errorTextStyle: AppTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.red.shade700,
                  ).textStyle,
                  onChanged: (value) {},
                  onSubmitted: (value) {},
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter OTP';
                    } else if (value.length != 4) {
                      return 'Please enter 4 digit OTP';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    HeaderTextPrimary(
                      title: '$_remainingTime Sec',
                      fontSize: 16,
                      fontWeight: FontWeight.w300,
                    ),
                    BodyTextHint(
                      title: ' Remaining...',
                      fontSize: 16,
                      fontWeight: FontWeight.w300,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: CustomFullButton(
          title: 'Next',
          onTap: () {
            if (formKey.currentState!.validate()) {
              context.pushNamed(AppRoutes.newPasswordScreen);
            }
          },
        ),
      ),
    );
  }
}
