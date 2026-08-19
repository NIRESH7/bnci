import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/auth_screens/login.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({
    super.key,
    this.isForgotPassword = false,
  });

  final bool isForgotPassword;

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  final formKey = GlobalKey<FormState>();
  final emailRegExp = RegExp(
    r'^[a-zA-Z0-9.a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
  );

  late AuthController authController;
  late TextEditingController emailController;
  late TextEditingController newPasswordController;
  late TextEditingController confirmPasswordController;

  @override
  void initState() {
    authController = context.read<AuthController>();
    emailController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    emailController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitPassword() async {
    if (!formKey.currentState!.validate()) return;

    if (newPasswordController.text != confirmPasswordController.text) {
      CustomToast.show(
        context,
        title: 'Passwords do not match',
      );
      return;
    }

    final password = newPasswordController.text.trim();
    final response = widget.isForgotPassword
        ? await authController.resetPassword(
            email: emailController.text.trim(),
            password: password,
          )
        : await authController.changePassword(password: password);

    if (!mounted) return;

    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: 'Password updated successfully');
      if (widget.isForgotPassword) {
        context.goNamed(AppRoutes.login);
      } else {
        context.pop();
      }
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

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
                Stack(
                  children: [
                    const AuthTopContainer(),
                    Positioned(
                      top: 16,
                      left: 16,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        HeaderTextBlack(
                          title: widget.isForgotPassword
                              ? 'Reset Password'
                              : 'Create New Password',
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                        ),
                        if (widget.isForgotPassword) ...[
                          const SizedBox(height: 10),
                          BodyTextHint(
                            title:
                                'Enter your email and choose a new password.',
                            fontSize: 14,
                          ),
                        ],
                        const SizedBox(height: 20),
                        if (widget.isForgotPassword) ...[
                          CustomTextField(
                            controller: emailController,
                            hintText: 'Enter your email',
                            maxLines: 1,
                            inputType: TextInputType.emailAddress,
                            inputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.none,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter email';
                              }
                              if (!emailRegExp.hasMatch(value)) {
                                return 'Please enter valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 15),
                        ],
                        CustomTextField(
                          controller: newPasswordController,
                          hintText: 'New Password',
                          maxLines: 1,
                          suffixIcon: authController.newPasswordObscureText
                              ? AppIcons.passwordEyeOff
                              : AppIcons.passwordEye,
                          obscureText: authController.newPasswordObscureText,
                          inputType: TextInputType.visiblePassword,
                          inputAction: TextInputAction.next,
                          suffixOnTap: () {
                            authController.toggleNewPasswordObscureText();
                          },
                          textCapitalization: TextCapitalization.none,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter new password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        CustomTextField(
                          controller: confirmPasswordController,
                          hintText: 'Confirm Password',
                          maxLines: 1,
                          suffixIcon: authController.confirmPasswordObscureText
                              ? AppIcons.passwordEyeOff
                              : AppIcons.passwordEye,
                          obscureText:
                              authController.confirmPasswordObscureText,
                          inputType: TextInputType.visiblePassword,
                          inputAction: TextInputAction.done,
                          suffixOnTap: () {
                            authController.toggleConfirmPasswordObscureText();
                          },
                          textCapitalization: TextCapitalization.none,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter confirm password';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (authController.response.status == Status.LOADING)
              ButtonProgressBar()
            else
              CustomFullButton(
                title: 'Submit',
                onTap: _submitPassword,
              ),
          ],
        ),
      ),
    );
  }
}
