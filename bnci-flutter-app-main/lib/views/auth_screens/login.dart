import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/constants/themes.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/utils/mobile_app_access.dart';
import 'package:bnci/utils/notification_permission_service.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final formKey = GlobalKey<FormState>();
  late AuthController authController;
  late TextEditingController emailController, passwordController;

  final emailRegExp = RegExp(
    r'^[a-zA-Z0-9.a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
  );

  @override
  void initState() {
    // TODO: implement initState
    authController = context.read<AuthController>();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final response = await authController.login(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      if (!mounted) return;
      final profileController = context.read<ProfileController>();
      profileController.clearProfile();
      await profileController.getProfile();
      if (!mounted) return;
      context.read<HomeController>().setIndex(0);
      CustomToast.show(context, title: 'Login Successfully');
      await NotificationPermissionService.promptIfNeeded(context);
      if (!mounted) return;
      context.goNamed(AppRoutes.mainDashboard);
    } else {
      final message = response.message ?? 'Login failed';
      if (MobileAppAccess.isAccessDeniedMessage(message)) {
        CustomToast.showTopRight(
          context,
          title: MobileAppAccess.deniedMessage,
          isError: true,
        );
      } else {
        ExceptionHandler.handleUiException(
          context: context,
          status: response.status,
          message: message,
        );
      }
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
                AuthTopContainer(),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        HeaderTextBlack(
                          title: 'Login',
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 10),
                        BodyTextHint(
                          title:
                              'Your trusted community is just one login away.',
                          fontSize: 16,
                        ),
                        SizedBox(height: 20),
                        // Row(
                        //   crossAxisAlignment: CrossAxisAlignment.start,
                        //   children: [
                        //     SizedBox(
                        //       width: 80,
                        //       child: CustomCountryPicker(
                        //         onChanged: (value) {},
                        //       ),
                        //     ),
                        //     SizedBox(width: 10),
                        //     Expanded(
                        //       child: CustomTextField(
                        //         controller: emailController,
                        //         hintText: 'Mobile Number',
                        //         inputType: TextInputType.number,
                        //         inputAction: TextInputAction.next,
                        //         maxLength: 10,
                        //         validator: (value) {
                        //           if (value!.isEmpty) {
                        //             return 'Please enter mobile number';
                        //           } else if (value.length != 10) {
                        //             return 'Please enter 10 digit mobile number';
                        //           } else {
                        //             return null;
                        //           }
                        //         },
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        CustomTextField(
                          controller: emailController,
                          hintText: 'Enter your email',
                          maxLines: 1,
                          inputType: TextInputType.emailAddress,
                          inputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.none,
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter email';
                            }
                            if (value.isNotEmpty &&
                                !emailRegExp.hasMatch(value)) {
                              return 'Please enter valid email';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 15),
                        CustomTextField(
                          controller: passwordController,
                          hintText: 'Enter your password',
                          maxLines: 1,
                          suffixIcon: authController.obscureText
                              ? AppIcons.passwordEyeOff
                              : AppIcons.passwordEye,
                          obscureText: authController.obscureText,
                          inputType: TextInputType.text,
                          inputAction: TextInputAction.done,
                          suffixOnTap: () {
                            authController.toggleObscureText();
                          },
                          textCapitalization: TextCapitalization.none,
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter password';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              context.pushNamed(
                                AppRoutes.newPasswordScreen,
                                queryParameters: {'forgot': 'true'},
                              );
                            },
                            child: BodyTextColors(
                              title: 'Forget Password?',
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        // Row(
                        //   children: [
                        //     Expanded(
                        //       child: Divider(color: GenericColors.borderGrey),
                        //     ),
                        //     Padding(
                        //       padding: const EdgeInsets.symmetric(
                        //         horizontal: 10,
                        //       ),
                        //       child: BodyTextHint(
                        //         title: 'or',
                        //         fontSize: 14,
                        //         fontWeight: FontWeight.w400,
                        //       ),
                        //     ),
                        //     Expanded(
                        //       child: Divider(color: GenericColors.borderGrey),
                        //     ),
                        //   ],
                        // ),
                        // const SizedBox(height: 50),
                        // if (GoogleSignIn.instance.supportsAuthenticate())
                        //   authController.googleApiResponse.status ==
                        //           Status.LOADING
                        //       ? const ButtonProgressBar()
                        //       : LoginContinueContainer(
                        //           icon: AppIcons.google,
                        //           title: 'Continue with Google',
                        //           onTap: () async {
                        //             try {
                        //               // unawaited(signIn
                        //               //     .initialize(
                        //               //         clientId: googleId,
                        //               //         serverClientId: googleId)
                        //               //     .then((_) {
                        //               //   signIn.authenticationEvents.listen(
                        //               //       (GoogleSignInAuthenticationEvent
                        //               //           event) {
                        //               //     print(
                        //               //         '-------------------------------------$event');
                        //               //     final GoogleSignInAccount? user =
                        //               //         switch (event) {
                        //               //       GoogleSignInAuthenticationEventSignIn() =>
                        //               //         event.user,
                        //               //       GoogleSignInAuthenticationEventSignOut() =>
                        //               //         null,
                        //               //     };
                        //               //   }).onError((e) {
                        //               //     print(
                        //               //         '-------------------------------------$e');
                        //               //   });
                        //               //   signIn.attemptLightweightAuthentication();
                        //               // }));
                        //               /// Ensure GoogleSignIn is initialized
                        //               await GoogleSignIn.instance.initialize();
                        //
                        //               /// Use authenticate
                        //               final GoogleSignInAccount account =
                        //                   await GoogleSignIn.instance
                        //                       .authenticate(
                        //                 scopeHint: [
                        //                   'email',
                        //                   'profile'
                        //                 ], // Specify required scopes
                        //               );
                        //
                        //               /// Get authentication tokens
                        //               final GoogleSignInAuthentication
                        //                   googleAuth = account.authentication;
                        //
                        //               if (googleAuth.idToken == null) {
                        //                 return;
                        //               }
                        //               if (!context.mounted) return;
                        //               bool success = await context
                        //                   .read<AuthController>()
                        //                   .googleSignIn(
                        //                     token: googleAuth.idToken ?? "",
                        //                   );
                        //               if (success) {
                        //                 if (!context.mounted) return;
                        //                 context
                        //                     .goNamed(AppRoutes.mainDashboard);
                        //               }
                        //
                        //               final parts =
                        //                   googleAuth.idToken!.split('.');
                        //               // final payload =
                        //               utf8.decode(
                        //                 base64Url.decode(
                        //                   base64Url.normalize(
                        //                     parts[1],
                        //                   ),
                        //                 ),
                        //               );
                        //             } on GoogleSignInException catch (e) {
                        //               if (!context.mounted) return;
                        //               switch (e.code) {
                        //                 case GoogleSignInExceptionCode.canceled:
                        //                   CustomToast.show(
                        //                     context,
                        //                     title:
                        //                         'Sign--in was cancelled by user',
                        //                   );
                        //
                        //                   break;
                        //                 case GoogleSignInExceptionCode
                        //                       .interrupted:
                        //                   CustomToast.show(context, title: '2');
                        //                   break;
                        //                 case GoogleSignInExceptionCode
                        //                       .clientConfigurationError:
                        //                   CustomToast.show(context, title: '3');
                        //                   break;
                        //                 default:
                        //                   CustomToast.show(
                        //                     context,
                        //                     title: "${e.details}",
                        //                   );
                        //                   print("DEEPAK ERROR 1${e.details}");
                        //               }
                        //             } catch (e) {
                        //               if (!context.mounted) return;
                        //               CustomToast.show(
                        //                 context,
                        //                 title: e.toString(),
                        //               );
                        //               print("DEEPAK ERROR 2${e.toString()}");
                        //             }
                        //           },
                        //         ),
                        if (!kIsWeb && Platform.isIOS) ...[
                          const SizedBox(height: 20),
                          LoginContinueContainer(
                            icon: AppIcons.apple,
                            title: 'Continue with Apple',
                            onTap: () {},
                          ),
                        ],
                        const SizedBox(height: 15)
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
                title: 'Login',
                onTap: () async {
                  if (formKey.currentState!.validate()) {
                    await login();
                  }
                },
              )
          ],
        ),
      ),
    );
  }
}

class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 110);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 110,
    );
    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class AuthTopContainer extends StatelessWidget {
  const AuthTopContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipPath(
          clipper: BottomCurveClipper(),
          clipBehavior: Clip.antiAlias,
          child: Container(
            height: 310,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.4, 1.5],
                colors: [
                  AppColors.primaryDark,
                  AppColors.primary,
                ],
              ),
            ),
          ),
        ),
        ClipPath(
          clipper: BottomCurveClipper(),
          clipBehavior: Clip.antiAlias,
          child: Container(
            height: 295,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.4, 1.5],
                colors: [
                  AppColors.primary,
                  AppColors.primaryDark,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          bottom: 120,
          left: 0,
          right: 0,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: SvgPicture.asset(
                AppIcons.bnciLogo,
                height: 32,
                fit: BoxFit.contain,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        )
      ],
    );
  }
}

class LoginContinueContainer extends StatelessWidget {
  const LoginContinueContainer({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final String icon, title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        decoration: Themes.borderBoxDecoration,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              height: 32,
              width: 32,
            ),
            SizedBox(width: 10),
            HeaderTextBlack(
              title: title,
              fontSize: 16,
              fontWeight: FontWeight.w400,
            )
          ],
        ),
      ),
    );
  }
}
