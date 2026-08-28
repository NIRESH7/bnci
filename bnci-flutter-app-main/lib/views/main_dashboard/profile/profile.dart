import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/about_me_viewer.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/utils/storage/session_manager.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_loading_dialogue.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  late ProfileController profileController;

  @override
  void initState() {
    super.initState();
    profileController = context.read<ProfileController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getProfile();
      profileController.getAccessControl();
      profileController.getSubscription();
    });
  }

  Future<void> getProfile() async {
    final response = await profileController.getProfile();
    if (response.status == Status.ERROR) {
      if (!mounted) return;
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  String _displayRoleLabel(String? role, String? fallback) {
    final value = (role ?? fallback ?? '').trim();
    if (value.isEmpty || value.toLowerCase() == 'member') {
      return '';
    }
    return value
        .split(RegExp(r'\s+'))
        .map((word) => word.isEmpty ? word : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  DateTime? _parseMembershipDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final value = raw.trim();
    for (final pattern in [
      'yyyy-MM-dd',
      'dd-MM-yyyy',
      'dd/MM/yyyy',
      'dd-MMM-yyyy',
    ]) {
      try {
        return DateFormat(pattern).parseStrict(value);
      } catch (_) {}
    }
    return DateTime.tryParse(value);
  }

  String _formatDate(DateTime date) => DateFormat('dd MMM yyyy').format(date);

  String _formatMembershipDate(String? raw) {
    final parsed = _parseMembershipDate(raw);
    if (parsed == null) {
      return (raw == null || raw.trim().isEmpty) ? '—' : raw.trim();
    }
    return _formatDate(parsed);
  }

  /// Same as admin panel: expiry = last payment date + 1 year.
  DateTime? _membershipExpiry(subscription) {
    final validTo = _parseMembershipDate(subscription?.validTo);
    if (validTo != null) return validTo;
    final paid = _parseMembershipDate(subscription?.lastPaymentDate);
    if (paid == null) return null;
    return DateTime(paid.year + 1, paid.month, paid.day);
  }

  Widget _buildMembershipDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 5),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    profileController = context.watch<ProfileController>();
    final profileData = profileController.profileData.data;
    final accessControl = profileController.accessControlData.data;
    final subscription = profileController.subscriptionData.data;
    final roleLabel = _displayRoleLabel(
      accessControl?.currentRole?.label,
      profileData?.role,
    );
    final expiry = _membershipExpiry(subscription);
    final expiryDate = expiry != null ? _formatDate(expiry) : '—';
    final dueDate = expiry != null
        ? _formatDate(expiry)
        : _formatMembershipDate(subscription?.renewalDate);

    return CustomSafeArea(
      color: AppColors.primary,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Builder(
          builder: (context) {
            switch (profileController.profileData.status) {
              case Status.INITIAL:
              case Status.LOADING:
                return const CustomLoadingIndicator();
              case Status.COMPLETED:
                return Column(
                  children: [
                    // Header Section (Dark Red)
                    Container(
                      width: double.infinity,
                      color: AppColors.primary,
                      padding: const EdgeInsets.fromLTRB(15, 10, 15, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // BNCI Logo & Share Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SvgPicture.asset(
                                AppIcons.bnciLogo,
                                height: 20,
                                colorFilter: const ColorFilter.mode(
                                  Colors.white,
                                  BlendMode.srcIn,
                                ),
                              ),
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      context.pushNamed(
                                        AppRoutes.editPersonalInfo,
                                        extra: profileData,
                                      );
                                    },
                                    child: const Icon(
                                      Icons.edit,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  GestureDetector(
                                    onTap: () {
                                      if (profileData != null) {
                                        final shareText = '''
Name: ${profileData.name ?? ''}
Company: ${profileData.companyName ?? ''}
Designation: ${profileData.designation ?? ''}
Chapter: ${profileData.chapterName?.trim().isNotEmpty == true ? profileData.chapterName : 'No chapter assigned'}
Region: ${profileData.chapterDistrict ?? profileData.businessDistrict ?? profileData.state ?? 'N/A'}
Phone: ${profileData.phoneNumber ?? ''}
Email: ${profileData.emailId ?? ''}
''';
                                        Share.share(shareText);
                                      }
                                    },
                                    child: const Icon(
                                      Icons.share_outlined,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          // Profile ID card: photo left, details right, vertically centered
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                height: 108,
                                width: 88,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: CustomNetworkImage(
                                  imageUrl: profileData?.image ?? '',
                                  emptyMessage: 'No image uploaded',
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Profile Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),
                                    Text(
                                      (profileData?.name?.trim().isNotEmpty == true
                                              ? profileData!.name!
                                              : 'Member')
                                          .capitalize(),
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      profileData?.companyName?.toUpperCase() ?? '',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (roleLabel.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade700,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          roleLabel.toUpperCase(),
                                          style: GoogleFonts.inter(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    Text(
                                      'Personal Details',
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.phone_outlined,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          profileData?.phoneNumber ?? '',
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.mail_outline,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 5),
                                        Expanded(
                                          child: Text(
                                            profileData?.emailId ?? '',
                                            style: GoogleFonts.inter(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.white,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    _buildMembershipDetailRow(
                                      icon: Icons.event_available_outlined,
                                      label: 'Membership Due Date',
                                      value: dueDate,
                                    ),
                                    _buildMembershipDetailRow(
                                      icon: Icons.event_busy_outlined,
                                      label: 'Membership Expiry Date',
                                      value: expiryDate,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                        ],
                      ),
                    ),
                    
                    // Main Content (Grey Background)
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          children: [
                            // Menu Group Container
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              child: Column(
                                children: [

                                  _buildMenuItem(
                                    title: 'Testimonials',
                                    icon: Icons.star_outline,
                                    onTap: () => context.pushNamed(AppRoutes.testimonials),
                                  ),
                                  if ((profileData?.aboutMeDoc ?? '')
                                      .trim()
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    _buildMenuItem(
                                      title: 'View About Me',
                                      icon: Icons.description_outlined,
                                      onTap: () => viewAboutMeDocument(
                                        context: context,
                                        savedPath: profileData?.aboutMeDoc,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  _buildMenuItem(
                                    title: 'Chapter Weekly Meetings',
                                    icon: Icons.groups_outlined,
                                    onTap: () => context.pushNamed(AppRoutes.meetups),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildMenuItem(
                                    title: 'Events',
                                    icon: Icons.event_outlined,
                                    onTap: () => context.pushNamed(AppRoutes.events),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildMenuItem(
                                    title: 'Notifications',
                                    icon: Icons.campaign_outlined,
                                    onTap: () => context.pushNamed(AppRoutes.notifications),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildMenuItem(
                                    title: 'Knowledge Base',
                                    icon: Icons.menu_book_outlined,
                                    onTap: () => context.pushNamed(AppRoutes.aboutUbc),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildMenuItem(
                                    title: 'Chapters',
                                    icon: Icons.people_outline,
                                    onTap: () => context.pushNamed(AppRoutes.membersChapter),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildMenuItem(
                                    title: 'Update Password',
                                    icon: Icons.lock_outline,
                                    onTap: () => context.pushNamed(AppRoutes.newPasswordScreen),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 15),
                            Center(
                              child: SizedBox(
                                width: 120,
                                height: 36,
                                child: OutlinedButton(
                                  onPressed: () {
                                    CustomLoadingDialogue.showCancelDialogue(
                                      context,
                                      title: 'Logout',
                                      submitOnTap: () {
                                        Navigator.pop(context);
                                        SessionManager.clearSession();
                                        context.goNamed(AppRoutes.login);
                                      },
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    padding: EdgeInsets.zero,
                                    side: const BorderSide(
                                      color: AppColors.primary,
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    'Logout',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              case Status.ERROR:
                return CustomErrorTextWidget(
                  title: '${profileController.profileData.message}',
                );
            }
          },
        ),
      ),
    );
  }

  Widget _buildMenuItem({required String title, required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkText,
                  ),
                ),
              ],
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.darkText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

}
