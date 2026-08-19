import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/views/main_dashboard/home/members/chapter_hub.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class MembersChapter extends StatefulWidget {
  const MembersChapter({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<MembersChapter> createState() => _MembersChapterState();
}

class _MembersChapterState extends State<MembersChapter> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final profileController = context.read<ProfileController>();
      await profileController.getProfile();
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileController = context.watch<ProfileController>();
    final profile = profileController.profileData.data;

    if (profileController.profileData.status == Status.LOADING ||
        profileController.profileData.status == Status.INITIAL) {
      return CustomSafeArea(
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: const ActionBar(title: 'Chapter'),
          body: const Center(child: CustomLoadingIndicator()),
        ),
      );
    }

    if (profile?.chapterId == null) {
      return CustomSafeArea(
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: const ActionBar(title: 'Chapter'),
          body: const Center(child: NoDataText(title: 'No chapter assigned')),
        ),
      );
    }

    return ChapterHub(
      chapterId: profile!.chapterId!,
      title: profile.chapterName ?? 'Chapter',
      initialTab: widget.initialTab,
    );
  }
}
