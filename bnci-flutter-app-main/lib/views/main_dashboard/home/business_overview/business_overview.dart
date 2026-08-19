import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/model/testimonial_model.dart';
import 'package:bnci/model/visitors_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/keys.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_bottoms.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_containers.dart';
import 'package:bnci/views/main_dashboard/home/meetups/meetups.dart';
import 'package:bnci/views/main_dashboard/visitors/visitors.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_date_picker.dart';
import 'package:bnci/views/widgets/custom_loading_dialogue.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_search_field.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_tabbar.dart';

class BusinessOverview extends StatefulWidget {
  const BusinessOverview({super.key});

  @override
  State<BusinessOverview> createState() => _BusinessOverviewState();
}

class _BusinessOverviewState extends State<BusinessOverview>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  late HomeController homeController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    tabController = TabController(length: 8, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.setFilterValue(Keys.allTime);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return CustomSafeArea(
      child: Scaffold(
        appBar: ActionBar(
          title: 'Business Overview',
          isBottomLine: true,
          action: IconButton(
            onPressed: () async {
              if (homeController.selectedBusinessDateRange != null) {
                homeController.clearBusinessDateRange();
              } else {
                final dateTimeRange =
                    await CustomDatePicker().showCustomDateRangePicker(context);
                if (dateTimeRange != null) {
                  if (context.mounted) {
                    homeController.setBusinessDateRange(dateTimeRange);
                  }
                }
              }
            },
            icon: Container(
              decoration: BoxDecoration(
                  color: GenericColors.backButtonBgColor,
                  borderRadius: BorderRadius.circular(8)),
              padding: EdgeInsets.all(8),
              child: SvgPicture.asset(
                homeController.selectedBusinessDateRange != null
                    ? AppIcons.cancel
                    : AppIcons.calender,
                height: 18,
                colorFilter:
                    ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
              ),
            ),
          ),
        ),
        backgroundColor: AppColors.scaffoldBackground,
        body: Column(
          children: [
            CustomTabBar(
              tabController: tabController,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              showScrollArrows: true,
              titles: [
                'PERSONAL MEET',
                'Connections',
                'Business Received',
                'Testimonials',
                'Training',
                'Presentation',
                'Team Call',
                "Guests"
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: [
                  MeetupView(),
                  ConnectionsView(),
                  BusinessReceivedView(),
                  TestimonialView(),
                  TrainingView(),
                  PresentationView(),
                  TeamCallView(),
                  GuestsList()
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ------------------------------ MEET UP VIEW ----------------------------

class MeetupView extends StatefulWidget {
  const MeetupView({super.key});

  @override
  State<MeetupView> createState() => _MeetupViewState();
}

class _MeetupViewState extends State<MeetupView> {
  late HomeController homeController;
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    homeController = context.read<HomeController>();
    searchController = TextEditingController();

    searchController.addListener(() {
      homeController.filterMeetups(searchController.text);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.getAllMeetups();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          const SizedBox(height: 8),
          CustomSearchField(
            controller: searchController,
            hintText: 'Search for Members',
          ),
          const SizedBox(height: 12),
          ShowResultText(title: homeController.businessFilterTitle),
          const SizedBox(height: 8),
          Expanded(
            child: Builder(
              builder: (context) {
                switch (homeController.meetupsData.status) {
                  case Status.LOADING:
                    return const CustomLoadingIndicator();

                  case Status.COMPLETED:
                    final filteredData = homeController.filteredMeetupData;

                    if (filteredData.isEmpty) {
                      return const NoDataText(title: "No data found");
                    }

                    return ListView.builder(
                      itemCount: filteredData.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                MeetupBottomSheet().showMeetupDetail(
                                  context,
                                  meetupsData: filteredData[index],
                                );
                              },
                              child: MeetupContainer(
                                meetups: filteredData[index],
                              ),
                            ),
                            Divider(color: GenericColors.backButtonBgColor),
                          ],
                        );
                      },
                    );

                  case Status.ERROR:
                    return CustomErrorTextWidget(
                      title: homeController.meetupsData.message ?? '',
                    );

                  default:
                    return const NoDataText(title: "No data found");
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------- CONNECTIONS VIEW ---------------------------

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
    super.initState();

    homeController = context.read<HomeController>();
    searchController = TextEditingController();

    searchController.addListener(() {
      _filterConnections(searchController.text);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.setConnectionIndex = -1;
      homeController.setConnectionTabIndex(0);
      getConnections();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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

  void _filterConnections(String query) {
    homeController.filterConnections(query);
  }

  Future<void> _onTabChanged(int index) async {
    homeController.setConnectionTabIndex(index);
  }

  Future<void> _onReset() async {
    searchController.clear();
    homeController.setConnectionStatus("");
    homeController.setConnectionTabIndex(0);
    homeController.setFilterValue(Keys.allTime);

    await getConnections();
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const SizedBox(height: 6),
        CustomSearchField(
          controller: searchController,
          hintText: 'Search for Members',
          onChanged: _filterConnections,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildTab("Given", 0)),
            const SizedBox(width: 8),
            Expanded(child: _buildTab("Received", 1)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ShowResultText(
                title: homeController.businessFilterTitle,
              ),
            ),
            TextButton(
              onPressed: _onReset,
              child: BodyTextColors(
                title: 'Reset',
                fontSize: 12,
                color: GenericColors.darkRed,
                fontWeight: FontWeight.w600,
              ),
            )
          ],
        ),
        const SizedBox(height: 6),
        _buildConnectionsList(),
      ],
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = homeController.connectionTabIndex == index;

    return GestureDetector(
      onTap: () => _onTabChanged(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color:
              isSelected ? AppColors.primary : GenericColors.backButtonBgColor,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Center(
          child: BodyTextColors(
            title: title,
            fontSize: 12,
            color: isSelected ? AppColors.lightText : AppColors.darkText,
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionsList() {
    switch (homeController.connectionsData.status) {
      case Status.LOADING:
        return const Padding(
          padding: EdgeInsets.only(top: 150),
          child: CustomLoadingIndicator(),
        );

      case Status.COMPLETED:
        if (homeController.filteredConnections.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 150),
            child: NoDataText(title: 'No data found'),
          );
        }

        return ListView.builder(
          itemCount: homeController.filteredConnections.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final connection = homeController.filteredConnections[index];

            return Column(
              children: [
                GestureDetector(
                  onTap: () {
                    BusinessOverviewBottomSheets().showConnectionBottomSheet(
                      context,
                      connections: connection,
                    );
                  },
                  child: ConnectionContainer(
                    referringMemberDetails: connection.referingMemberDetails ??
                        ReferingMemberDetails(),
                    referredToMemberDetails:
                        connection.referedToMemberDetails ??
                            ReferedToMemberDetails(),
                  ),
                ),
                Divider(
                  color: GenericColors.backButtonBgColor,
                ),
              ],
            );
          },
        );

      case Status.ERROR:
        return Padding(
          padding: const EdgeInsets.only(top: 150),
          child: CustomErrorTextWidget(
            title: '${homeController.connectionsData.message}',
          ),
        );

      default:
        return const Padding(
          padding: EdgeInsets.only(top: 150),
          child: NoDataText(title: 'No data found'),
        );
    }
  }
}
// ------------------------- BUSINESS RECEIVED VIEW -------------------------

class BusinessReceivedView extends StatefulWidget {
  const BusinessReceivedView({super.key});

  @override
  State<BusinessReceivedView> createState() => _BusinessReceivedViewState();
}

class _BusinessReceivedViewState extends State<BusinessReceivedView> {
  late HomeController homeController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
    return Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        children: [
          const SizedBox(height: 6),
          BusinessSelector(
            items: homeController.businessReceivedNames,
            selectedIndex: homeController.businessReceivedIndex,
            onItemSelected: (index) {
              homeController.setBusinessReceivedIndex = index;
              if (index == 0) {
                homeController.getReceivedBusiness();
              } else {
                homeController.getAcceptedBusiness();
              }
            },
          ),
          SizedBox(height: 10),
          if (homeController.businessReceivedIndex == 0) ...[
            // ShowResultText(title: homeController.businessFilterTitle),
            Expanded(
              child: Builder(
                builder: (context) {
                  switch (homeController.receivedBusinessData.status) {
                    case Status.INITIAL:
                      return CustomLoadingIndicator();
                    case Status.LOADING:
                      return CustomLoadingIndicator();
                    case Status.COMPLETED:
                      final businessReceived =
                          homeController.filteredReceivedBusinessData;
                      if (businessReceived.isEmpty) {
                        return NoDataText(title: 'No data found');
                      }
                      return ListView.builder(
                        itemCount: businessReceived.length,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.only(top: 6),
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
                                      id: receivedData.id ?? 0,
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
                      );
                    case Status.ERROR:
                      return CustomErrorTextWidget(
                        title: '${homeController.receivedBusinessData.message}',
                      );
                  }
                },
              ),
            ),
          ] else ...[
            Expanded(
              child: Builder(builder: (context) {
                switch (homeController.acceptedBusinessData.status) {
                  case Status.INITIAL:
                    return CustomLoadingIndicator();
                  case Status.LOADING:
                    return CustomLoadingIndicator();
                  case Status.COMPLETED:
                    final acceptBusinessData =
                        homeController.filteredAcceptedBusinessData;
                    if (acceptBusinessData.isEmpty) {
                      return NoDataText(title: 'No data found');
                    }
                    return ListView(
                      padding: EdgeInsets.fromLTRB(15, 5, 15, 15),
                      children: [
                        ShowResultText(
                          title: homeController.businessFilterTitle,
                        ),
                        ListView.builder(
                          itemCount: acceptBusinessData.length,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.only(top: 6),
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
                      title: '${homeController.acceptedBusinessData.message}',
                    );
                }
              }),
            ),
          ]
        ],
      ),
    );
  }
}

// ------------------------- TESTIMONIAL VIEW -------------------------

class TestimonialView extends StatefulWidget {
  const TestimonialView({super.key});

  @override
  State<TestimonialView> createState() => _TestimonialViewState();
}

class _TestimonialViewState extends State<TestimonialView>
    with SingleTickerProviderStateMixin {
  late HomeController homeController;
  late TabController _tabController;
  int tabIndex = 0;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    homeController = context.read<HomeController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.getTestimonials();
    });

    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget buildList(List<TestimonialsData> list) {
    if (list.isEmpty) {
      return NoDataText(title: 'No data found');
    }

    return ListView.builder(
      itemCount: list.length,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      itemBuilder: (context, index) {
        return Column(
          children: [
            GestureDetector(
              onTap: () {
                BusinessOverviewBottomSheets().showTestimonialBottomSheet(
                  context,
                  testimonialData: list[index],
                  index: tabIndex,
                );
              },
              child: TestimonialContainer(
                testimonialData: list[index],
                tabIndex: tabIndex,
              ),
            ),
            Divider(color: GenericColors.backButtonBgColor),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();

    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          height: 36,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(50),
          ),
          child: TabBar(
            controller: _tabController,
            onTap: (index) {
              setState(() {
                tabIndex = index;
              });
            },
            indicator: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.black87,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: const [
              Tab(text: "Received"),
              Tab(text: "Given"),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
          child: ShowResultText(
            title: homeController.businessFilterTitle,
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await homeController.getTestimonials();
            },
            child: Builder(
              builder: (context) {
                switch (homeController.testimonialData.status) {
                  case Status.INITIAL:
                  case Status.LOADING:
                    return CustomLoadingIndicator();

                  case Status.COMPLETED:
                    final allList = homeController.filteredTestimonialData;

                    final givenList =
                        allList.where((e) => e.type == "given").toList();

                    final receivedList =
                        allList.where((e) => e.type == "received").toList();

                    return TabBarView(
                      controller: _tabController,
                      children: [
                        buildList(receivedList),
                        buildList(givenList),
                      ],
                    );

                  case Status.ERROR:
                    return CustomErrorTextWidget(
                      title: '${homeController.testimonialData.message}',
                    );
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
// ------------------------- TRAINING VIEW -------------------------

class TrainingView extends StatefulWidget {
  const TrainingView({super.key});

  @override
  State<TrainingView> createState() => _TrainingViewState();
}

class _TrainingViewState extends State<TrainingView> {
  late HomeController homeController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.getTrainingPresentation(type: Session.training.name);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return Column(
      children: [
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: ShowResultText(title: homeController.businessFilterTitle),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Builder(
            builder: (context) {
              switch (homeController.trainingPresentationData.status) {
                case Status.INITIAL:
                  return CustomLoadingIndicator();
                case Status.LOADING:
                  return CustomLoadingIndicator();
                case Status.COMPLETED:
                  final teamCalls =
                      homeController.filteredTrainingPresentationData;
                  if (teamCalls.isEmpty) {
                    return NoDataText(title: 'No data found');
                  } else {
                    return ListView.builder(
                      itemCount: teamCalls.length,
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            TrainingContainer(
                              data: teamCalls[index],
                            ),
                            Divider(color: GenericColors.backButtonBgColor)
                          ],
                        );
                      },
                    );
                  }
                case Status.ERROR:
                  return CustomErrorTextWidget(
                    title: '${homeController.testimonialData.message}',
                  );
              }
            },
          ),
        ),
      ],
    );
  }
}

// ------------------------- PRESENTATION VIEW -------------------------

class PresentationView extends StatefulWidget {
  const PresentationView({super.key});

  @override
  State<PresentationView> createState() => _PresentationViewState();
}

class _PresentationViewState extends State<PresentationView> {
  late HomeController homeController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.getTrainingPresentation(type: Session.presentation.name);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return Column(
      children: [
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: ShowResultText(title: homeController.businessFilterTitle),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Builder(
            builder: (context) {
              switch (homeController.trainingPresentationData.status) {
                case Status.INITIAL:
                  return CustomLoadingIndicator();
                case Status.LOADING:
                  return CustomLoadingIndicator();
                case Status.COMPLETED:
                  final teamCalls =
                      homeController.filteredTrainingPresentationData;
                  if (teamCalls.isEmpty) {
                    return NoDataText(title: 'No data found');
                  } else {
                    return ListView.builder(
                      itemCount: teamCalls.length,
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            PresentationContainer(
                              data: teamCalls[index],
                            ),
                            Divider(color: GenericColors.backButtonBgColor)
                          ],
                        );
                      },
                    );
                  }
                case Status.ERROR:
                  return CustomErrorTextWidget(
                    title: '${homeController.testimonialData.message}',
                  );
              }
            },
          ),
        ),
      ],
    );
  }
}

// ------------------------- TEAM CALL VIEW -------------------------

class TeamCallView extends StatefulWidget {
  const TeamCallView({super.key});

  @override
  State<TeamCallView> createState() => _TeamCallViewState();
}

class _TeamCallViewState extends State<TeamCallView> {
  late HomeController homeController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.getTeamCall();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return Column(
      children: [
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ShowResultText(title: homeController.businessFilterTitle),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Builder(
            builder: (context) {
              switch (homeController.teamCallData.status) {
                case Status.INITIAL:
                  return CustomLoadingIndicator();
                case Status.LOADING:
                  return CustomLoadingIndicator();
                case Status.COMPLETED:
                  final teamCalls = homeController.filteredTeamCallData;
                  if (teamCalls.isEmpty) {
                    return NoDataText(title: 'No data found');
                  } else {
                    return ListView.builder(
                      itemCount: teamCalls.length,
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(horizontal: 15),
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                BusinessOverviewBottomSheets()
                                    .showTeamCallBottomSheet(
                                  context,
                                  teamMembers:
                                      teamCalls[index].teamMembers ?? [],
                                );
                              },
                              child: TeamCallContainer(
                                index: index,
                                teamCallData: teamCalls[index],
                              ),
                            ),
                            Divider(color: GenericColors.backButtonBgColor)
                          ],
                        );
                      },
                    );
                  }
                case Status.ERROR:
                  return CustomErrorTextWidget(
                    title: '${homeController.testimonialData.message}',
                  );
              }
            },
          ),
        ),
      ],
    );
  }
}

