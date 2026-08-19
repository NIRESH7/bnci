import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/business_received_model.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/model/meetups_model.dart';
import 'package:bnci/model/team_call_model.dart';
import 'package:bnci/model/testimonial_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/views/main_dashboard/home/home.dart';
import 'package:bnci/views/widgets/custom_image.dart';

// class ShowResultText extends StatelessWidget {
//   const ShowResultText({
//     super.key,
//     required this.title,
//   });
//
//   final String title;
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<HomeController>(
//       builder: (context, provider, child) {
//         final valueMap = {
//           '/${Keys.thisWeek}': 'This Week',
//           '/${Keys.thisMonth}': 'This Month',
//           '/${Keys.lastSixMonth}': 'Last Six Months',
//           // '/${Keys.last24Weeks}': 'Last 24 Weeks',
//           '/${Keys.allTime}': 'All Time',
//         };
//         final displayTitle = valueMap[title] ?? title;
//         return Row(
//           children: [
//             BodyTextHint(
//               title: 'Showing Results of ',
//               fontSize: 16,
//               fontWeight: FontWeight.w300,
//             ),
//             HeaderTextPrimary(
//               title: displayTitle,
//               fontSize: 16,
//               fontWeight: FontWeight.w300,
//             )
//           ],
//         );
//       },
//     );
//   }
// }
class ShowResultText extends StatelessWidget {
  const ShowResultText({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeController>(
      builder: (context, provider, child) {
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Showing Results of ',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                  color: AppColors.darkGrey,
                ),
              ),
              TextSpan(
                text: title,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class MeetupContainer extends StatelessWidget {
  const MeetupContainer({super.key, required this.meetups});

  final Meetups meetups;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scaffoldBackground,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox.fromSize(
              size: Size.fromRadius(16),
              child: CustomNetworkImage(
                imageUrl: meetups.meetupMember?.image ?? '',
              ),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderTextBlack(
                  title: meetups.meetupMember?.name?.capitalize() ?? '',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 1),
                BodyTextHint(
                  title: meetups.meetupDate ?? '',
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                )
              ],
            ),
          ),
          SizedBox(width: 10),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(35),
              color: GenericColors.lightGreen,
            ),
            child: Center(
              child: BodyTextColors(
                title: 'Completed',
                fontSize: 10,
                fontWeight: FontWeight.w400,
                color: GenericColors.darkGreen,
              ),
            ),
          )
        ],
      ),
    );
  }
}

class ConnectionContainer extends StatelessWidget {
  const ConnectionContainer({
    super.key,
    required this.referringMemberDetails,
    required this.referredToMemberDetails,
  });

  final ReferingMemberDetails referringMemberDetails;
  final ReferedToMemberDetails referredToMemberDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scaffoldBackground,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox.fromSize(
              size: Size.fromRadius(16),
              child: CustomNetworkImage(
                imageUrl: '',
              ),
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: HeaderTextBlack(
              title: referringMemberDetails.referingMember?.capitalize() ?? '',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 8),
          CircleContainer(
            icon: AppIcons.connections,
            color: AppColors.primaryLightBg,
            iconColor: AppColors.primary,
            iconSize: 12,
            size: 24,
          ),
          SizedBox(width: 8),
          Expanded(
            child: HeaderTextBlack(
              title: referredToMemberDetails.name?.capitalize() ?? '',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 8),
          ClipOval(
            child: SizedBox.fromSize(
              size: Size.fromRadius(16),
              child: CustomNetworkImage(
                imageUrl: referredToMemberDetails.image ?? '',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReceivedContainer extends StatelessWidget {
  const ReceivedContainer({
    super.key,
    required this.businessReceivedData,
    required this.acceptOnTap,
    required this.rejectOnTap,
  });

  final BusinessReceivedData businessReceivedData;
  final VoidCallback acceptOnTap, rejectOnTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scaffoldBackground,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox.fromSize(
              size: Size.fromRadius(16),
              child: CustomNetworkImage(
                imageUrl: businessReceivedData.whoGiveBusiness?.image ?? '',
              ),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderTextBlack(
                  title: businessReceivedData.whoGiveBusiness?.name
                          ?.capitalize() ??
                      '',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 1),
                BodyTextHint(
                  title: businessReceivedData.connectionDate ?? '',
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                )
              ],
            ),
          ),
          SizedBox(width: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: EdgeInsetsGeometry.fromLTRB(6, 3, 10, 3),
            child: Row(
              children: [
                Icon(
                  Icons.currency_rupee,
                  color: Colors.white,
                  size: 11,
                ),
                BodyTextColors(
                  color: Colors.white,
                  title: "Add",
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          ),
          SizedBox(width: 10)
        ],
      ),
    );
  }
}

class AcceptedContainer extends StatelessWidget {
  const AcceptedContainer(
      {super.key, required this.title, required this.businessReceivedData});

  final String title;
  final BusinessReceivedData businessReceivedData;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scaffoldBackground,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox.fromSize(
              size: Size.fromRadius(16),
              child: CustomNetworkImage(
                  imageUrl: businessReceivedData.whoGiveBusiness?.image ?? ''),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderTextBlack(
                  title: businessReceivedData.whoGiveBusiness?.name
                          ?.capitalize() ??
                      '',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 1),
                BodyTextHint(
                  title: businessReceivedData.connectionDate ?? '',
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                )
              ],
            ),
          ),
          SizedBox(width: 10),
          AcceptedStatusContainer(
            title: title,
            textColor: BusinessStatus.Thanked.name == title
                ? GenericColors.darkGreen
                : GenericColors.darkYellow,
            containerColor: BusinessStatus.Thanked.name == title
                ? GenericColors.lightGreen
                : GenericColors.lightYellow,
          )
        ],
      ),
    );
  }
}

