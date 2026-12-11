import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/flutter_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/home_model.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/views/main_dashboard/home/widgets/home_quick_actions.dart';
import 'package:bnci/views/main_dashboard/home/widgets/past_slips_card.dart';
import 'package:bnci/views/main_dashboard/home/widgets/this_week_slips_card.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late HomeController homeController;

  final ValueNotifier<bool> loadingNotifier = ValueNotifier(true);

  String greeting = "....";
  DateTime now = DateTime.now();

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.setSelectDayIndex = -1;
      getTime();
      getHome();
    });
    super.initState();
  }

  Future<void> getHome() async {
    loadingNotifier.value = true;
    final response = await homeController.getHome();
    await homeController.getSlipStats();
    await homeController.getSubscriptionData();
    await homeController.getNotifications();
    loadingNotifier.value = false;
    if (!mounted) return;
    if (response.status == Status.ERROR) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> getTime() async {
    int currentHour = now.hour;
    if (currentHour >= 5 && currentHour < 12) {
      greeting = "Good Morning";
    } else if (currentHour >= 12 && currentHour < 18) {
      greeting = "Good Afternoon";
    } else {
      greeting = "Good Evening";
    }
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    final homeData = homeController.homeData.data;
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: Column(
          children: [
            HeaderListTile(
              image: homeData?.memberImage ?? '',
              greeting: greeting,
              name: homeData?.memberName ?? '.....',
              showNotificationDot: homeController.hasUnreadNotifications,
            ),
            if (loadingNotifier.value == true) ...[
              SizedBox(height: 5)
            ] else if (homeController.homeData.status == Status.COMPLETED &&
                (homeData?.paymentMessage != null &&
                    homeData!.paymentMessage!.isNotEmpty)) ...[
              if (homeController.subscriptionData.data == true)
                GestureDetector(
                  onTap: () => context.pushNamed(AppRoutes.payment),
                  child: MembershipPaymentPendingCard(
                    message: homeData.paymentMessage?.capitalize() ?? '',
                  ),
                ),
            ] else ...[
              SizedBox(height: 5)
            ],
            if (homeController.subscriptionData.data == true)
              const SizedBox(height: 15),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (homeController.homeData.status == Status.LOADING ||
                      homeController.subscriptionData.status ==
                          Status.LOADING) {
                    return const CustomLoadingIndicator();
                  } else {
                    return ValueListenableBuilder(
                      valueListenable: loadingNotifier,
                      builder: (context, isLoading, _) {
                        if (isLoading) {
                          return SizedBox(height: 5);
                        }
                        return RefreshIndicator(
                          onRefresh: () async {
                            await homeController.refreshHomeAndSlipStats();
                            await homeController.getSubscriptionData();
                          },
                          child: ListView(
                            children: [
                              const SizedBox(height: 12),
                              HomeQuickActions(homeController: homeController),
                              const SizedBox(height: 16),
                              ThisWeekSlipsCard(
                                chapterWeek: homeController
                                    .slipStatsData.data?.chapterWeek,
                                chapterDayLabel: homeController
                                    .slipStatsData.data?.chapterDayLabel,
                                isLoading: homeController
                                        .slipStatsData.status ==
                                    Status.LOADING,
                                onAddComplete: () =>
                                    homeController.getSlipStats(),
                              ),
                              const SizedBox(height: 16),
                              PastSlipsCard(
                                isLoading: homeController
                                        .slipStatsData.status ==
                                    Status.LOADING,
                              ),
                              const SizedBox(height: 20),

                              /// Events Section
                              Padding(
                                padding: const EdgeInsets.only(left: 15, right: 15, top: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    HeaderTextBlack(
                                      title: 'Events',
                                      fontSize: 20,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    GestureDetector(
                                      onTap: () => context.pushNamed(AppRoutes.events),
                                      child: BodyTextColors(
                                        title: 'View All',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 15),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: List.generate(
                                      homeController.upcomingDays.length,
                                      (index) {
                                        final isSelected =
                                            homeController.selectDayIndex == index;
                                        return GestureDetector(
                                          onTap: () => homeController
                                              .setSelectDayIndex = index,
                                          child: Container(
                                            height: 26,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10),
                                            margin: const EdgeInsets.only(right: 6),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(55),
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.scaffoldBackground,
                                              border: Border.all(
                                                color: isSelected
                                                    ? AppColors.primary
                                                    : GenericColors.borderGrey,
                                              ),
                                            ),
                                            child: Center(
                                              child: BodyTextColors(
                                                title: homeController
                                                    .upcomingDays[index],
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400,
                                                color: isSelected
                                                    ? AppColors.lightText
                                                    : AppColors.darkText,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Builder(builder: (context) {
                                final previewEvents = homeController.homeEventsPreview;
                                if (previewEvents.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 15, vertical: 30),
                                    child: NoDataText(title: "No events found"),
                                  );
                                }
                                final event = previewEvents.first;
                                final today = DateTime.now();
                                final eventDate = homeController.parseEventDate(event.eventDate);
                                final isPast = eventDate != null &&
                                    eventDate.isBefore(DateTime(
                                        today.year, today.month, today.day));
                                return GestureDetector(
                                  onTap: () => context.pushNamed(
                                    AppRoutes.eventDetail,
                                    extra: event.id ?? 0,
                                  ),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 15),
                                    decoration: BoxDecoration(
                                      color: AppColors.scaffoldBackground,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: GenericColors.borderGrey),
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: Row(
                                      children: [
                                        Container(
                                          height: 85,
                                          width: 68,
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                          clipBehavior: Clip.antiAlias,
                                          child: CustomNetworkImage(
                                              imageUrl: event.eventPic ?? ''),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (isPast)
                                                Container(
                                                  margin: const EdgeInsets.only(
                                                      bottom: 4),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey.shade200,
                                                    borderRadius:
                                                        BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    'Past',
                                                    style: TextStyle(
                                                        fontSize: 10,
                                                        color: Colors
                                                            .grey.shade600),
                                                  ),
                                                ),
                                              HeaderTextBlack(
                                                title: event.eventName ?? '',
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 6),
                                              SingleChildScrollView(
                                                scrollDirection: Axis.horizontal,
                                                child: Row(
                                                  children: [
                                                    TimeListTile(
                                                        title: event.eventDate ??
                                                            '',
                                                        icon: AppIcons.calender),
                                                    const SizedBox(width: 10),
                                                    TimeListTile(
                                                        title:
                                                            event.eventTime ?? '',
                                                        icon: AppIcons.clock),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              BodyTextHint(
                                                title: event.aboutEvent ?? '',
                                                fontSize: 12,
                                                fontWeight: FontWeight.w300,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),

                              const SizedBox(height: 30),
                            ],
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
        floatingActionButton: GestureDetector(
          onTap: () async {
            homeController.setShowAddButton = false;
            await showAddDialogue();
          },
          child: homeController.isShowAddButton
              ? CircleContainer(
                  icon: AppIcons.add,
                  color: AppColors.primary,
                  iconColor: AppColors.scaffoldBackground,
                  iconSize: 18,
                  size: 53,
                )
              : const SizedBox(),
        ),
      ),
    );
  }

  Future<void> showAddDialogue() async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return PopScope(
          canPop: true,
          onPopInvoked: (didPop) {
            homeController.setShowAddButton = true;
          },
          child: SafeArea(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    color: AppColors.darkText.withValues(alpha: 0.3),
                  ),
                ),
                Positioned(
                  right: 15,
                  bottom: 84,
                  child: GestureDetector(
                    onTap: () {
                      homeController.setShowAddButton = true;
                      Navigator.pop(context);
                    },
                    child: CircleContainer(
                      icon: AppIcons.cancel,
                      color: AppColors.primary,
                      iconColor: AppColors.scaffoldBackground,
                      iconSize: 24,
                      size: 53,
                    ),
                  ),
                ),
                // Same order as Slips + menu (top → bottom):
                // Guest, Testimonial, Connections, TCBV, PERSONAL MEET
                Positioned(
                  right: 15,
                  bottom: 400,
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      await context.pushNamed(AppRoutes.guests);
                      if (mounted) {
                        homeController.refreshHomeAndSlipStats();
                      }
                    },
                    child: Container(
                      color: Colors.transparent,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BodyTextColors(
                            title: 'Guest',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.lightText,
                          ),
                          SizedBox(width: 15),
                          CircleContainer(
                            icon: AppIcons.visitors,
                            iconColor: AppColors.primary,
                            color: AppColors.scaffoldBackground,
                            iconSize: 18,
                            size: 43,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 15,
                  bottom: 340,
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      await context.pushNamed(AppRoutes.addTestimonial);
                      if (mounted) {
                        homeController.refreshHomeAndSlipStats();
                      }
                    },
                    child: Container(
                      color: Colors.transparent,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BodyTextColors(
                            title: 'Testimonial',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.lightText,
                          ),
                          SizedBox(width: 15),
                          CircleContainer(
                            icon: AppIcons.message,
                            iconColor: AppColors.primary,
                            color: AppColors.scaffoldBackground,
                            iconSize: 18,
                            size: 43,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 15,
                  bottom: 280,
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      await context.pushNamed(AppRoutes.addConnection);
                      if (mounted) {
                        homeController.refreshHomeAndSlipStats();
                      }
                    },
                    child: Container(
                      color: Colors.transparent,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BodyTextColors(
                            title: 'Connections',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.lightText,
                          ),
                          SizedBox(width: 15),
                          CircleContainer(
                            icon: AppIcons.connections,
                            iconColor: AppColors.primary,
                            color: AppColors.scaffoldBackground,
                            iconSize: 18,
                            size: 43,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 15,
                  bottom: 220,
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      await context.pushNamed(AppRoutes.addAppreciation);
                      if (mounted) {
                        homeController.refreshHomeAndSlipStats();
                      }
                    },
                    child: Container(
                      color: Colors.transparent,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BodyTextColors(
                            title: 'TCBV',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.lightText,
                          ),
                          SizedBox(width: 15),
                          CircleContainer(
                            icon: AppIcons.businessReceived,
                            iconColor: AppColors.primary,
                            color: AppColors.scaffoldBackground,
                            iconSize: 18,
                            size: 43,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 15,
                  bottom: 160,
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                      await context.pushNamed(AppRoutes.addMeetup);
                      if (mounted) {
                        homeController.refreshHomeAndSlipStats();
                      }
                    },
                    child: Container(
                      color: Colors.transparent,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BodyTextColors(
                            title: 'PERSONAL MEET',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.lightText,
                          ),
                          SizedBox(width: 15),
                          CircleContainer(
                            icon: AppIcons.meetup,
                            iconColor: AppColors.primary,
                            color: AppColors.scaffoldBackground,
                            iconSize: 18,
                            size: 43,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HeaderListTile extends StatelessWidget {
  const HeaderListTile({
    super.key,
    required this.image,
    required this.greeting,
    required this.name,
    this.showNotificationDot = false,
  });

  final String image, greeting, name;
  final bool showNotificationDot;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      leading: ClipOval(
        child: SizedBox.fromSize(
          size: const Size.fromRadius(22),
          child: CustomNetworkImage(
            imageUrl: image,
          ),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeaderTextBlack(
            title: greeting,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: HeaderTextPrimary(
                  title: name.capitalize(),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Image.asset(
                AppIcons.hii,
                height: 16,
                width: 16,
              )
            ],
          )
        ],
      ),
      trailing: GestureDetector(
        onTap: () {
          context.pushNamed(AppRoutes.notifications);
        },
        child: Container(
          height: 38,
          width: 38,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: GenericColors.lightBgColor,
          ),
          clipBehavior: Clip.antiAlias,
          child: Center(
            child: Stack(
              children: [
                SvgPicture.asset(
                  AppIcons.notification,
                  height: 18,
                  width: 18,
                ),
                if (showNotificationDot)
                  Positioned(
                    right: 1,
                    child: Container(
                      height: 5,
                      width: 5,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: GenericColors.darkRed,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MembershipPaymentPendingCard extends StatelessWidget {
  const MembershipPaymentPendingCard({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      margin: EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: GenericColors.lightRed,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: GenericColors.borderRed),
      ),
      child: ListTile(
        leading: Container(
          height: 29,
          width: 29,
          decoration: BoxDecoration(
              shape: BoxShape.circle, color: GenericColors.darkRed),
          clipBehavior: Clip.antiAlias,
          child: Center(
            child: SvgPicture.asset(AppIcons.exclamation),
          ),
        ),
        title: BodyTextColors(
          title: message,
          fontSize: 15,
          fontWeight: FontWeight.w300,
          color: GenericColors.darkRed,
        ),
      ),
    );
  }
}

class PercentageContainer extends StatelessWidget {
  const PercentageContainer({super.key, required this.percentage});

  final double percentage;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<HomeController>().setIndex(3);
        context.read<ProfileController>().setHomeClickIndex = true;
      },
      child: Container(
        height: 72,
        width: double.maxFinite,
        margin: const EdgeInsets.symmetric(horizontal: 15),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: GenericColors.borderGrey,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  AppIcons.gift,
                  height: 20,
                  width: 20,
                  colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your Performance Score',
                    style: AppTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ).textStyle,
                  ),
                ),
                Text(
                  '${(percentage * 100).round()}%',
                  style: AppTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ).textStyle,
                ),
                const SizedBox(width: 4),
                SvgPicture.asset(
                  AppIcons.arrowForward,
                  height: 12,
                  colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearPercentIndicator(
                lineHeight: 6,
                percent: percentage,
                linearStrokeCap: LinearStrokeCap.roundAll,
                progressColor: AppColors.primary,
                backgroundColor: AppColors.primaryLight.withOpacity(0.5),
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomCarousalSlider extends StatelessWidget {
  const CustomCarousalSlider({
    super.key,
    required this.images,
    required this.homeController,
  });

  final List<String> images;
  final HomeController homeController;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          CarouselSlider(
            items: List.generate(
              images.length,
              (index) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  child: images[index].startsWith('assets/')
                      ? images[index].endsWith('.svg')
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              child: SvgPicture.asset(
                                images[index],
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            )
                          : Image.asset(
                              images[index],
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            )
                      : CustomNetworkImage(
                          imageUrl: images[index],
                        ),
                );
              },
            ),
            options: CarouselOptions(
              height: 152,
              viewportFraction: 1.0,
              autoPlay: true,
              enlargeFactor: 0.3,
              autoPlayInterval: const Duration(seconds: 2),
              enlargeCenterPage: false,
              enableInfiniteScroll: true,
              onPageChanged: (index, reason) {
                homeController.setCarousalIndex(index);
              },
            ),
          ),
          const SizedBox(height: 15),
          Center(
            child: CustomIndicator(
              currentIndex: homeController.carousalCurrentIndex,
              itemCount: images.length,
              activeWidth: 24,
              inactiveWidth: 6,
              borderHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class CustomIndicator extends StatelessWidget {
  const CustomIndicator({
    super.key,
    required this.currentIndex,
    required this.itemCount,
    required this.activeWidth,
    required this.inactiveWidth,
    required this.borderHeight,
  });

  final int currentIndex;
  final int itemCount;
  final double activeWidth, inactiveWidth, borderHeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        itemCount,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: borderHeight,
          width: currentIndex == index ? activeWidth : inactiveWidth,
          margin: const EdgeInsets.only(right: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: currentIndex == index
                ? AppColors.primary
                : AppColors.textFieldBorderColor,
          ),
        ),
      ),
    );
  }
}

class TimeListTile extends StatelessWidget {
  const TimeListTile({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title, icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryLightBg,
        borderRadius: BorderRadius.circular(55),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            height: 11,
            width: 11,
          ),
          const SizedBox(width: 2),
          HeaderTextPrimary(
            title: title,
            fontSize: 11,
            fontWeight: FontWeight.w300,
          )
        ],
      ),
    );
  }
}

class CircleContainer extends StatelessWidget {
  const CircleContainer({
    super.key,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.iconSize,
    required this.size,
  });

  final String icon;
  final Color color;
  final Color iconColor;
  final double size, iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: Center(
        child: SvgPicture.asset(
          icon,
          height: iconSize,
          colorFilter: ColorFilter.mode(
            iconColor,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
