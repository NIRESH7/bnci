import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/attendance_monitor_controller.dart';
import 'package:bnci/model/attendance_monitor_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/navigation/attendance_monitor_navigation.dart';
import 'package:bnci/views/widgets/action_bar.dart';

class AttendanceMonitorChaptersScreen extends StatefulWidget {
  const AttendanceMonitorChaptersScreen({super.key});

  @override
  State<AttendanceMonitorChaptersScreen> createState() =>
      _AttendanceMonitorChaptersScreenState();
}

class _AttendanceMonitorChaptersScreenState
    extends State<AttendanceMonitorChaptersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceMonitorController>().fetchChapters();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const ActionBar(title: 'Attendance Monitor'),
      body: Consumer<AttendanceMonitorController>(
        builder: (context, controller, _) {
          final response = controller.chapters;

          if (response.status == Status.LOADING ||
              response.status == Status.INITIAL) {
            return const Center(child: CircularProgressIndicator());
          }

          if (response.status == Status.ERROR) {
            return Center(
              child: Text(
                response.message ?? 'Failed to load chapters',
                style: GoogleFonts.inter(color: AppColors.darkGrey),
              ),
            );
          }

          final chapters = response.data ?? [];
          if (chapters.isEmpty) {
            return Center(
              child: Text(
                'No chapters assigned',
                style: GoogleFonts.inter(color: AppColors.darkGrey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: chapters.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ChapterTile(chapter: chapters[index]),
              );
            },
          );
        },
      ),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  final AttendanceMonitorChapter chapter;

  const _ChapterTile({required this.chapter});

  @override
  Widget build(BuildContext context) {
    final location = [
      if (chapter.area != null && chapter.area!.isNotEmpty) chapter.area,
      if (chapter.district != null && chapter.district!.isNotEmpty)
        chapter.district,
    ].join(' · ');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () {
          AttendanceMonitorNavigation.openRoster(context, chapter: chapter);
        },
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.groups_outlined,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapter.chapterName,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                    if (location.isNotEmpty)
                      Text(
                        location,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.darkGrey,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColors.darkGrey.withValues(alpha: 0.6),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
