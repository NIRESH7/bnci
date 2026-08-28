import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/member_profile_model.dart';
import 'package:bnci/utils/about_me_viewer.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/constants/themes.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_tabbar.dart';

class ChapterProfileInfo extends StatefulWidget {
  const ChapterProfileInfo({super.key, required this.memberId});

  final int memberId;

  @override
  State<ChapterProfileInfo> createState() => _ChapterProfileInfoState();
}

class _ChapterProfileInfoState extends State<ChapterProfileInfo>
    with SingleTickerProviderStateMixin {
  late HomeController homeController;
  late TabController tabController;
  List<String> profileNames = [
    'Personal Info',
    'Business Info',
    'Scores',
  ];

  MemberProfileData? memberProfileData;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getSingleMemberProfile();
    });
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    tabController.dispose();
    super.dispose();
  }

  Future<void> getSingleMemberProfile() async {
    final response = await homeController.getSingleMemberProfile(
      memberId: widget.memberId,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      memberProfileData = response.data;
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
        appBar: ActionBar(title: 'Profile'),
        body: Container(
          padding: EdgeInsets.all(12),
          child: Builder(
            builder: (context) {
              switch (homeController.memberProfileData.status) {
                case Status.INITIAL:
                  return CustomLoadingIndicator();
                case Status.LOADING:
                  return CustomLoadingIndicator();
                case Status.COMPLETED:
                  final memberDetails = memberProfileData?.details;
                  return Column(
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Container(
                              height: 54,
                              width: 54,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: CustomNetworkImage(
                                imageUrl: memberDetails?.image ?? '',
                              ),
                            ),
                            SizedBox(height: 10),
                            HeaderTextBlack(
                              title: memberDetails?.name?.capitalize() ?? '',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            SizedBox(height: 2),
                            BodyTextHint(
                              title: [
                                memberDetails?.phoneNumber,
                                if ((memberDetails?.secondaryPhoneNumber ?? '')
                                    .isNotEmpty)
                                  memberDetails?.secondaryPhoneNumber,
                              ].whereType<String>().where((e) => e.isNotEmpty).join(' • '),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ],
                        ),
                      ),
                      CustomTabBar(
                        tabController: tabController,
                        titles: profileNames,
                        tabAlignment: TabAlignment.start,
                        isScrollable: true,
                      ),
                      SizedBox(height: 10),
                      Expanded(
                        child: TabBarView(
                          controller: tabController,
                          children: [
                            ProfileInfoContainer(
                              details: memberDetails ?? Details(),
                            ),
                            BusinessInfoContainer(
                              details: memberDetails ?? Details(),
                            ),
                             ScoresContainer(
                               score: memberProfileData?.score ?? Score(),
                               details: memberDetails,
                             ),
                          ],
                        ),
                      )
                    ],
                  );
                case Status.ERROR:
                  return CustomErrorTextWidget(
                    title: '${homeController.memberProfileData.message}',
                  );
              }
            },
          ),
        ),
      ),
    );
  }
}

class ProfileInfoContainer extends StatelessWidget {
  const ProfileInfoContainer({
    super.key,
    required this.details,
  });

