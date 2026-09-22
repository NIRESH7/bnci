import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/storage/session_manager.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class OnboardScreen extends StatefulWidget {
  const OnboardScreen({super.key});

  @override
  State<OnboardScreen> createState() => _OnboardScreenState();
}

class _OnboardScreenState extends State<OnboardScreen> {
  late AuthController authController;
  final List<Map<String, dynamic>> onboardImages = [
    {
      'image': AppIcons.onboard1,
      'title': "Grow Your Network, Grow Your Business",
      'content':
          'Connect with verified professionals across industries. Build meaningful relationships that turn into long-term business opportunities'
    },
    {
      'image': AppIcons.onboard2,
      'title': "Unlock Connection & Real \nLeads",
      'content':
          'Gain access to high-quality connections from trusted club members. Accelerate your business growth with warm introductions and strategic recommendations.'
    },
    {
      'image': AppIcons.onboard3,
      'title': "Collaborate, Learn & \nSucceed Together",
      'content':
          'Attend weekly meetings, workshops, and mentorship sessions. Learn from experts, share insights, and grow as a community.'
    },
  ];

  @override
  void initState() {
    // TODO: implement initState
    authController = context.read<AuthController>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    authController = context.watch<AuthController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Stack(
          children: [
            CustomPositionOnboardStar(top: 97, left: 36),
            CustomPositionOnboardStar(top: 37, left: 138),
            CustomPositionOnboardStar(top: 145, left: 189),
            CustomPositionOnboardStar(top: 65, left: 254),
            CustomPositionOnboardStar(top: 180, left: 320),
            CustomPositionOnboardStar(top: 200, left: 130),
            PageView.builder(
              controller: authController.pageController,
              itemCount: onboardImages.length,
              physics: NeverScrollableScrollPhysics(),
              onPageChanged: authController.onPageChanged,
              itemBuilder: (context, index) {
                final onboard = onboardImages[index];
                return OnboardImagesContainer(
                  image: onboard['image'],
                  title: onboard['title'],
                  body: onboard['content'],
                  selectedIndex: index,
                );
              },
            ),
            Positioned(
              top: 10,
              right: 5,
              child: TextButton(
                onPressed: () {
                  context.goNamed(AppRoutes.login);
                },
                child: BodyTextColors(
                  title: 'Skip',
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
            )
          ],
        ),
        bottomNavigationBar: CustomFullButton(
          title: authController.currentIndex == onboardImages.length - 1
              ? 'Get Started'
              : 'Next',
          onTap: () {
            authController.nextPage(
              context: context,
              totalPages: onboardImages.length,
            );

            if (authController.currentIndex == onboardImages.length - 1) {
              SessionManager.setString(key: Keys.isFirstTime, value: 'true');
            }
          },
        ),
      ),
    );
  }
}

class OnboardImagesContainer extends StatelessWidget {
  const OnboardImagesContainer({
    super.key,
    required this.image,
    required this.title,
    required this.body,
    required this.selectedIndex,
  });

  final String image, title, body;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Image.asset(image),
        Container(
          decoration: BoxDecoration(boxShadow: [
            BoxShadow(color: Colors.white, blurRadius: 60, spreadRadius: 70)
          ]),
          child: Column(
            children: [
              SizedBox(height: 20),
              OnboardIndicator(
                selectedIndex: selectedIndex,
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HeaderTextBlack(
                  title: title,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BodyTextHint(
                  title: body,
                  fontSize: 16,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 30),
            ],
          ),
        )
      ],
    );
  }
}

class OnboardIndicator extends StatelessWidget {
  const OnboardIndicator({super.key, required this.selectedIndex});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: List.generate(
          3,
          (index) => Expanded(
            child: Container(
              height: 2,
              margin: EdgeInsets.symmetric(horizontal: 3),
              color: index <= selectedIndex
                  ? AppColors.primary
                  : AppColors.lightGery,
            ),
          ),
        ),
      ),
    );
  }
}

class CustomPositionOnboardStar extends StatelessWidget {
  const CustomPositionOnboardStar({
    super.key,
    this.top,
    this.bottom,
    this.right,
    this.left,
  });

  final double? top;
  final double? bottom;
  final double? right;
  final double? left;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      right: right,
      left: left,
      child: SvgPicture.asset(
        AppIcons.onboardStar,
        height: 36,
        width: 36,
      ),
    );
  }
}
