import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/business_overview.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class Testimonials extends StatefulWidget {
  const Testimonials({super.key});

  @override
  State<Testimonials> createState() => _TestimonialsState();
}

class _TestimonialsState extends State<Testimonials> {
  late HomeController homeController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.setFilterValue(Keys.thisMonth);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(
          title: 'Testimonials',
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  context.pushNamed(AppRoutes.addTestimonial);
                },
                icon: Container(
                  decoration: BoxDecoration(
                    color: GenericColors.backButtonBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ),
              CustomPopupMenuButton(
                items: [
                  PopupMenuItemData(
                    title: 'This Week',
                    value: '/${Keys.thisWeek}',
                    isChecked:
                        homeController.selectedFilterValue == '/${Keys.thisWeek}',
                    onTap: () {
                      homeController.setFilterValue(Keys.thisWeek);
                    },
                  ),
                  PopupMenuItemData(
                    title: 'This Month',
                    value: '/${Keys.thisMonth}',
                    isChecked:
                        homeController.selectedFilterValue == '/${Keys.thisMonth}',
                    onTap: () {
                      homeController.setFilterValue(Keys.thisMonth);
                    },
                  ),
                  PopupMenuItemData(
                    title: 'Last Six Month',
                    value: '/${Keys.lastSixMonth}',
                    isChecked: homeController.selectedFilterValue ==
                        '/${Keys.lastSixMonth}',
                    onTap: () {
                      homeController.setFilterValue(Keys.lastSixMonth);
                    },
                  ),
                  PopupMenuItemData(
                    title: 'All Time',
                    value: '/${Keys.allTime}',
                    isChecked:
                        homeController.selectedFilterValue == '/${Keys.allTime}',
                    onTap: () {
                      homeController.setFilterValue(Keys.allTime);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        body: TestimonialView(),
      ),
    );
  }
}
