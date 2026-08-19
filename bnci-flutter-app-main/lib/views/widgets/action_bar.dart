import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';

class ActionBar extends StatelessWidget implements PreferredSizeWidget {
  const ActionBar({
    super.key,
    required this.title,
    this.action,
    this.isBottomLine = false,
    this.isHome = false,
    this.fontSize,
  });

  final String title;
  final Widget? action;
  final bool isBottomLine;
  final bool isHome;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.scaffoldBackground,
      surfaceTintColor: AppColors.scaffoldBackground,
      centerTitle: true,
      toolbarHeight: 80,
      title: HeaderTextPrimary(
        title: title,
        fontSize: fontSize ?? 20,
        fontWeight: FontWeight.w500,
      ),
      automaticallyImplyLeading: false,
      leading: isHome
          ? null
          : GestureDetector(
        onTap: () {
          if (context.canPop()) {
            context.pop();
          } else {
            final homeController = context.read<HomeController>();
            if (homeController.pageCurrentIndex != 0) {
              homeController.setIndex(0);
            } else {
              context.goNamed(AppRoutes.mainDashboard);
            }
          }
        },
        child: Padding(
          padding:
          const EdgeInsets.symmetric(vertical: 14, horizontal: 3),
          child: Container(
            margin: EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: GenericColors.backButtonBgColor,
            ),
            child: Center(
              child: SvgPicture.asset(
                AppIcons.arrowBack,
                colorFilter: const ColorFilter.mode(
                  AppColors.primary,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
      actions: action != null ? [action!] : [],
      bottom: isBottomLine
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  color: GenericColors.backButtonBgColor,
                  height: 1,
                ),
              ),
            )
          : PreferredSize(
              preferredSize: const Size.fromHeight(0),
              child: SizedBox(height: 0),
            ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => const Size.fromHeight(80);
}
