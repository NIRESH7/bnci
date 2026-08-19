import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/views/main_dashboard/home/home.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';

class PresentationList extends StatefulWidget {
  const PresentationList({super.key});

  @override
  State<PresentationList> createState() => _PresentationListState();
}

class _PresentationListState extends State<PresentationList> {
  @override
  Widget build(BuildContext context) {
    return CustomSafeArea(
      color: AppColors.scaffoldBackground,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Presentations'),
        body: Builder(
          builder: (context) {
            return Container();
          },
        ),
        floatingActionButton: GestureDetector(
          onTap: () {
            context.pushNamed(AppRoutes.addPresentation);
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