class TestimonialContainer extends StatelessWidget {
  const TestimonialContainer({
    super.key,
    required this.testimonialData,
    required this.tabIndex,
  });

  final TestimonialsData testimonialData;
  final int tabIndex;

  @override
  Widget build(BuildContext context) {
    bool isGiven = tabIndex == 1;
    return Container(
      color: AppColors.scaffoldBackground,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            clipBehavior: Clip.hardEdge,
            child: CustomNetworkImage(
              imageUrl: isGiven
                  ? (testimonialData.receiverImage ?? '')
                  : testimonialData.giverImage ?? '',
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderTextBlack(
                  title: isGiven
                      ? testimonialData.receiverName?.capitalize() ?? ''
                      : testimonialData.giverName?.capitalize() ?? '',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 1),
                BodyTextHint(
                  title: isGiven
                      ? testimonialData.receiverCompanyName?.capitalize() ?? ''
                      : testimonialData.giverCompanyName?.capitalize() ?? '',
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
                SizedBox(height: 2),
                buildStarRating(
                    double.parse(testimonialData.rating.toString())),
                SizedBox(height: 2),
                BodyTextHint(
                  title: formatDate(testimonialData.createdAt ?? ''),
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                ),
              ],
            ),
          ),
          SizedBox(width: 10),
          SvgPicture.asset(
            AppIcons.arrowForward,
            height: 12,
            width: 12,
          )
        ],
      ),
    );
  }

  Widget buildStarRating(double rating) {
    return Row(
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, color: Colors.amber, size: 11);
        } else if (index < rating) {
          return Icon(Icons.star_half, color: Colors.amber, size: 11);
        } else {
          return Icon(Icons.star_border, color: Colors.amber, size: 11);
        }
      }),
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

class OutlineContainer extends StatelessWidget {
  const OutlineContainer({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary,
            width: 1,
          ),
        ),
        child: Center(
          child: Icon(
            icon,
            size: 20,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class AcceptedStatusContainer extends StatelessWidget {
  const AcceptedStatusContainer({
    super.key,
    required this.title,
    required this.textColor,
    required this.containerColor,
  });

  final String title;
  final Color textColor;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(35),
      ),
      child: Center(
        child: BodyTextColors(
          title: title,
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: textColor,
        ),
      ),
    );
  }
}

class BusinessSelector extends StatelessWidget {
  final List<String> items;
  final int selectedIndex;
  final Function(int index) onItemSelected;

  const BusinessSelector({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: GenericColors.backButtonBgColor,
        borderRadius: BorderRadius.circular(55),
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onItemSelected(index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                margin: EdgeInsets.only(right: index == 0 ? 8 : 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(55),
                  gradient: selectedIndex != index
                      ? const LinearGradient(
                          colors: [
                            GenericColors.backButtonBgColor,
                            GenericColors.backButtonBgColor,
                          ],
                        )
                      : const LinearGradient(
                          stops: [0.3, 1.5],
                          colors: [
                            AppColors.primary,
                            AppColors.primaryDark,
                          ],
                        ),
                ),
                child: Center(
                  child: BodyTextColors(
                    title: items[index],
                    fontSize: 12,
                    color: selectedIndex != index
                        ? AppColors.darkText
                        : AppColors.lightText,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class TeamCallContainer extends StatelessWidget {
  const TeamCallContainer({
    super.key,
    required this.teamCallData,
    required this.index,
  });

  final TeamCallData teamCallData;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scaffoldBackground,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              height: 32,
              width: 32,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.textFieldBorderColor),
              clipBehavior: Clip.antiAlias,
              child: Center(
                child: BodyTextColors(
                  title: (index + 1).toString(),
                  fontSize: 11,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                HeaderTextBlack(
                  title: teamCallData.clientName?.capitalize() ?? '',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 3),
                HeaderTextBlack(
                  title: teamCallData.location?.capitalize() ?? '',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    BodyTextHint(
                      title: teamCallData.date ?? '',
                      fontSize: 10,
                    ),
                    const SizedBox(width: 5),
                    BodyTextHint(
                      title: teamCallData.time ?? '',
                      fontSize: 10,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SvgPicture.asset(
            AppIcons.arrowForward,
            height: 12,
            width: 12,
          ),
        ],
      ),
    );
  }
}

class PresentationContainer extends StatelessWidget {
  const PresentationContainer({
    super.key,
    required this.data,
  });

  final TrainingPresentationData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HeaderTextBlack(
            title: data.title?.capitalize() ?? '',
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 4),
          HeaderTextBlack(
            title: data.location?.capitalize() ?? '',
            fontSize: 11,
            fontWeight: FontWeight.w400,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BodyTextHint(
                title: data.date ?? '',
                fontSize: 10,
                fontWeight: FontWeight.w400,
              ),
              const SizedBox(width: 5),
              BodyTextHint(
                title: data.time ?? '',
                fontSize: 10,
                fontWeight: FontWeight.w400,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TrainingContainer extends StatelessWidget {
  const TrainingContainer({
    super.key,
    required this.data,
  });

  final TrainingPresentationData data;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.pushNamed(AppRoutes.eventDetail, extra: data.eventId ?? 0);
      },
      child: Container(
        color: AppColors.scaffoldBackground,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.hardEdge,
              child: CustomNetworkImage(imageUrl: data.eventPhotos ?? ''),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  HeaderTextBlack(
                    title: data.eventName ?? '',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  BodyTextHint(
                    title:
                        '${data.eventPlace?.capitalize() ?? ''}, ${data.location ?? ''}',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                  SizedBox(height: 3),
                  BodyTextHint(
                    title: '${data.eventDate ?? ''}, ${data.time ?? ''}',
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
