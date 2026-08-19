import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class MakePayment extends StatefulWidget {
  const MakePayment({super.key});

  @override
  State<MakePayment> createState() => _MakePaymentState();
}

class _MakePaymentState extends State<MakePayment> {
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SizedBox(
          height: size.height,
          width: size.width,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 225,
                  width: 200,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      SvgPicture.asset(
                        AppIcons.laptop,
                        width: 186,
                        height: 195,
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: SvgPicture.asset(
                          AppIcons.hand,
                          width: 92,
                          height: 176,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Make your payment ',
                          style: AppTextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w300,
                            color: AppColors.primary,
                          ).textStyle,
                        ),
                        TextSpan(
                          text:
                              'to access all features, connect with other members, and grow your business inside the BNCI Business Club.',
                          style: AppTextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w300,
                            color: AppColors.darkGrey,
                          ).textStyle,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
