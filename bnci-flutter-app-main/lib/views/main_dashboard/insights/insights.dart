import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/navigation/attendance_monitor_navigation.dart';
import 'package:bnci/views/widgets/action_bar.dart';

class Insights extends StatefulWidget {
  const Insights({super.key});

  @override
  State<Insights> createState() => _InsightsState();
}

class _InsightsState extends State<Insights> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileController>().getProfile();
    });
  }

  bool _showAttendanceMonitor(
    ProfileController profileController,
    AuthController authController,
  ) {
    final profile = profileController.profileData.data;
    if (authController.isAttendanceMonitor) return true;
    if (profile == null) return false;
    return profile.isAttendanceMonitor ||
        (profile.role?.toLowerCase() == 'attendancemonitor');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Modern clean background
      appBar: const ActionBar(
        title: 'Insights',
        isHome: true,
      ),
      body: Consumer2<ProfileController, AuthController>(
        builder: (context, profileController, authController, _) {
          final showMonitor =
              _showAttendanceMonitor(profileController, authController);

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              if (showMonitor) ...[
                _buildInsightItem(
                  context: context,
                  title: "Attendance Monitor",
                  subtitle: "Mark attendance for assigned chapters",
                  iconPath: AppIcons.calender,
                  onTap: () => AttendanceMonitorNavigation.openChapters(context),
                ),
                const SizedBox(height: 10),
              ],
              _buildInsightItem(
                context: context,
                title: "Events",
                subtitle: "Browse upcoming chapter events",
                iconPath: AppIcons.eventCalender,
                onTap: () => context.pushNamed(AppRoutes.events),
              ),
              const SizedBox(height: 10),
              _buildInsightItem(
                context: context,
                title: "Add Guest",
                subtitle: "View guests and register a new visit",
                iconPath: AppIcons.visitors,
                onTap: () => context.pushNamed(AppRoutes.guests),
              ),
              const SizedBox(height: 10),
              _buildInsightItem(
                context: context,
                title: "Chapter",
                subtitle: "View chapter details and members",
                iconPath: AppIcons.members,
                  onTap: () => context.pushNamed(AppRoutes.membersChapter, extra: 1),
                ),
                const SizedBox(height: 10),
                _buildInsightItem(
                  context: context,
                  title: "PERSONAL MEET",
                subtitle: "Schedule and track personal meets with members",
                iconPath: AppIcons.meetup,
                onTap: () => context.pushNamed(AppRoutes.meetups),
              ),
              const SizedBox(height: 10),
              _buildInsightItem(
                context: context,
                title: "BNCI Connections",
                subtitle: "Manage your referral network & connections",
                iconPath: AppIcons.connections,
                onTap: () => context.pushNamed(AppRoutes.connections),
              ),
              if (!showMonitor) ...[
                const SizedBox(height: 10),
                _buildInsightItem(
                  context: context,
                  title: "Attendance",
                  subtitle: "View check-in logs and attendance history",
                  iconPath: AppIcons.calender,
                  onTap: () => context.pushNamed(AppRoutes.attendance),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildInsightItem({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String iconPath,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                iconPath,
                height: 18,
                width: 18,
                colorFilter: const ColorFilter.mode(
                  AppColors.primary,
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColors.darkGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFF94A3B8),
              size: 12,
            ),
          ],
        ),
      ),
    );
  }
}
