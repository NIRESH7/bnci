import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class AboutUbc extends StatefulWidget {
  const AboutUbc({super.key});

  @override
  State<AboutUbc> createState() => _AboutUbcState();
}

class _AboutUbcState extends State<AboutUbc> {
  @override
  Widget build(BuildContext context) {
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(
          title: 'About BNCI',
        ),
        body: ListView(
          padding: const EdgeInsets.all(15),
          children: [
            SizedBox(
              height: 160,
              child: Stack(
                children: [
                  SizedBox(
                    height: 130,
                    width: double.maxFinite,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        "https://www.shutterstock.com/image-photo/group-colleagues-engaging-discussion-during-600nw-2461746317.jpg",
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 0,
                    right: 0,
                    left: 0,
                    child: AboutAppLogoContainer(),
                  )
                ],
              ),
            ),
            const SizedBox(height: 15),
            HeaderTextBlack(
              title: 'BNCI Business Club (BNCI)',
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 10),
            BodyTextHint(
              title:
                  'BNCI Business Club is a premium business forum built for founders, entrepreneurs, and growth-minded professionals who want to scale ideas into impact.',
              fontSize: 13,
              fontWeight: FontWeight.w300,
            ),
            const SizedBox(height: 10),
            BodyTextHint(
              title:
                  'At Bnci, we believe real growth comes from consistent learning, honest feedback, and the right network. That’s why our core is built around three pillars: weekly meetings, workshops, and mentorship sessions.',
              fontSize: 13,
              fontWeight: FontWeight.w300,
            ),
            const SizedBox(height: 15),
            const Divider(height: 25, thickness: 0.5),
            HeaderTextBlack(
              title: 'What We Do',
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            const SizedBox(height: 10),
            BodyTextHint(
              title:
                  '• Weekly Meetings: Structured peer discussions where members present goals, track progress, and hold each other accountable.',
              fontSize: 13,
              fontWeight: FontWeight.w300,
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 8),
            BodyTextHint(
              title:
                  '• Workshops: Practical, hands-on sessions on strategy, finance, marketing, operations, and leadership led by industry experts.',
              fontSize: 13,
              fontWeight: FontWeight.w300,
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 8),
            BodyTextHint(
              title:
                  '• Mentorship Sessions: Direct access to experienced founders and advisors who provide guidance tailored to your stage and sector.',
              fontSize: 13,
              fontWeight: FontWeight.w300,
              textAlign: TextAlign.start,
            ),
            
            const SizedBox(height: 15),
            BodyTextHint(
              title:
                  'BNCI isn’t just another networking group. It’s a curated community where ambition meets action. Whether you’re launching a startup, expanding a family business, or refining your leadership, BNCI gives you the ecosystem, knowledge, and accountability to move faster and smarter.',
              fontSize: 13,
              fontWeight: FontWeight.w300,
            ),
            const SizedBox(height: 40),
            HeaderTextPrimary(
              title: 'Join us to Connect, Learn, and Build like a bnci.',
              fontSize: 15,
              fontWeight: FontWeight.w400,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
          
          
          ],
        ),
      ),
    );
  }
}

class AboutAppLogoContainer extends StatelessWidget {
  const AboutAppLogoContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      width: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.scaffoldBackground,
        boxShadow: [
          BoxShadow(
            color: AppColors.darkText.withValues(alpha: .2),
            blurRadius: 20,
            spreadRadius: 0,
          )
        ],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 74,
              child: SvgPicture.asset(
                AppIcons.bnciLogo,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
