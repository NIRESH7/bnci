import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/views/main_dashboard/home/home.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class TeamCalls extends StatefulWidget {
  const TeamCalls({super.key});

  @override
  State<TeamCalls> createState() => _TeamCallsState();
}

class _TeamCallsState extends State<TeamCalls> {
  @override
  Widget build(BuildContext context) {
    return CustomSafeArea(
      color: AppColors.scaffoldBackground,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Team Calls'),
        body: Builder(
          builder: (context) {
            return Container();
          },
        ),
        floatingActionButton: GestureDetector(
          onTap: () {
            context.pushNamed(AppRoutes.addTeamCall);
          },
          child: const CircleContainer(
            icon: AppIcons.add,
            color: AppColors.primary,
            iconColor: AppColors.scaffoldBackground,
            iconSize: 18,
            size: 53,
          ),
        ),
      ),
    );
  }
}