// action: CustomPopupMenuButton(
//   items: [
//     PopupMenuItemData(
//       title: 'This Week',
//       value: '/${Keys.thisWeek}',
//       isChecked:
//           homeController.selectedFilterValue == '/${Keys.thisWeek}',
//       onTap: () {
//         homeController.setFilterValue(Keys.thisWeek);
//       },
//     ),
//     PopupMenuItemData(
//       title: 'This Month',
//       value: '/${Keys.thisMonth}',
//       isChecked:
//           homeController.selectedFilterValue == '/${Keys.thisMonth}',
//       onTap: () {
//         homeController.setFilterValue(Keys.thisMonth);
//       },
//     ),
//     PopupMenuItemData(
//       title: 'Last Six Month',
//       value: '/${Keys.lastSixMonth}',
//       isChecked: homeController.selectedFilterValue ==
//           '/${Keys.lastSixMonth}',
//       onTap: () {
//         homeController.setFilterValue(Keys.lastSixMonth);
//       },
//     ),
//     PopupMenuItemData(
//       title: 'All Time',
//       value: '/${Keys.allTime}',
//       isChecked:
//           homeController.selectedFilterValue == '/${Keys.allTime}',
//       onTap: () {
//         homeController.setFilterValue(Keys.allTime);
//       },
//     ),
//   ],
// ),

