import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bnci/model/profile_data_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/views/auth_screens/login.dart';
import 'package:bnci/views/auth_screens/otp_screen.dart';
import 'package:bnci/views/auth_screens/password_screen.dart';
import 'package:bnci/views/auth_screens/splash_screen.dart';
import 'package:bnci/views/main_dashboard/attendance/scan_for_checkin.dart';
import 'package:bnci/views/main_dashboard/attendance/attendance.dart';
import 'package:bnci/views/main_dashboard/attendance/mark_attendance.dart';
import 'package:bnci/views/main_dashboard/attendance/attendance_monitor_chapters.dart';
import 'package:bnci/views/main_dashboard/attendance/attendance_monitor_roster.dart';
import 'package:bnci/model/attendance_monitor_model.dart';
import 'package:bnci/views/main_dashboard/home/reports/reports_hub.dart';
import 'package:bnci/views/main_dashboard/home/about_ubc.dart';
import 'package:bnci/views/main_dashboard/home/appreciation/add_appreciation.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/business_overview.dart';
import 'package:bnci/views/main_dashboard/home/business_received/business_received.dart';
import 'package:bnci/views/main_dashboard/home/connections/add_connection.dart';
import 'package:bnci/views/main_dashboard/home/connections/connections.dart';
import 'package:bnci/views/main_dashboard/home/event/event_details.dart';
import 'package:bnci/views/main_dashboard/home/event/events.dart';
import 'package:bnci/views/main_dashboard/home/make_payment.dart';
import 'package:bnci/views/main_dashboard/home/meetups/add_meetup.dart';
import 'package:bnci/views/main_dashboard/home/meetups/meetups.dart';
import 'package:bnci/views/main_dashboard/home/members/chapter_list.dart';
import 'package:bnci/views/main_dashboard/home/members/chapter_profile_info.dart';
import 'package:bnci/views/main_dashboard/home/members/members_chapter.dart';
import 'package:bnci/views/main_dashboard/home/notifications.dart';
import 'package:bnci/views/main_dashboard/home/presentation/add_presentation.dart';
import 'package:bnci/views/main_dashboard/home/team_call/add_team_call.dart';
import 'package:bnci/views/main_dashboard/home/testimonials/add_testimonial.dart';
import 'package:bnci/views/main_dashboard/home/testimonials/testimonials.dart';
import 'package:bnci/views/main_dashboard/home/training/add_training.dart';
import 'package:bnci/views/main_dashboard/main_dashboard.dart';
import 'package:bnci/views/main_dashboard/profile/edit_business_info.dart';
import 'package:bnci/views/main_dashboard/profile/edit_personal_info.dart';
import 'package:bnci/views/main_dashboard/home/appreciation/appreciation.dart';
import 'package:bnci/views/main_dashboard/visitors/add_visitors.dart';
import 'package:bnci/views/main_dashboard/visitors/guests.dart';
import 'package:bnci/model/visitors_model.dart';
import 'package:bnci/views/onboard/onboard_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: AppRoutes.splashScreen,
        builder: (context, state) => SplashScreen(key: UniqueKey()),
      ),
      GoRoute(
        path: '/onboard_screen',
        name: AppRoutes.onboardScreen,
        builder: (context, state) => OnboardScreen(),
      ),
      GoRoute(
        path: '/login',
        name: AppRoutes.login,
        builder: (context, state) => Login(),
        routes: [
          GoRoute(
            path: '/otp_screen',
            name: AppRoutes.otpScreen,
            builder: (context, state) => OtpScreen(),
          ),
          GoRoute(
            path: '/new_password_screen',
            name: AppRoutes.newPasswordScreen,
            builder: (context, state) => PasswordScreen(
              isForgotPassword:
                  state.uri.queryParameters['forgot'] == 'true' ||
                  state.extra == true,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/main_dashboard',
        name: AppRoutes.mainDashboard,
        builder: (context, state) => MainDashboard(),
        routes: [
          GoRoute(
            path: '/events',
            name: AppRoutes.events,
            builder: (context, state) => Events(),
            routes: [
              GoRoute(
                path: '/event_detail',
                name: AppRoutes.eventDetail,
                builder: (context, state) =>
                    EventDetails(eventId: state.extra as int),
              ),
            ],
          ),
          GoRoute(
            path: '/reports_hub',
            name: AppRoutes.reportsHub,
            builder: (context, state) => const ReportsHubScreen(),
          ),
          GoRoute(
            path: '/add_visitor',
            name: AppRoutes.addVisitor,
            builder: (context, state) => AddVisitors(
              visitorToEdit: state.extra as VisitorsData?,
            ),
          ),
          GoRoute(
            path: '/add_appreciation',
            name: AppRoutes.addAppreciation,
            builder: (context, state) => AddAppreciation(),
          ),
          GoRoute(
            path: '/notifications',
            name: AppRoutes.notifications,
            builder: (context, state) => Notifications(),
          ),
          GoRoute(
            path: '/about_ubc',
            name: AppRoutes.aboutUbc,
            builder: (context, state) => const AboutUbc(),
          ),
          GoRoute(
            path: '/members_chapter',
            name: AppRoutes.membersChapter,
            builder: (context, state) {
              final extra = state.extra;
              int tab = 0;
              if (extra is int) {
                tab = extra;
              } else if (extra is Map && extra['tab'] is int) {
                tab = extra['tab'] as int;
              }
              return MembersChapter(initialTab: tab);
            },
            routes: [
              GoRoute(
                path: '/chapter_list',
                name: AppRoutes.chapterList,
                builder: (context, state) {
                  final data = state.extra as Map<String, dynamic>;
                  return ChapterList(
                    chapterId: data['id'] as int,
                    title: data['name'] as String,
                  );
                },
              ),
              GoRoute(
                path: '/member_profile_info',
                name: AppRoutes.chapterProfileInfo,
                builder: (context, state) => ChapterProfileInfo(
                  memberId: state.extra as int,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/meetups',
            name: AppRoutes.meetups,
            builder: (context, state) => AllMeetups(),
            routes: [
              GoRoute(
                path: '/add_meetup',
                name: AppRoutes.addMeetup,
                builder: (context, state) => AddMeetup(),
              ),
            ],
          ),
          GoRoute(
            path: '/connections',
            name: AppRoutes.connections,
            builder: (context, state) => Connections(),
          ),
          GoRoute(
            path: '/business_received',
            name: AppRoutes.businessReceived,
            builder: (context, state) => BusinessReceived(),
          ),
          GoRoute(
            path: '/testimonials',
            name: AppRoutes.testimonials,
            builder: (context, state) => Testimonials(),
          ),
          GoRoute(
            path: '/business_overview',
            name: AppRoutes.businessOverview,
            builder: (context, state) => BusinessOverview(),
          ),
          GoRoute(
            path: '/scan_for_check_in',
            name: AppRoutes.scanForCheckIn,
            builder: (context, state) => ScanForCheckIn(),
          ),
          GoRoute(
            path: '/edit_personal_info',
            name: AppRoutes.editPersonalInfo,
            builder: (context, state) => EditPersonalInfo(
              profileData: state.extra as ProfileData,
            ),
          ),
          GoRoute(
            path: '/edit_business_info',
            name: AppRoutes.editBusinessInfo,
            builder: (context, state) => EditBusinessInfo(
              profileData: state.extra as ProfileData,
            ),
          ),
          GoRoute(
            path: '/payment',
            name: AppRoutes.payment,
            builder: (context, state) => MakePayment(),
          ),
          GoRoute(
            path: '/add_connection',
            name: AppRoutes.addConnection,
            builder: (context, state) => AddConnection(),
          ),
          GoRoute(
            path: '/add_testimonial',
            name: AppRoutes.addTestimonial,
            builder: (context, state) => AddTestimonial(),
          ),
          GoRoute(
            path: '/add_training',
            name: AppRoutes.addTraining,
            builder: (context, state) {
              return AddTraining(
                eventId: state.extra as int,
              );
            },
          ),
          GoRoute(
            path: '/add_team_call',
            name: AppRoutes.addTeamCall,
            builder: (context, state) => AddTeamCall(),
          ),
          GoRoute(
            path: '/add_presentation',
            name: AppRoutes.addPresentation,
            builder: (context, state) => AddPresentation(),
          ),
          GoRoute(
            path: '/appreciation',
            name: AppRoutes.appreciation,
            builder: (context, state) => const Appreciation(),
          ),
          GoRoute(
            path: '/guests',
            name: AppRoutes.guests,
            builder: (context, state) => const Guests(),
          ),
          GoRoute(
            path: '/attendance',
            name: AppRoutes.attendance,
            builder: (context, state) => const Attendance(),
          ),
          GoRoute(
            path: '/mark-attendance',
            name: AppRoutes.markAttendance,
            builder: (context, state) => const MarkAttendanceScreen(),
          ),
          GoRoute(
            path: '/attendance-monitor',
            name: AppRoutes.attendanceMonitor,
            builder: (context, state) =>
                const AttendanceMonitorChaptersScreen(),
          ),
          GoRoute(
            path: '/attendance-monitor-roster',
            name: AppRoutes.attendanceMonitorRoster,
            builder: (context, state) {
              final chapter = state.extra as AttendanceMonitorChapter;
              return AttendanceMonitorRosterScreen(chapter: chapter);
            },
          ),
        ],
      ),
    ],
  );
}
