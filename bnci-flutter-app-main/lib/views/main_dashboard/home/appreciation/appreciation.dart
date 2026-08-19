import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/home_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_bottoms.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_date_picker.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_search_field.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class Appreciation extends StatefulWidget {
  const Appreciation({super.key});

  @override
  State<Appreciation> createState() => _AppreciationState();
}

class _AppreciationState extends State<Appreciation>
    with SingleTickerProviderStateMixin {
  late HomeController homeController;
  late TabController _tabController;

  int tabIndex = 0;
  DateTimeRange? selectedDateRange;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    homeController = context.read<HomeController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.getAppreciations();
    });

    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  List<AppreciationData> applyFilters(List<AppreciationData> list) {
    List<AppreciationData> filtered = list;

    // 🔍 SEARCH FILTER
    if (searchController.text.isNotEmpty) {
      String query = searchController.text.toLowerCase();

      filtered = filtered.where((e) {
        final name =
            (tabIndex == 1 ? e.receiverName : e.giverName)?.toLowerCase() ?? '';

        final company =
            (tabIndex == 1 ? e.receiverCompanyName : e.giverCompanyName)
                    ?.toLowerCase() ??
                '';

        return name.contains(query) || company.contains(query);
      }).toList();
    }

    // 📅 DATE FILTER
    if (selectedDateRange != null) {
      filtered = filtered.where((e) {
        if (e.createdAt == null) return false;

        final date = DateTime.parse(e.createdAt!).toLocal();

        return date.isAfter(
                selectedDateRange!.start.subtract(const Duration(days: 1))) &&
            date.isBefore(selectedDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    return filtered;
  }

  Widget buildList(List<AppreciationData> list) {
    final filteredList = applyFilters(list);

    if (filteredList.isEmpty) {
      return NoDataText(title: 'No data found');
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: filteredList.length,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemBuilder: (context, index) {
              return Column(
                children: [
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: () {
                      BusinessOverviewBottomSheets()
                          .showAppreciationBottomSheet(
                        context,
                        appreciationData: filteredList[index],
                        index: tabIndex,
                      );
                    },
                    child: AppreciationContainer(
                      appreciationData: filteredList[index],
                      tabIndex: tabIndex,
                    ),
                  ),
                  Divider(color: GenericColors.backButtonBgColor),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();

    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(
          title: "TCBV",
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  context.pushNamed(AppRoutes.addAppreciation);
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
              IconButton(
                onPressed: () async {
                  if (selectedDateRange != null) {
                    setState(() {
                      selectedDateRange = null;
                    });
                  } else {
                    final picked =
                        await CustomDatePicker().showCustomDateRangePicker(context);

                    if (picked != null) {
                      setState(() {
                        selectedDateRange = picked;
                      });
                    }
                  }
                },
                icon: Container(
                  decoration: BoxDecoration(
                    color: GenericColors.backButtonBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: SvgPicture.asset(
                    selectedDateRange != null ? AppIcons.cancel : AppIcons.calender,
                    height: 18,
                    colorFilter:
                        ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                  ),
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              height: 45,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(50),
              ),
              child: TabBar(
                controller: _tabController,
                onTap: (index) {
                  setState(() {
                    tabIndex = index;
                    searchController.clear();
                  });
                },
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(25),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.black87,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: const [
                  Tab(text: "Received"),
                  Tab(text: "Given"),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: CustomSearchField(
                controller: searchController,
                hintText: 'Search members...',
                onChanged: (v) {
                  setState(() {});
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await homeController.getAppreciations();
                },
                child: Builder(
                  builder: (context) {
                    switch (homeController.appreciationData.status) {
                      case Status.INITIAL:
                      case Status.LOADING:
                        return CustomLoadingIndicator();

                      case Status.COMPLETED:
                        final allList =
                            homeController.appreciationData.data ?? [];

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
                          title: '${homeController.appreciationData.message}',
                        );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ ITEM UI (UNCHANGED DESIGN)
class AppreciationContainer extends StatelessWidget {
  const AppreciationContainer({
    super.key,
    required this.appreciationData,
    required this.tabIndex,
  });

  final AppreciationData appreciationData;
  final int tabIndex;

  @override
  Widget build(BuildContext context) {
    bool isGiven = tabIndex == 1;

    return Container(
      color: AppColors.scaffoldBackground,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            clipBehavior: Clip.hardEdge,
            child: CustomNetworkImage(
              imageUrl: isGiven
                  ? (appreciationData.receiverImage ?? '')
                  : appreciationData.giverImage ?? '',
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderTextBlack(
                  title: isGiven
                      ? appreciationData.receiverName?.capitalize() ?? ''
                      : appreciationData.giverName?.capitalize() ?? '',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                BodyTextHint(
                  title: isGiven
                      ? appreciationData.receiverCompanyName?.capitalize() ?? ''
                      : appreciationData.giverCompanyName?.capitalize() ?? '',
                  fontSize: 16,
                ),
                const SizedBox(height: 5),
                BodyTextHint(
                  title: formatDate(appreciationData.createdAt ?? ''),
                  fontSize: 12,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SvgPicture.asset(AppIcons.arrowForward)
        ],
      ),
    );
  }

  String formatDate(String isoDate) {
    DateTime dateTime = DateTime.parse(isoDate).toLocal();

    int day = dateTime.day;

    String getSuffix(int day) {
      if (day > 3 && day < 21) return 'th';
      switch (day % 10) {
        case 1:
          return 'st';
        case 2:
          return 'nd';
        case 3:
          return 'rd';
        default:
          return 'th';
      }
    }

    String suffix = getSuffix(day);

    String month = DateFormat('MMM').format(dateTime);
    String year = DateFormat('yyyy').format(dateTime);
    String time = DateFormat('hh:mm a').format(dateTime);

    return '$day$suffix $month $year, $time';
  }
}