class GuestsList extends StatefulWidget {
  const GuestsList({super.key});

  @override
  State<GuestsList> createState() => _GuestsListState();
}

class _GuestsListState extends State<GuestsList> {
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

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        switch (homeController.visitorsData.status) {
          case Status.INITIAL:
            return CustomLoadingIndicator();
          case Status.LOADING:
            return CustomLoadingIndicator();
          case Status.COMPLETED:
            final visitorsData = _filteredVisitors;

            if (_filteredVisitors.isEmpty) {
              return Column(
                children: [
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: CustomSearchField(
                      controller: searchController,
                      hintText: 'Search members...',
                      onChanged: _filterVisitors,
                    ),
                  ),
                  Expanded(
                    child: NoDataText(title: 'No data found'),
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: CustomSearchField(
                      controller: searchController,
                      hintText: 'Search members...',
                      onChanged: _filterVisitors,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: visitorsData.length,
                      padding: EdgeInsets.all(15),
                      itemBuilder: (context, index) {
                        return VisitorContainer(
                          index: index,
                          onTap: () async {},
                          visitorsData: visitorsData[index],
                        );
                      },
                    ),
                  ),
                ],
              );
            }

          case Status.ERROR:
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: CustomErrorTextWidget(
                title: '${homeController.visitorsData.message}',
              ),
            );
        }
      },
    );
  }
}
