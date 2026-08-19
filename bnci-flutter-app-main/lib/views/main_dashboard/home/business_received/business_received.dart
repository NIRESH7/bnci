import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_bottoms.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_containers.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_loading_dialogue.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_tabbar.dart';

class BusinessReceived extends StatefulWidget {
  const BusinessReceived({super.key});

  @override
  State<BusinessReceived> createState() => _BusinessReceivedState();
}

class _BusinessReceivedState extends State<BusinessReceived>
    with SingleTickerProviderStateMixin {
  late HomeController homeController;
  late TabController tabController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.setFilterValue(Keys.thisMonth);
      homeController.getReceivedBusiness();
    });
    super.initState();
  }

  Future<void> businessStatusUpdate({
    required int id,
    required String status,
  }) async {
    CustomLoadingDialogue.showLoadingDialogue(context);
    final response = await homeController.businessStatusUpdate(
      id: id,
      status: status,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: '${response.data}');
      Navigator.pop(context);
      await homeController.getReceivedBusiness();
    } else {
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
          title: 'Business Received',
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
              CustomPopupMenuButton(
                items: [
              PopupMenuItemData(
                title: 'This Week',
                value: '/${Keys.thisWeek}',
                isChecked:
                    homeController.selectedFilterValue == '/${Keys.thisWeek}',
                onTap: () {
                  homeController.setFilterValue(Keys.thisWeek);
                },
              ),
              PopupMenuItemData(
                title: 'This Month',
                value: '/${Keys.thisMonth}',
                isChecked:
                    homeController.selectedFilterValue == '/${Keys.thisMonth}',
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
                isChecked:
                    homeController.selectedFilterValue == '/${Keys.allTime}',
                onTap: () {
                  homeController.setFilterValue(Keys.allTime);
                },
              ),
            ],
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: CustomTabBar(
                tabController: tabController,
                tabBarIndicatorSize: TabBarIndicatorSize.tab,
                onTap: (index) {
                  if (index == 0) {
                    homeController.getReceivedBusiness();
                  } else {
                    homeController.getAcceptedBusiness();
                  }
                },
                titles: [
                  'Received',
                  'Accepted Business',
                ],
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: [
                  /// Business Received
                  Builder(builder: (context) {
                    switch (homeController.receivedBusinessData.status) {
                      case Status.INITIAL:
                        return CustomLoadingIndicator();
                      case Status.LOADING:
                        return CustomLoadingIndicator();
                      case Status.COMPLETED:
                        final businessReceived =
                            homeController.receivedBusinessData.data ?? [];
                        if (businessReceived.isEmpty) {
                          return NoDataText(title: 'No data found');
                        }
                        return ListView(
                          padding: EdgeInsets.fromLTRB(15, 5, 15, 15),
                          children: [
                            ShowResultText(
                                title: homeController.selectedFilterValue),
                            ListView.builder(
                              itemCount: businessReceived.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.only(top: 10),
                              itemBuilder: (context, index) {
                                final receivedData = businessReceived[index];
                                return Column(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        BusinessOverviewBottomSheets()
                                            .showReceivedBottomSheet(
                                          context,
                                          businessReceivedData: receivedData,
                                        );
                                      },
                                      child: ReceivedContainer(
                                        businessReceivedData: receivedData,
                                        acceptOnTap: () async {
                                          await businessStatusUpdate(
                                            id: receivedData.id ?? 0,
                                            status: "accept",
                                          );
                                        },
                                        rejectOnTap: () async {
                                          await businessStatusUpdate(
                                            id: businessReceived[index]
                                                    .whoGiveBusiness
                                                    ?.id ??
                                                0,
                                            status: "reject",
                                          );
                                        },
                                      ),
                                    ),
                                    Divider(
                                      color: GenericColors.backButtonBgColor,
                                    )
                                  ],
                                );
                              },
                            ),
                          ],
                        );
                      case Status.ERROR:
                        return CustomErrorTextWidget(
                          title:
                              '${homeController.receivedBusinessData.message}',
                        );
                    }
                  }),

                  /// Accepted Business

                  Builder(builder: (context) {
                    switch (homeController.acceptedBusinessData.status) {
                      case Status.INITIAL:
                        return CustomLoadingIndicator();
                      case Status.LOADING:
                        return CustomLoadingIndicator();
                      case Status.COMPLETED:
                        final acceptBusinessData =
                            homeController.acceptedBusinessData.data ?? [];
                        if (acceptBusinessData.isEmpty) {
                          return NoDataText(title: 'No data found');
                        }
                        return ListView(
                          padding: EdgeInsets.fromLTRB(15, 5, 15, 15),
                          children: [
                            ShowResultText(
                                title: homeController.selectedFilterValue),
                            ListView.builder(
                              itemCount: acceptBusinessData.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.only(top: 10),
                              itemBuilder: (context, index) {
                                return Column(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        BusinessOverviewBottomSheets()
                                            .showAcceptedBottomSheet(
                                          context,
                                          isAdded: false,
                                          businessReceivedData:
                                              acceptBusinessData[index],
                                        );
                                      },
                                      child: AcceptedContainer(
                                        title: 'Thanked',
                                        businessReceivedData:
                                            acceptBusinessData[index],
                                      ),
                                    ),
                                    Divider(
                                      color: GenericColors.backButtonBgColor,
                                    )
                                  ],
                                );
                              },
                            ),
                          ],
                        );
                      case Status.ERROR:
                        return CustomErrorTextWidget(
                          title:
                              '${homeController.acceptedBusinessData.message}',
                        );
                    }
                  }),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
