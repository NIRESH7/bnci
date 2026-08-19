import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/visitors_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/home/home.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class Visitors extends StatefulWidget {
  const Visitors({super.key});

  @override
  State<Visitors> createState() => _VisitorsState();
}

class _VisitorsState extends State<Visitors> {
  late HomeController homeController;
  final ValueNotifier<bool> loadingNotifier = ValueNotifier(true);

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getVisitors();
    });
    super.initState();
  }

  Future<void> getVisitors() async {
    final response = await homeController.getVisitors();
    loadingNotifier.value = false;
    if (response.status == Status.ERROR) {
      if (!mounted) return;
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: GenericColors.lightBgColor,
        appBar: ActionBar(
          title: 'Guest',
          isHome: true,
        ),
        body: Builder(
          builder: (context) {
            switch (homeController.visitorsData.status) {
              case Status.INITIAL:
                return CustomLoadingIndicator();
              case Status.LOADING:
                return CustomLoadingIndicator();
              case Status.COMPLETED:
                return ValueListenableBuilder(
                  valueListenable: loadingNotifier,
                  builder: (context, isLoading, _) {
                    if (isLoading) {
                      return const SizedBox(height: 5);
                    }
 
                    final visitorsData = homeController.visitorsData.data ?? [];
 
                    if (visitorsData.isEmpty) {
                      return RefreshIndicator(
                        onRefresh: () async {
                          await homeController.getVisitors();
                        },
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 300),
                            Center(child: NoDataText(title: 'No data found')),
                          ],
                        ),
                      );
                    }
 
                    return RefreshIndicator(
                      onRefresh: () async {
                        await homeController.getVisitors();
                      },
                      child: ListView.builder(
                        itemCount: visitorsData.length,
                        padding: const EdgeInsets.all(15),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return VisitorContainer(
                            index: index,
                            onTap: () async {
                              await showVisitorBottomSheet(
                                visitorsData: visitorsData[index],
                              );
                            },
                            visitorsData: visitorsData[index],
                          );
                        },
                      ),
                    );
                  },
                );
              case Status.ERROR:
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: CustomErrorTextWidget(
                    title: '${homeController.visitorsData.message}',
                  ),
                );
            }
          },
        ),
        floatingActionButton: GestureDetector(
          onTap: () => context.pushNamed(AppRoutes.addVisitor),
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

  Future<void> _confirmDelete(BuildContext sheetContext, int visitorId) async {
    final screenContext = context;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.scaffoldBackground,
          title: Text(
            'Delete Guest',
            style: GoogleFonts.inter(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to delete this guest?',
            style: GoogleFonts.inter(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(color: AppColors.darkGrey),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                Navigator.pop(sheetContext);
                
                final response = await homeController.deleteVisitor(visitorId: visitorId);
                if (!screenContext.mounted) return;
                
                if (response.status == Status.COMPLETED) {
                  CustomToast.show(screenContext, title: 'Guest deleted successfully');
                  getVisitors();
                } else {
                  ExceptionHandler.handleUiException(
                    context: screenContext,
                    status: response.status,
                    message: response.message,
                  );
                }
              },
              child: Text(
                'Delete',
                style: GoogleFonts.inter(color: GenericColors.darkRed),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<dynamic> showVisitorBottomSheet({required VisitorsData visitorsData}) async {
    final isInactive = visitorsData.status?.toLowerCase() == 'inactive';

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.only(top: 10, bottom: 20),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pull Handle
              Container(
                height: 4,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 16),

              // Header Row: Title & Action buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      'Guest Details',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    const Spacer(),
                    // Edit Button
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        context.pushNamed(
                          AppRoutes.addVisitor,
                          extra: visitorsData,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFEFF6FF), // Soft Blue
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          color: Color(0xFF2563EB),
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Delete Button
                    GestureDetector(
                      onTap: () {
                        _confirmDelete(context, visitorsData.id ?? 0);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFEF2F2), // Soft Red
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFDC2626),
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Close Button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F5F9), // Soft Slate
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF64748B),
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Divider(color: Color(0xFFF1F5F9), height: 1),

              // Scrollable Details List
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Basic Info Cards Group
                      _buildModernDetailRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Guest Name',
                        value: visitorsData.visitorName?.capitalize() ?? '',
                      ),
                      _buildModernDetailRow(
                        icon: Icons.mail_outline_rounded,
                        label: 'Email',
                        value: visitorsData.email ?? '',
                      ),
                      _buildModernDetailRow(
                        icon: Icons.phone_outlined,
                        label: 'Mobile',
                        value: visitorsData.mobileNumber ?? '',
                      ),
                      _buildModernDetailRow(
                        icon: Icons.business_outlined,
                        label: 'Company',
                        value: visitorsData.companyName?.capitalize() ?? '',
                      ),
                      _buildModernDetailRow(
                        icon: Icons.badge_outlined,
                        label: 'Designation',
                        value: visitorsData.designation?.capitalize() ?? '',
                      ),
                      _buildModernDetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Visited Place',
                        value: visitorsData.visitedPlace?.capitalize() ?? '',
                      ),
                      _buildModernDetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Visited Date',
                        value: visitorsData.visitDate ?? '',
                      ),
                      
                      // Status Row styled as Badge
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, size: 20, color: Color(0xFF64748B)),
                            const SizedBox(width: 12),
                            Text(
                              'Status',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isInactive ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                visitorsData.status?.capitalize() ?? '',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isInactive ? const Color(0xFFDC2626) : const Color(0xFF059669),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF64748B)),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
          const Spacer(),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class VisitorContainer extends StatelessWidget {
  const VisitorContainer({
    super.key,
    required this.onTap,
    required this.visitorsData,
    required this.index,
  });

  final VisitorsData visitorsData;
  final VoidCallback onTap;
  final int index;

  String _getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return 'G';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length > 1 && parts[1].isNotEmpty) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _getInitials(visitorsData.visitorName);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: GenericColors.borderGrey,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left Avatar with Initials
            Container(
              height: 36,
              width: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLightBg,
              ),
              child: Center(
                child: Text(
                  initials,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Middle Content: Name, Designation & Company
            Expanded(
              child: Builder(
                builder: (context) {
                  final String design = (visitorsData.designation?.trim().isNotEmpty == true
                          ? visitorsData.designation
                          : (visitorsData.visitorDesignation?.trim().isNotEmpty == true
                              ? visitorsData.visitorDesignation
                              : "Guest"))!
                      .capitalize();

                  final String company = (visitorsData.companyName?.trim().isNotEmpty == true
                          ? visitorsData.companyName
                          : (visitorsData.visitedPlace?.trim().isNotEmpty == true
                              ? visitorsData.visitedPlace
                              : "Independent"))!
                      .capitalize();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visitorsData.visitorName?.capitalize() ?? '',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$design • $company',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.darkGrey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  );
                }
              ),
            ),
            const SizedBox(width: 8),

            // Right Side: Date and Call Button
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  visitorsData.visitDate ?? '',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColors.darkGrey,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: GenericColors.lightGreen,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: SvgPicture.asset(
                    AppIcons.call,
                    height: 12,
                    colorFilter: const ColorFilter.mode(
                      GenericColors.darkGreen,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class VisitorRowListTile extends StatelessWidget {
  const VisitorRowListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.data,
  });

  final String icon, title, data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            height: 24,
            width: 24,
            colorFilter: ColorFilter.mode(
              AppColors.darkText,
              BlendMode.srcIn,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: HeaderTextBlack(
              title: title,
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          Expanded(
            child: BodyTextColors(
              title: data,
              fontSize: 16,
              color: data == "inactive" ? Colors.red : AppColors.darkGrey,
              fontWeight: FontWeight.w400,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          )
        ],
      ),
    );
  }
}
