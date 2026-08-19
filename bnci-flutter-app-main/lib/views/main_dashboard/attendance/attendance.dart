import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/model/attendnance_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/navigation/attendance_monitor_navigation.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_date_picker.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class Attendance extends StatefulWidget {
  const Attendance({super.key});

  @override
  State<Attendance> createState() => _AttendanceState();
}

class _AttendanceState extends State<Attendance> {
  late AuthController authController;
  String _logPeriodFilter = 'all';
  DateTime? _selectedDay;

  String _normalizedRole(String? role) {
    return role?.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ') ?? '';
  }

  @override
  void initState() {
    authController = context.read<AuthController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileController>().getProfile();
      authController.getAttendanceLog();
    });
    super.initState();
  }

  Widget _buildAttendanceMonitorBanner(BuildContext context) {
    return GestureDetector(
      onTap: () => AttendanceMonitorNavigation.openChapters(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const Icon(Icons.fact_check_rounded, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Attendance Monitor',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tap to mark present/absent for your assigned chapters',
                    style: TextStyle(fontSize: 12, color: AppColors.darkGrey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  List<AttendanceData> _filteredAttendance(List<AttendanceData> attendance) {
    Iterable<AttendanceData> result = attendance;

    if (_selectedDay != null) {
      final day = _selectedDay!;
      result = result.where((entry) {
        final parsed = _parseAttendanceDate(entry.date);
        if (parsed == null) return false;
        return parsed.year == day.year &&
            parsed.month == day.month &&
            parsed.day == day.day;
      });
      return result.toList();
    }

    if (_logPeriodFilter == 'all') return attendance;

    final now = DateTime.now();
    final cutoff = _logPeriodFilter == 'month'
        ? DateTime(now.year, now.month, 1)
        : DateTime(now.year, now.month - 5, now.day);

    return attendance.where((entry) {
      final parsed = _parseAttendanceDate(entry.date);
      if (parsed == null) return true;
      return !parsed.isBefore(cutoff);
    }).toList();
  }

  DateTime? _parseAttendanceDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    for (final pattern in ['dd-MM-yyyy', 'yyyy-MM-dd', 'dd/MM/yyyy']) {
      try {
        return DateFormat(pattern).parseStrict(raw.trim());
      } catch (_) {}
    }
    return DateTime.tryParse(raw.trim());
  }

  void _showLogPeriodSheet() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Filter attendance logs'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _periodOption('all', 'All time'),
            _periodOption('month', 'This month'),
            _periodOption('6months', 'Last 6 months'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month_outlined,
                  color: AppColors.primary),
              title: const Text('Pick a date'),
              onTap: () async {
                Navigator.pop(ctx);
                final picked = await CustomDatePicker().selectCustomDate(
                  context,
                  firstDateTime: DateTime(2020),
                );
                if (picked != null && mounted) {
                  setState(() {
                    _selectedDay =
                        DateTime(picked.year, picked.month, picked.day);
                    _logPeriodFilter = 'all';
                  });
                  CustomToast.show(
                    context,
                    title:
                        'Showing ${DateFormat('dd MMM yyyy').format(picked)}',
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodOption(String value, String label) {
    final selected = _logPeriodFilter == value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: selected ? AppColors.primary : const Color(0xFF94A3B8),
      ),
      title: Text(label),
      onTap: () {
        setState(() {
          _logPeriodFilter = value;
          _selectedDay = null;
        });
        Navigator.pop(context);
        CustomToast.show(context, title: 'Showing $label');
      },
    );
  }

  void _showAttendanceRateDetails({
    required int totalDays,
    required int presentDays,
    required int absentDays,
    required int substituteDays,
    required String attendanceRate,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Attendance rate'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rate: $attendanceRate',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text('Present: $presentDays'),
            Text('Absent: $absentDays'),
            Text('Substitute: $substituteDays'),
            Text('Total logs: $totalDays'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsRow() {
    final attendance = authController.attendanceData.data ?? [];
    final filtered = _filteredAttendance(attendance);
    final int totalDays = filtered.length;
    final int presentDays = filtered
        .where((d) => d.attendingStatus?.toLowerCase() == 'present')
        .length;
    final int absentDays = filtered
        .where((d) => d.attendingStatus?.toLowerCase() == 'absent')
        .length;
    final int substituteDays = filtered
        .where((d) => d.attendingStatus?.toLowerCase() == 'substitute')
        .length;
    final String attendanceRate = totalDays > 0
        ? '${(presentDays / totalDays * 100).toStringAsFixed(0)}%'
        : '0%';

    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            title: 'TOTAL LOGS',
            value: '$totalDays Days',
            icon: Icons.calendar_today_outlined,
            onTap: _showLogPeriodSheet,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            title: 'ATTENDANCE RATE',
            value: attendanceRate,
            icon: Icons.analytics_outlined,
            onTap: () => _showAttendanceRateDetails(
              totalDays: totalDays,
              presentDays: presentDays,
              absentDays: absentDays,
              substituteDays: substituteDays,
              attendanceRate: attendanceRate,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: MouseRegion(
        cursor: onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(
              color: const Color(0xFFF1F5F9),
              width: 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    icon,
                    color: AppColors.primary.withValues(alpha: 0.7),
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: const Color(0xFF94A3B8),
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (buttonText.isNotEmpty) ...[
              const SizedBox(height: 28),
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    buttonText,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    authController = context.watch<AuthController>();
    final profileController = context.watch<ProfileController>();
    final userRole = _normalizedRole(profileController.profileData.data?.role);
    final isAttendanceMonitor = authController.isAttendanceMonitor ||
        profileController.profileData.data?.isAttendanceMonitor == true ||
        userRole == 'attendancemonitor';
    final canScan = userRole == 'presence coordinator' ||
        userRole == 'president' ||
        userRole == 'vice president';

    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: const ActionBar(
          title: 'Attendance',
        ),
        body: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            children: [
              if (isAttendanceMonitor) ...[
                _buildAttendanceMonitorBanner(context),
                const SizedBox(height: 12),
              ],
              _buildMetricsRow(),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    child: Builder(builder: (context) {
                      switch (authController.attendanceData.status) {
                        case Status.INITIAL:
                        case Status.LOADING:
                          return const CustomLoadingIndicator();
                        case Status.COMPLETED:
                          final attendance = _filteredAttendance(
                            authController.attendanceData.data ?? [],
                          );
                          if (attendance.isEmpty) {
                            return _buildEmptyState(
                              title: 'No attendance logs',
                              subtitle: canScan
                                  ? 'Mark your chapter members\' attendance for today\'s meeting.'
                                  : 'Your attendance history will appear here once recorded. (Role: "$userRole")',
                              buttonText: canScan ? 'Mark Attendance' : '',
                              onTap: () {
                                if (canScan) {
                                  context.pushNamed(AppRoutes.markAttendance);
                                }
                              },
                              icon: Icons.fact_check_rounded,
                            );
                          }
                          return ListView.separated(
                            itemCount: attendance.length,
                            padding: const EdgeInsets.all(20),
                            separatorBuilder: (context, index) =>
                                const Divider(
                              height: 1,
                              color: Color(0xFFF1F5F9),
                            ),
                            itemBuilder: (context, index) {
                              return AttendanceLogsContainer(
                                attendanceData: attendance[index],
                              );
                            },
                          );
                        case Status.ERROR:
                          return CustomErrorTextWidget(
                            title: '${authController.attendanceData.message}',
                          );
                      }
                    }),
                  ),
                ),
              )
            ],
          ),
        ),
        floatingActionButton: canScan
            ? FloatingActionButton.extended(
                onPressed: () {
                  context.pushNamed(AppRoutes.markAttendance);
                },
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 2,
                icon: const Icon(Icons.fact_check_rounded),
                label: const Text(
                  'Mark Attendance',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              )
            : null,
      ),
    );
  }
}

class AttendanceLogsContainer extends StatelessWidget {
  const AttendanceLogsContainer({super.key, required this.attendanceData});

  final AttendanceData attendanceData;

  @override
  Widget build(BuildContext context) {
    final status = attendanceData.attendingStatus?.toLowerCase() ?? '';
    final isPresent = status == 'present';
    final isSubstitute = status == 'substitute';
    final subName = attendanceData.substituteDetails?.name?.trim();
    final subPhone = attendanceData.substituteDetails?.phoneNumber?.trim();

    Color iconBg;
    Color iconColor;
    IconData iconData;
    Color badgeBg;
    Color badgeText;
    String badgeLabel;
    String subtitle;

    if (isSubstitute) {
      iconBg = const Color(0xFFF3E8FF);
      iconColor = const Color(0xFF9333EA);
      iconData = Icons.person_outline_rounded;
      badgeBg = const Color(0xFFEDE9FE);
      badgeText = const Color(0xFF6B21A8);
      badgeLabel = 'Substitute';
      if (subName != null && subName.isNotEmpty) {
        subtitle = '$subName attended as sub for you';
        if (subPhone != null && subPhone.isNotEmpty) {
          subtitle += ' · $subPhone';
        }
      } else {
        subtitle = 'A substitute attended for you';
      }
    } else if (isPresent) {
      iconBg = const Color(0xFFECFDF5);
      iconColor = const Color(0xFF059669);
      iconData = Icons.check_circle_outline_rounded;
      badgeBg = const Color(0xFFD1FAE5);
      badgeText = const Color(0xFF065F46);
      badgeLabel = attendanceData.attendingStatus?.capitalize() ?? 'Present';
      subtitle = 'Checked in at ${attendanceData.checkIn ?? '--:--'}';
    } else {
      iconBg = const Color(0xFFFEF2F2);
      iconColor = const Color(0xFFDC2626);
      iconData = Icons.cancel_outlined;
      badgeBg = const Color(0xFFFEE2E2);
      badgeText = const Color(0xFF991B1B);
      badgeLabel = attendanceData.attendingStatus?.capitalize() ?? '';
      subtitle = 'Checked in at ${attendanceData.checkIn ?? '--:--'}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              iconData,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  attendanceData.date ?? "",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF64748B),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              badgeLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: badgeText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
