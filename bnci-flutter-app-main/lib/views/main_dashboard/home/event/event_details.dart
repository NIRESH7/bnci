import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/home_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/home/event/events.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class EventDetails extends StatefulWidget {
  const EventDetails({
    super.key,
    required this.eventId,
  });

  final int eventId;

  @override
  State<EventDetails> createState() => _EventDetailsState();
}

class _EventDetailsState extends State<EventDetails> {
  late HomeController homeController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewSingleEvent();
    });
    super.initState();
  }

  Future<void> viewSingleEvent() async {
    final response = await homeController.viewSingleEvent(
      eventId: widget.eventId,
    );
    if (!mounted) return;
    if (response.status == Status.ERROR) {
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
        appBar: ActionBar(title: 'Event Detail'),
        body: Builder(
          builder: (context) {
            switch (homeController.singleEventData.status) {
              case Status.INITIAL:
                return CustomLoadingIndicator();
              case Status.LOADING:
                return CustomLoadingIndicator();
              case Status.COMPLETED:
                final upcomingEvent =
                    homeController.singleEventData.data ?? UpcomingEvent();
                return ListView(
                  padding: const EdgeInsets.all(15),
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            height: 180,
                            width: double.infinity,
                            child: CustomNetworkImage(
                              imageUrl: upcomingEvent.eventPic ?? '',
                              emptyMessage: 'No image uploaded',
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(12, 36, 12, 10),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(8),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0),
                                  Colors.black.withValues(alpha: 0.55),
                                ],
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      BodyTextColors(
                                        title: upcomingEvent.eventName ?? '',
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.lightText,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          SvgPicture.asset(AppIcons.location),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: BodyTextColors(
                                              title: upcomingEvent.eventPlace
                                                      ?.capitalize() ??
                                                  '',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w300,
                                              color: AppColors.lightText,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                BlurContainer(
                                  widget: Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.rupee,
                                        height: 14,
                                        width: 14,
                                        colorFilter: const ColorFilter.mode(
                                          AppColors.lightText,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      BodyTextColors(
                                        title:
                                            '${upcomingEvent.eventAmount ?? 0}/',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.lightText,
                                      ),
                                      const SizedBox(width: 3),
                                      BodyTextColors(
                                        title: 'Person',
                                        fontSize: 10,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.lightText,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Container(
                      height: 46,
                      width: double.maxFinite,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: GenericColors.lightBgColor,
                        border: Border.all(
                          color: GenericColors.borderGrey,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  AppIcons.calender,
                                  height: 20,
                                  width: 20,
                                  colorFilter: ColorFilter.mode(
                                    AppColors.darkGrey,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                BodyTextHint(
                                  title: upcomingEvent.eventDate ?? '',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 30,
                            color: GenericColors.borderGrey,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  AppIcons.clock,
                                  height: 20,
                                  width: 20,
                                  colorFilter: ColorFilter.mode(
                                    AppColors.darkGrey,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                BodyTextHint(
                                  title: upcomingEvent.eventTime ?? '',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12),
                    HeaderTextBlack(
                      title: 'About the Event',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(height: 6),
                    BodyTextHint(
                      title: upcomingEvent.aboutEvent?.capitalize() ?? '',
                      fontSize: 13,
                      fontWeight: FontWeight.w300,
                    ),
                    SizedBox(height: 12),
                    HeaderTextBlack(
                      title: 'Event Speaker',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(height: 6),
                    RowListTile(
                      icon: AppIcons.profile,
                      title: upcomingEvent.eventSpeaker?.capitalize() ?? '',
                      iconSize: 20,
                      fontSize: 13,
                      fontWeight: FontWeight.w300,
                    ),
                    SizedBox(height: 12),
                    HeaderTextBlack(
                      title: 'Photos',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(height: 6),
                    if (upcomingEvent.eventPhotos != null &&
                        upcomingEvent.eventPhotos!.isNotEmpty) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(
                            upcomingEvent.eventPhotos!.length,
                            (index) {
                              return Container(
                                height: 153,
                                width: 235,
                                margin: EdgeInsets.only(
                                    right: index ==
                                            (upcomingEvent.eventPhotos!.length -
                                                1)
                                        ? 0
                                        : 15),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: CustomNetworkImage(
                                  imageUrl: upcomingEvent.eventPhotos![index],
                                ),
                              );
                            },
                          ),
                        ),
                      )
                    ] else ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 50),
                        child: NoDataText(title: 'No photos found'),
                      )
                    ]
                  ],
                );
              case Status.ERROR:
                return CustomErrorTextWidget(
                  title: '${homeController.singleEventData.message}',
                );
            }
          },
        ),
        bottomNavigationBar: homeController.singleEventData.status == Status.LOADING
            ? null
            : CustomFullButton(
                title: 'Add to Training',
                onTap: () {
                  context.pushNamed(
                    AppRoutes.addTraining,
                    extra: homeController.singleEventData.data?.id ?? 0,
                  );
                },
              ),
      ),
    );
  }
}

class RowListTile extends StatelessWidget {
  const RowListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.iconSize,
    required this.fontSize,
    required this.fontWeight,
  });

  final String icon, title;
  final double iconSize, fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          height: iconSize,
          width: iconSize,
          colorFilter: ColorFilter.mode(
            AppColors.darkGrey,
            BlendMode.srcIn,
          ),
        ),
        SizedBox(width: 10),
        BodyTextHint(
          title: title,
          fontSize: fontSize,
          fontWeight: fontWeight,
        )
      ],
    );
  }
}