  final Details details;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.maxFinite,
            decoration: Themes.borderBoxDecoration,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProfileListTile(
                  icon: AppIcons.locationOutLine,
                  title: details.address?.capitalize() ?? "",
                ),
                if (details.chapterName != null && details.chapterName!.isNotEmpty) ...[
                  CustomDivider(),
                  ProfileListTile(
                    icon: AppIcons.members,
                    title: 'Chapter: ${details.chapterName}',
                  ),
                ],
                if (details.country != null && details.country!.isNotEmpty) ...[
                  CustomDivider(),
                  ProfileListTile(
                    icon: AppIcons.locationOutLine,
                    title: 'Country: ${details.country} (${details.countryCode ?? ''})',
                  ),
                ],
                if (details.state != null && details.state!.isNotEmpty) ...[
                  CustomDivider(),
                  ProfileListTile(
                    icon: AppIcons.locationOutLine,
                    title: 'State: ${details.state} (${details.stateCode ?? ''})',
                  ),
                ],
                if (details.district != null && details.district!.isNotEmpty) ...[
                  CustomDivider(),
                  ProfileListTile(
                    icon: AppIcons.locationOutLine,
                    title: 'District: ${details.district} (${details.districtCode ?? ''})',
                  ),
                ],
                CustomDivider(),
                ProfileListTile(
                  icon: AppIcons.cake,
                  title: details.dob ?? '',
                ),
                CustomDivider(),
                ProfileListTile(
                  icon: AppIcons.blood,
                  title: details.bloodGroup ?? '',
                ),
                CustomDivider(),
                ProfileListTile(
                  icon: AppIcons.mail,
                  title: details.emailId ?? '',
                ),
                if ((details.secondaryPhoneNumber ?? '').isNotEmpty) ...[
                  CustomDivider(),
                  ProfileListTile(
                    icon: AppIcons.call,
                    title: details.secondaryPhoneNumber ?? '',
                  ),
                ],
              ],
            ),
          ),
          if (_hasSocialLinks(details) || (details.aboutMeDoc ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                width: double.maxFinite,
                decoration: Themes.borderBoxDecoration,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeaderTextBlack(
                      title: 'Social & About Me',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(height: 10),
                    if ((details.instagramLink ?? '').isNotEmpty)
                      SocialLinkTile(
                        label: 'Instagram',
                        url: details.instagramLink!,
                        icon: Icons.camera_alt_outlined,
                      ),
                    if ((details.youtubeLink ?? '').isNotEmpty)
                      SocialLinkTile(
                        label: 'YouTube',
                        url: details.youtubeLink!,
                        icon: Icons.play_circle_outline,
                      ),
                    if ((details.facebookLink ?? '').isNotEmpty)
                      SocialLinkTile(
                        label: 'Facebook',
                        url: details.facebookLink!,
                        icon: Icons.facebook_outlined,
                      ),
                    const SizedBox(height: 8),
                    if ((details.aboutMeDoc ?? '').trim().isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.description_outlined,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          'View About Me (PDF/DOC)',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          details.aboutMeDoc!.split('/').last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Icon(
                          Icons.open_in_new,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        onTap: () => viewAboutMeDocument(
                          context: context,
                          savedPath: details.aboutMeDoc,
                        ),
                      )
                    else
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.description_outlined,
                          color: AppColors.secondaryColor,
                        ),
                        title: Text(
                          'About Me document',
                          style: TextStyle(
                            color: AppColors.secondaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: const Text('Not uploaded yet'),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

bool _hasSocialLinks(Details details) {
  return (details.instagramLink ?? '').isNotEmpty ||
      (details.youtubeLink ?? '').isNotEmpty ||
      (details.facebookLink ?? '').isNotEmpty;
}

Future<void> _openExternalUrl(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!launched && context.mounted) {
    CustomToast.show(context, title: 'Unable to open link');
  }
}

class SocialLinkTile extends StatelessWidget {
  const SocialLinkTile({
    super.key,
    required this.label,
    required this.url,
    required this.icon,
  });

  final String label;
  final String url;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        url,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Icon(Icons.open_in_new, color: AppColors.primary, size: 18),
      onTap: () => _openExternalUrl(context, url),
    );
  }
}

class BusinessInfoContainer extends StatelessWidget {
  const BusinessInfoContainer({super.key, required this.details});

  final Details details;

  @override
  Widget build(BuildContext context) {
    List<String> keywords = [];
    if (details.businessTags != null && details.businessTags!.isNotEmpty) {
      final String rawTags = details.businessTags.toString();
      try {
        final decoded = jsonDecode(rawTags);
        if (decoded is List) {
          keywords = List<String>.from(decoded);
        } else {
          keywords = [decoded.toString()];
        }
      } catch (_) {
        if (rawTags.trim().isNotEmpty) {
          keywords = rawTags.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }
      }
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.maxFinite,
            decoration: Themes.borderBoxDecoration,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileListTile(
                  icon: AppIcons.profile,
                  title: details.designation?.capitalize() ?? "",
                ),
                if (details.roleName != null && details.roleName!.isNotEmpty) ...[
                  CustomDivider(),
                  ProfileListTile(
                    icon: AppIcons.designation,
                    title: '${details.roleName} (${details.roleType})',
                  ),
                ],
                if (details.categoryName != null && details.categoryName!.isNotEmpty) ...[
                  CustomDivider(),
                  ProfileListTile(
                    icon: AppIcons.laptop,
                    title: '${details.categoryName}',
                  ),
                ],
                if (details.subCategoryName != null && details.subCategoryName!.isNotEmpty) ...[
                  CustomDivider(),
                  ProfileListTile(
                    icon: AppIcons.laptop,
                    title: '${details.subCategoryName}',
                  ),
                ],
                CustomDivider(),
                ProfileListTile(
                  icon: AppIcons.locationOutLine,
                  title: details.businessAddress?.capitalize() ?? "",
                ),
                CustomDivider(),
                ProfileListTile(
                  icon: AppIcons.district,
                  title: details.businessDistrict?.capitalize() ?? "",
                ),
                CustomDivider(),
                ProfileListTile(
                  icon: AppIcons.state,
                  title: details.businessState?.capitalize() ?? "",
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          Container(
            width: double.maxFinite,
            decoration: Themes.borderBoxDecoration,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderTextBlack(
                  title: 'Business Keywords',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                SizedBox(height: 10),
                if (keywords.isEmpty)
                  NoDataText(title: 'No data found')
                else
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(
                      keywords.length,
                      (index) {
                        return Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLightBg,
                            borderRadius: BorderRadius.circular(35),
                          ),
                          child: HeaderTextPrimary(
                            title: keywords[index],
                            fontSize: 12,
                            fontWeight: FontWeight.w300,
                          ),
                        );
                      },
                    ),
                  )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ScoresContainer extends StatelessWidget {
  const ScoresContainer({
    super.key,
    required this.score,
    this.details,
  });

  final Score score;
  final Details? details;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.maxFinite,
            decoration: Themes.borderBoxDecoration,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeaderTextBlack(
                    title: 'Score Percentage',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  SizedBox(height: 10),
                  Center(
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: 0.70,
                        child: CircularPercentIndicator(
                          radius: 90,
                          lineWidth: 14,
                          animation: true,
                          percent: (score.score ?? 0) / 100,
                          arcType: ArcType.HALF,
                          startAngle: 180,
                          circularStrokeCap: CircularStrokeCap.round,
                          rotateLinearGradient: true,
                          center: HeaderTextPrimary(
                            title: '${score.score ?? 0}%',
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                          ),
                          progressColor: AppColors.primary,
                          arcBackgroundColor: AppColors.textFieldBorderColor,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          SizedBox(height: 10),
          Container(
            width: double.maxFinite,
            decoration: Themes.borderBoxDecoration,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (details?.activityStats != null) ...[
                    ScoreListTile(
                      title: 'PERSONAL MEET',
                      count: '${details!.activityStats!['meetups'] ?? 0}',
                    ),
                    ScoreListTile(
                      title: 'Connections Given',
                      count: '${details!.activityStats!['connectionGiven'] ?? 0}',
                    ),
                    ScoreListTile(
                      title: 'Connections Received',
                      count: '${details!.activityStats!['connectionReceived'] ?? 0}',
                    ),
                    ScoreListTile(
                      title: 'Business Received',
                      count: '${details!.activityStats!['businessReceived'] ?? 0}',
                    ),
                    ScoreListTile(
                      title: 'Testimonials Given',
                      count: '${details!.activityStats!['testimonialsGiven'] ?? 0}',
                    ),
                    ScoreListTile(
                      title: 'Attendance',
                      count: '${details!.activityStats!['attendance'] ?? 0}',
                    ),
                  ] else ...[
                    ScoreListTile(
                      title: 'Connections',
                      count: '${score.connectionS ?? 0}',
                    ),
                    ScoreListTile(
                      title: 'Total PERSONAL MEET',
                      count: '${score.meetups ?? 0}',
                    ),
                    ScoreListTile(
                      title: 'Total Business Received',
                      count: '${score.businessReceived ?? 0}',
                    ),
                    ScoreListTile(
                      title: 'Testimonials',
                      count: '${score.testimonials ?? 0}',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileListTile extends StatelessWidget {
  const ProfileListTile({
    super.key,
    required this.icon,
    required this.title,
  });

  final String icon, title;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SvgPicture.asset(
        icon,
        colorFilter: ColorFilter.mode(
          AppColors.darkGrey,
          BlendMode.srcIn,
        ),
      ),
      contentPadding: EdgeInsets.zero,
      dense: true,
      visualDensity: VisualDensity(vertical: -4),
      title: HeaderTextBlack(
        title: title,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    );
  }
}

class ScoreListTile extends StatelessWidget {
  const ScoreListTile({
    super.key,
    required this.title,
    required this.count,
  });

  final String title, count;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity(vertical: -3),
      title: HeaderTextBlack(
        title: title,
        fontSize: 16,
        fontWeight: FontWeight.w300,
      ),
      trailing: HeaderTextPrimary(
        title: count,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
