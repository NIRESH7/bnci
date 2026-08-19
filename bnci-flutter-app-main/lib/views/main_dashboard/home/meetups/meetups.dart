import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/meetups_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_bottoms.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_containers.dart';
import 'package:bnci/views/main_dashboard/home/home.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_drop_downs.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_search_field.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_tabbar.dart';

class AllMeetups extends StatefulWidget {
  const AllMeetups({super.key});

  @override
  State<AllMeetups> createState() => _AllMeetupsState();
}

class _AllMeetupsState extends State<AllMeetups> {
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

    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'PERSONAL MEET'),
        body: Container(
          margin: const EdgeInsets.all(15),
          child: Column(
            children: [
              CustomSearchField(
                controller: searchController,
                hintText: 'Search for Chapters',
                onChanged: homeController.filterMeetups,
              ),
              const SizedBox(height: 20),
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

                        return RefreshIndicator(
                          onRefresh: () async {
                            await homeController.getAllMeetups();
                          },
                          child: ListView.builder(
                            itemCount: filteredData.length,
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
                                  Divider(
                                      color: GenericColors.backButtonBgColor),
                                ],
                              );
                            },
                          ),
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
        ),
        floatingActionButton: GestureDetector(
          onTap: () async {
            await context.pushNamed(AppRoutes.addMeetup);
            homeController.getAllMeetups();
          },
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
}

class MeetupBottomSheet {
  Future<dynamic> showMeetupDetail(BuildContext context,
      {required Meetups meetupsData}) async {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return BottomSheetContainer(
          children: [
            ProfileListTile(
              image: meetupsData.meetupMember?.image ?? '',
              name: meetupsData.meetupMember?.name?.capitalize() ?? '',
              designation:
                  meetupsData.meetupMember?.designation?.capitalize() ?? '',
            ),
            SizedBox(height: 10),
            CustomDivider(),
            SizedBox(height: 15),
            IconTitleValueRow(
              iconPath: AppIcons.calender,
              title: 'PERSONAL MEET Date',
              value: meetupsData.meetupDate ?? '',
            ),
            SizedBox(height: 15),
            IconTitleValueRow(
              iconPath: AppIcons.locationOutLine,
              title: 'PERSONAL MEET Location',
              value: meetupsData.meetupLocation ?? '',
            ),
            SizedBox(height: 15),
            CustomDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  SvgPicture.asset(
                    AppIcons.discussion,
                  ),
                  SizedBox(width: 15),
                  HeaderTextBlack(
                    title: 'Discussion',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  )
                ],
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: BodyTextHint(
                title: meetupsData.discussion?.capitalize() ?? '',
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 15),
          ],
        );
      },
    );
  }
}
