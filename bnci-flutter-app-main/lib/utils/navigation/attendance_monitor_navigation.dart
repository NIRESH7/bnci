import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/attendance_monitor_controller.dart';
import 'package:bnci/model/attendance_monitor_model.dart';
import 'package:bnci/views/main_dashboard/attendance/attendance_monitor_chapters.dart';
import 'package:bnci/views/main_dashboard/attendance/attendance_monitor_roster.dart';

/// Opens attendance monitor screens with an explicit Provider scope.
/// MaterialPageRoute overlays may not inherit MultiProvider from GoRouter on web.
class AttendanceMonitorNavigation {
  static AttendanceMonitorController _controllerFor(BuildContext context) {
    try {
      return context.read<AttendanceMonitorController>();
    } catch (_) {
      return AttendanceMonitorController();
    }
  }

  static void openChapters(BuildContext context) {
    final controller = _controllerFor(context);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: const AttendanceMonitorChaptersScreen(),
        ),
      ),
    );
  }

  static void openRoster(
    BuildContext context, {
    required AttendanceMonitorChapter chapter,
  }) {
    final controller = _controllerFor(context);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: controller,
          child: AttendanceMonitorRosterScreen(chapter: chapter),
        ),
      ),
    );
  }
}
