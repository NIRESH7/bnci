import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/notification_permission_service.dart';
import 'package:bnci/views/main_dashboard/home/home.dart';
import 'package:bnci/views/main_dashboard/insights/insights.dart';
import 'package:bnci/views/main_dashboard/slips/slips.dart';
import 'package:bnci/views/main_dashboard/home/members/members_chapter.dart';
import 'package:bnci/views/main_dashboard/profile/profile.dart';
import 'package:bnci/views/widgets/curved_bottom_nav_bar.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  late HomeController homeController;

  final List<Widget> _pages = [
    Home(),
    Insights(),
    Slips(),
    MembersChapter(initialTab: 1),
    Profile(),
  ];

  @override
  void initState() {
    homeController = context.read<HomeController>();
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationPermissionService.promptIfNeeded(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return PopScope(
      canPop: homeController.pageCurrentIndex == 0,
      onPopInvoked: (didPop) {
        context.read<ProfileController>().setHomeClickIndex = false;
        if (!didPop && homeController.pageCurrentIndex != 0) {
          homeController.setIndex(0);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Column(
          children: [
            Expanded(
              child: _pages[homeController.pageCurrentIndex],
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: CurvedBottomNavigationBar(
              currentIndex: homeController.pageCurrentIndex,
              backgroundColor: Colors.white,
              borderColor: AppColors.lightGery.withValues(alpha: 0.3),
              shadowElevation: 8.0,
              onTap: (index) {
                context.read<ProfileController>().setHomeClickIndex = false;
                homeController.setIndex(index);
              },
              items: [
                CurvedNavigationBarItem(
                  iconPath: AppIcons.home,
                  label: 'Home',
                ),
                CurvedNavigationBarItem(
                  iconPath: AppIcons.calender,
                  label: 'Insights',
                ),
                CurvedNavigationBarItem(
                  iconPath: AppIcons.note,
                  label: 'Slips',
                ),
                CurvedNavigationBarItem(
                  iconPath: AppIcons.search,
                  label: 'Search',
                ),
                CurvedNavigationBarItem(
                  iconPath: AppIcons.profile,
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
