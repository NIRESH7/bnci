import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/visitors_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/visitors/visitors.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_drop_downs.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_search_field.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_tabbar.dart';

class Guests extends StatefulWidget {
  const Guests({super.key});

  @override
  State<Guests> createState() => _GuestsState();
}

class _GuestsState extends State<Guests> {
  late HomeController homeController;
  late TextEditingController searchController;

  List<VisitorsData> _filteredVisitors = [];

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getVisitors();
    });
    super.initState();
  }

  Future<void> getVisitors() async {
    final response = await homeController.getVisitors();
    if (response.status == Status.COMPLETED) {
      _filteredVisitors = homeController.visitorsData.data ?? [];
      setState(() {});
    }
    if (response.status == Status.ERROR) {
      if (!mounted) return;
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  void _filterVisitors(String query) {
    final allVisitors = homeController.visitorsData.data ?? [];

    if (query.isEmpty) {
      _filteredVisitors = allVisitors;
    } else {
      _filteredVisitors = allVisitors.where((visitor) {
        final name = visitor.visitorName?.toLowerCase() ?? '';
        final designation = visitor.designation?.toLowerCase() ?? '';
        final company = visitor.visitedPlace?.toLowerCase() ?? '';
        final mobile = visitor.mobileNumber ?? '';
        final email = visitor.email?.toLowerCase() ?? '';

        return name.contains(query.toLowerCase()) ||
            designation.contains(query.toLowerCase()) ||
            company.contains(query.toLowerCase()) ||
            mobile.contains(query) ||
            email.contains(query.toLowerCase());
      }).toList();
    }

    setState(() {});
  }

  @override
  void dispose() {
    // TODO: implement dispose
    searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddGuest() async {
    await context.pushNamed(AppRoutes.addVisitor);
    if (!mounted) return;
    await getVisitors();
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: GenericColors.lightBgColor,
        appBar: ActionBar(title: 'Guests'),
        body: Builder(
          builder: (context) {
            switch (homeController.visitorsData.status) {
              case Status.INITIAL:
                return CustomLoadingIndicator();
              case Status.LOADING:
                return CustomLoadingIndicator();
              case Status.COMPLETED:
                final visitorsData = _filteredVisitors;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: CustomSearchField(
                        controller: searchController,
                        hintText: 'Search guests...',
                        onChanged: _filterVisitors,
                      ),
                    ),
                    Expanded(
                      child: visitorsData.isEmpty
                          ? const NoDataText(title: 'No guests yet')
                          : ListView.builder(
                              itemCount: visitorsData.length,
                              padding: const EdgeInsets.fromLTRB(15, 15, 15, 24),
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
                    ),
                  ],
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
        bottomNavigationBar: Material(
          color: Colors.white,
          elevation: 8,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _openAddGuest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Add Guest',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, int visitorId) async {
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
                Navigator.pop(context);
                
                final response = await homeController.deleteVisitor(visitorId: visitorId);
                
                if (response.status == Status.COMPLETED) {
                  CustomToast.show(context, title: 'Guest deleted successfully');
                  getVisitors();
                } else {
                  ExceptionHandler.handleUiException(
                    context: context,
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

  Future<dynamic> showVisitorBottomSheet(
      {required VisitorsData visitorsData}) async {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return BottomSheetContainer(
          actions: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
                context.pushNamed(
                  AppRoutes.addVisitor,
                  extra: visitorsData,
                );
              },
              child: const Icon(
                Icons.edit_outlined,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 15),
            InkWell(
              onTap: () {
                _confirmDelete(context, visitorsData.id ?? 0);
              },
              child: const Icon(
                Icons.delete_outline_rounded,
                color: GenericColors.darkRed,
                size: 22,
              ),
            ),
          ],
          children: [
            VisitorRowListTile(
              icon: AppIcons.profile,
              title: 'Guest Name',
              data: visitorsData.visitorName?.capitalize() ?? '',
            ),
            VisitorRowListTile(
              icon: AppIcons.designation,
              title: 'Designation',
              data: visitorsData.visitorDesignation?.capitalize() ?? '',
            ),
            VisitorRowListTile(
              icon: AppIcons.businessHome,
              title: 'Business Company',
              data: visitorsData.visitedPlace?.capitalize() ?? '',
            ),
            VisitorRowListTile(
              icon: AppIcons.call,
              title: 'Mobile',
              data: visitorsData.mobileNumber ?? '',
            ),
            VisitorRowListTile(
              icon: AppIcons.mailOutline,
              title: 'Email',
              data: visitorsData.email ?? '',
            ),
          ],
        );
      },
    );
  }
}
