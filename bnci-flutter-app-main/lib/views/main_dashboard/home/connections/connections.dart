import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_bottoms.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_containers.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_search_field.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class Connections extends StatefulWidget {
  const Connections({super.key});

  @override
  State<Connections> createState() => _ConnectionsState();
}

class _ConnectionsState extends State<Connections> {
  late HomeController homeController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.setConnectionTabIndex(0);
      homeController.setConnectionStatus("");
      homeController.setFilterValue(Keys.thisMonth);
    });
    super.initState();
  }

  Future<void> getConnections() async {
    final response = await homeController.getConnections();
    if (!mounted) return;
    if (response.status != Status.COMPLETED) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> getStatusConnections({required String status}) async {
    final response = await homeController.getStatusConnections(status: status);
    if (!mounted) return;
    if (response.status != Status.COMPLETED) {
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
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(
          title: 'Connections',
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  context.pushNamed(AppRoutes.addConnection);
                },
                icon: Container(
                  decoration: BoxDecoration(
                    color: GenericColors.backButtonBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ),
              // CustomPopupMenuButton(
              //   isNotFilter: true,
              //   items: [
              //     PopupMenuItemData(
              //       title: 'Not yet reacted',
              //       value: 'pending',
              //       isChecked: homeController.connectionStatus == 'pending',
              //       onTap: () async {
              //         homeController.setConnectionStatus('pending');
              //         await getStatusConnections(status: "pending");
              //       },
              //     ),
              //     PopupMenuItemData(
              //       title: 'Business Success',
              //       value: 'accept',
              //       isChecked: homeController.connectionStatus == 'accept',
              //       onTap: () async {
              //         homeController.setConnectionStatus('accept');
              //         await getStatusConnections(status: "accept");
              //       },
              //     ),
              //     PopupMenuItemData(
              //       title: 'Rejected',
              //       value: 'reject',
              //       isChecked: homeController.connectionStatus == 'reject',
              //       onTap: () async {
              //         homeController.setConnectionStatus('reject');
              //         await getStatusConnections(status: "reject");
              //       },
              //     ),
              //   ],
              // ),
              CustomPopupMenuButton(
                items: [
                  PopupMenuItemData(
                    title: 'This Week',
                    value: '/${Keys.thisWeek}',
                    isChecked: homeController.selectedFilterValue ==
                        '/${Keys.thisWeek}',
                    onTap: () {
                      homeController.setFilterValue(Keys.thisWeek);
                    },
                  ),
                  PopupMenuItemData(
                    title: 'This Month',
                    value: '/${Keys.thisMonth}',
                    isChecked: homeController.selectedFilterValue ==
                        '/${Keys.thisMonth}',
                    onTap: () {
                      homeController.setFilterValue(Keys.thisMonth);
                    },
                  ),
                  PopupMenuItemData(
                    title: 'Last Six Month',
                    value: '/${Keys.lastSixMonth}',
                    isChecked: homeController.selectedFilterValue ==
                        '/${Keys.lastSixMonth}',
                    onTap: () {
                      homeController.setFilterValue(Keys.lastSixMonth);
                    },
                  ),
                  PopupMenuItemData(
                    title: 'All Time',
                    value: '/${Keys.allTime}',
                    isChecked: homeController.selectedFilterValue ==
                        '/${Keys.allTime}',
                    onTap: () {
                      homeController.setFilterValue(Keys.allTime);
                    },
                  ),
                ],
              )
            ],
          ),
        ),
        body: ConnectionsView(),
      ),
    );
  }
}

class ConnectionsView extends StatefulWidget {
  const ConnectionsView({super.key});

  @override
  State<ConnectionsView> createState() => _ConnectionsViewState();
}

class _ConnectionsViewState extends State<ConnectionsView> {
  late HomeController homeController;
  late TextEditingController searchController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    searchController = TextEditingController();
    searchController.addListener(() {
      _filterConnections(searchController.text);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getConnections();
    });
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    searchController.dispose();
    super.dispose();
  }

  Future<void> _getConnections() async {
    final response = await homeController.getConnections();
    if (!mounted) return;
    if (response.status != Status.COMPLETED) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  void _filterConnections(String query) {
    homeController.filterConnections(query);
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return ListView(
      padding: EdgeInsets.all(15),
      children: [
        const SizedBox(height: 10),
        CustomSearchField(
          controller: searchController,
          hintText: 'Search for Members',
          onChanged: (value) {
            _filterConnections(value);
          },
        ),
        SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  homeController.setConnectionTabIndex(0);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: homeController.connectionTabIndex == 0
                        ? AppColors.primary
                        : GenericColors.backButtonBgColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: BodyTextColors(
                      title: "Given",
                      color: homeController.connectionTabIndex == 0
                          ? AppColors.lightText
                          : AppColors.darkText,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  homeController.setConnectionTabIndex(1);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: homeController.connectionTabIndex == 1
                        ? AppColors.primary
                        : GenericColors.backButtonBgColor,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: BodyTextColors(
                      title: "Received",
                      color: homeController.connectionTabIndex == 1
                          ? AppColors.lightText
                          : AppColors.darkText,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ShowResultText(
                title: homeController.businessFilterTitle,
              ),
            ),
            TextButton(
              onPressed: () {
                homeController.setConnectionStatus("");
                homeController.setConnectionTabIndex(0);
                homeController.setFilterValue(Keys.allTime);
                _getConnections();
              },
              child: BodyTextColors(
                title: 'Refresh',
                fontSize: 13,
                color: GenericColors.darkRed,
                fontWeight: FontWeight.w600,
              ),
            )
          ],
        ),
        Builder(builder: (context) {
          switch (homeController.connectionsData.status) {
            case Status.LOADING:
              return Padding(
                padding: const EdgeInsets.only(
                  top: 150,
                ),
                child: CustomLoadingIndicator(),
              );
            case Status.COMPLETED:
              if (homeController.filteredConnections.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 150),
                  child: NoDataText(title: 'No data found'),
                );
              } else {
                return ListView.builder(
                  itemCount: homeController.filteredConnections.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final connection =
                        homeController.filteredConnections[index];
                    return Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            BusinessOverviewBottomSheets()
                                .showConnectionBottomSheet(
                              context,
                              connections: connection,
                            );
                          },
                          child: ConnectionContainer(
                            referringMemberDetails:
                                connection.referingMemberDetails ??
                                    ReferingMemberDetails(),
                            referredToMemberDetails:
                                connection.referedToMemberDetails ??
                                    ReferedToMemberDetails(),
                          ),
                        ),
                        Divider(color: GenericColors.backButtonBgColor)
                      ],
                    );
                  },
                );
              }
            case Status.ERROR:
              return Padding(
                padding: const EdgeInsets.only(top: 150),
                child: CustomErrorTextWidget(
                  title: '${homeController.connectionsData.message}',
                ),
              );
            default:
              return Padding(
                padding: const EdgeInsets.only(top: 150),
                child: NoDataText(title: 'No data found'),
              );
          }
        }),
      ],
    );
  }
}
