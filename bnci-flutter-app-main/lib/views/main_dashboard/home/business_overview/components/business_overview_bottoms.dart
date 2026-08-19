import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/business_received_model.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/model/home_model.dart';
import 'package:bnci/model/team_call_model.dart';
import 'package:bnci/model/testimonial_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/status_extensions.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/home/business_overview/components/business_overview_containers.dart';
import 'package:bnci/views/main_dashboard/home/home.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_drop_downs.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_tabbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class BusinessOverviewBottomSheets {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Future<dynamic> showReceivedBottomSheet(
    BuildContext context, {
    required BusinessReceivedData businessReceivedData,
  }) async {
    final homeController = context.read<HomeController>();

    Future<void> businessStatusUpdate({
      required int id,
      required String status,
      bool isReject = false,
    }) async {
      final response = await homeController.businessStatusUpdate(
        id: id,
        status: status,
        isReject: isReject,
      );

      if (!context.mounted) return;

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

    Future<void> addAppreciationConnection({required int id}) async {
      final response = await homeController.addAppreciationConnection(
        connectionId: id,
        amount: amountController.text,
        remarks: remarksController.text.trim(),
      );

      if (!context.mounted) return;

      if (response.status == Status.COMPLETED) {
        CustomToast.show(context, title: '${response.data}');
        amountController.clear();
        remarksController.clear();
        Navigator.pop(context);
      } else {
        ExceptionHandler.handleUiException(
          context: context,
          status: response.status,
          message: response.message,
        );
      }
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final homeControllerWatch = context.watch<HomeController>();
        return Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: BottomSheetContainer(
            children: [
              ProfileListTile(
                image: businessReceivedData.whoGiveBusiness?.image ?? '',
                name:
                    businessReceivedData.whoGiveBusiness?.name?.capitalize() ??
                        '',
                designation: businessReceivedData.whoGiveBusiness?.designation
                        ?.capitalize() ??
                    '',
              ),
              const SizedBox(height: 15),
              ListTile(
                leading: CircleContainer(
                  icon: AppIcons.businessReceived,
                  color: AppColors.primaryLightBg,
                  iconColor: AppColors.primary,
                  iconSize: 24,
                  size: 35,
                ),
                title: const Padding(
                  padding: EdgeInsets.only(left: 20),
                  child: HeaderTextPrimary(
                    title: 'Referred you to',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              BusinessReceivedProfileListTile(
                detail: businessReceivedData.referingMemberDetails ??
                    BusinessReferingMemberDetails(),
              ),
              SizedBox(height: 15),
              if (businessReceivedData.connectionStatus != "accept") ...[
                Form(
                  key: _formKey,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeaderTextWithReq(title: 'Business Amount'),
                        const SizedBox(height: 8),
                        CustomTextField(
                          controller: amountController,
                          hintText: 'Enter business amount',
                          inputType: TextInputType.number,
                          inputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter business amount';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        HeaderTextWithReq(title: 'Remarks'),
                        const SizedBox(height: 8),
                        CustomTextField(
                          controller: remarksController,
                          hintText: 'Enter Your remarks',
                          maxLines: 2,
                          inputType: TextInputType.multiline,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter remarks';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (homeControllerWatch.appreciationResponse.status ==
                    Status.LOADING) ...[
                  const ButtonProgressBar(),
                ] else ...[
                  CustomFullButton(
                    title: 'Accept',
                    onTap: () async {
                      await addAppreciationConnection(
                        id: businessReceivedData.id ?? 0,
                      );
                    },
                  ),
                ],
                if (homeControllerWatch.rejectBusinessResponse.status ==
                    Status.LOADING) ...[
                  const ButtonProgressBar(),
                ] else ...[
                  CustomOutLineButton(
                    title: 'Reject',
                    onTap: () async {
                      await businessStatusUpdate(
                        id: businessReceivedData.id ?? 0,
                        status: "reject",
                        isReject: true,
                      );
                    },
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  final TextEditingController notesController = TextEditingController();

  Future<dynamic> showTestimonialBottomSheet(
    BuildContext context, {
    required TestimonialsData testimonialData,
    required int index,
  }) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: BottomSheetContainer(
            children: [
              ProfileListTile(
                image: testimonialData.giverImage ?? '',
                name: testimonialData.giverName?.capitalize() ?? '',
                designation:
                    testimonialData.giverCompanyName?.capitalize() ?? '',
              ),
              const SizedBox(height: 15),
              ListTile(
                leading: CircleContainer(
                  icon: AppIcons.businessReceived,
                  color: AppColors.primaryLightBg,
                  iconColor: AppColors.primary,
                  iconSize: 24,
                  size: 35,
                ),
                title: Padding(
                  padding: EdgeInsets.only(left: 20),
                  child: HeaderTextPrimary(
                    title: 'Testimonial ${index == 1 ? "to" : "from"}',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              ProfileListTile(
                image: testimonialData.receiverImage ?? '',
                name: testimonialData.receiverName?.capitalize() ?? '',
                designation:
                    testimonialData.receiverCompanyName?.capitalize() ?? '',
              ),
              const SizedBox(height: 20),
              IconTitleValueRow(
                iconPath: "",
                title: 'Testimonial Status',
                value: testimonialData.approvalStatus?.capitalize() ?? '',
              ),
              const SizedBox(height: 20),
              IconTitleValueRow(
                iconPath: "",
                title: 'Rating',
                widget: buildStarRating(
                  (testimonialData.rating ?? 0).toDouble(),
                ),
                value: '',
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HeaderTextWithReq(
                  title: 'Review',
                  isReq: false,
                ),
              ),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BodyTextHint(
                  title: testimonialData.review ?? '',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Widget buildStarRating(double rating) {
    return Row(
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, color: Colors.amber, size: 18);
        } else if (index < rating) {
          return Icon(Icons.star_half, color: Colors.amber, size: 18);
        } else {
          return Icon(Icons.star_border, color: Colors.amber, size: 18);
        }
      }),
    );
  }

  Future<dynamic> showAppreciationBottomSheet(
    BuildContext context, {
    required AppreciationData appreciationData,
    required int index,
  }) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: BottomSheetContainer(
            children: [
              ProfileListTile(
                image: appreciationData.giverImage ?? '',
                name: appreciationData.giverName?.capitalize() ?? '',
                designation:
                    appreciationData.giverCompanyName?.capitalize() ?? '',
              ),
              const SizedBox(height: 15),
              ListTile(
                leading: CircleContainer(
                  icon: AppIcons.businessReceived,
                  color: AppColors.primaryLightBg,
                  iconColor: AppColors.primary,
                  iconSize: 24,
                  size: 35,
                ),
                title: Padding(
                  padding: EdgeInsets.only(left: 20),
                  child: HeaderTextPrimary(
                    title: 'Testimonial ${index == 1 ? "to" : "from"}',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              ProfileListTile(
                image: appreciationData.receiverImage ?? '',
                name: appreciationData.receiverName?.capitalize() ?? '',
                designation:
                    appreciationData.receiverCompanyName?.capitalize() ?? '',
              ),
              const SizedBox(height: 20),
              IconTitleValueRow(
                iconPath: "",
                title: 'Amount',
                value: '₹${appreciationData.businessAmount ?? ' '}',
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HeaderTextWithReq(
                  title: 'Remarks',
                  isReq: false,
                ),
              ),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BodyTextHint(
                  title: appreciationData.remarks?.capitalize() ?? '',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Future<dynamic> showAcceptedBottomSheet(
    BuildContext context, {
    required bool isAdded,
    required BusinessReceivedData businessReceivedData,
  }) async {
    final formKey = GlobalKey<FormState>();
    final TextEditingController notesController = TextEditingController();

    String referralStatus(String status) {
      switch (status) {
        case "call":
          return "Told them you would call";
        case "givenYourCard":
          return "Given Your Card";
        default:
          return "Told them you would call";
      }
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Form(
            key: formKey,
            child: BottomSheetContainer(
              children: [
                ProfileListTile(
                  image: businessReceivedData.whoGiveBusiness?.image ?? '',
                  name: businessReceivedData.whoGiveBusiness?.name
                          ?.capitalize() ??
                      '',
                  designation: businessReceivedData.whoGiveBusiness?.designation
                          ?.capitalize() ??
                      '',
                ),
                const SizedBox(height: 15),
                ListTile(
                  leading: CircleContainer(
                    icon: AppIcons.businessReceived,
                    color: AppColors.primaryLightBg,
                    iconColor: AppColors.primary,
                    iconSize: 24,
                    size: 35,
                  ),
                  title: const Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: HeaderTextPrimary(
                      title: 'Referred you to',
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                BusinessReceivedProfileListTile(
                  detail: businessReceivedData.referingMemberDetails ??
                      BusinessReferingMemberDetails(),
                ),
                const SizedBox(height: 20),
                IconTitleValueRow(
                  iconPath: AppIcons.businessReceivedBlack,
                  title: 'Referral Status',
                  value:
                      referralStatus(businessReceivedData.referalStatus ?? ''),
                ),
                const SizedBox(height: 15),
                IconTitleValueRow(
                  iconPath: AppIcons.calender,
                  title: 'Connected Date',
                  value: businessReceivedData.connectionDate ?? '',
                ),
                const SizedBox(height: 20),
                if (isAdded) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      children: const [
                        SizedBox(width: 2),
                        Icon(Icons.note_alt_outlined,
                            color: AppColors.darkText),
                        SizedBox(width: 10),
                        HeaderTextBlack(
                          title: 'Thanks Note',
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        Spacer(),
                        AcceptedStatusContainer(
                          title: 'Added',
                          textColor: GenericColors.darkGreen,
                          containerColor: GenericColors.lightGreen,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: BodyTextHint(
                      title:
                          'Attend weekly meetings, workshops, and mentorship sessions.',
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 15),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      children: const [
                        SizedBox(width: 2),
                        Icon(Icons.note_alt_outlined,
                            color: AppColors.darkText),
                        SizedBox(width: 10),
                        HeaderTextBlack(
                          title: 'Thanks Note',
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: CustomTextField(
                      controller: notesController,
                      hintText:
                          'Enter Thanks Note (For e.g. Thanks for referring)',
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter thanks note";
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (context.watch<HomeController>().apiResponse.status ==
                      Status.LOADING) ...[
                    ButtonProgressBar(),
                  ] else ...[
                    CustomFullButton(
                      title: 'Accept',
                      onTap: () async {
                        if (!formKey.currentState!.validate()) return;
                        final homeController = context.read<HomeController>();
                        final response = await homeController.addThanksNotes(
                          referringMember:
                              businessReceivedData.whoGiveBusiness?.id ?? 0,
                          referredTo:
                              businessReceivedData.whoGiveBusiness?.id ?? 0,
                          thankNote: notesController.text.trim(),
                        );
                        if (!context.mounted) return;
                        if (response.status == Status.COMPLETED) {
                          CustomToast.show(context, title: '${response.data}');
                          Navigator.pop(context);
                          await homeController.getAcceptedBusiness();
                        } else {
                          ExceptionHandler.handleUiException(
                            context: context,
                            status: response.status,
                            message: response.message,
                          );
                        }
                      },
                    )
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<dynamic> showConnectionBottomSheet(BuildContext context,
      {required Connections connections}) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: BottomSheetContainer(
            children: [
              ConnectionReferProfile(
                connections: connections,
              ),
              const SizedBox(height: 15),
              ListTile(
                leading: CircleContainer(
                  icon: AppIcons.connections,
                  color: AppColors.primaryLightBg,
                  iconColor: AppColors.primary,
                  iconSize: 16,
                  size: 35,
                ),
                title: const Padding(
                  padding: EdgeInsets.only(left: 20),
                  child: HeaderTextPrimary(
                    title: 'Connected To',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              ConnectionReferredToProfile(
                connections: connections,
              ),
              const SizedBox(height: 20),
              IconTitleValueRow(
                iconPath: AppIcons.calender,
                title: 'Connected Date',
                value: connections.connectionDate ?? '',
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 15, right: 10),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      AppIcons.noteEdit,
                    ),
                    SizedBox(width: 10),
                    HeaderTextBlack(
                      title: 'Thanks Note Status',
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                    SizedBox(width: 10),
                    Spacer(),
                    ConnectionAcceptedStatusContainer(
                      status: ConnectionStatus.pending,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),
            ],
          ),
        );
      },
    );
  }

  Future<void> showTeamCallBottomSheet(
    BuildContext context, {
    required List<TeamMembers> teamMembers,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: BottomSheetContainer(
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 15),
                child: HeaderTextBlack(
                  title: 'Team Members',
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              ListView.separated(
                itemCount: teamMembers.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.only(bottom: 15),
                separatorBuilder: (_, __) => const CustomDivider(),
                itemBuilder: (context, index) {
                  final member = teamMembers[index];

                  return ProfileListTile(
                    image: member.teamMemberImage ?? '',
                    name: member.teamMemberName?.capitalize() ?? '',
                    designation:
                        member.teamMemberDesignation?.capitalize() ?? '',
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class ConnectionAcceptedStatusContainer extends StatelessWidget {
  const ConnectionAcceptedStatusContainer({
    super.key,
    required this.status,
  });

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final Color textColor;
    final Color containerColor;

    switch (status) {
      case ConnectionStatus.notYetAccepted:
      case ConnectionStatus.pending:
        textColor = GenericColors.darkYellow;
        containerColor = GenericColors.lightYellow;
        break;
      case ConnectionStatus.rejected:
        textColor = GenericColors.darkRed;
        containerColor = GenericColors.lightRed;
        break;
      case ConnectionStatus.added:
        textColor = GenericColors.darkGreen;
        containerColor = GenericColors.lightGreen;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(35),
      ),
      child: Center(
        child: BodyTextColors(
          title: status.readable,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textColor,
        ),
      ),
    );
  }
}

class ProfileListTile extends StatelessWidget {
  const ProfileListTile({
    super.key,
    required this.image,
    required this.name,
    required this.designation,
  });

  final String image, name, designation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 63,
            width: 63,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: CustomNetworkImage(
              imageUrl: image,
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderTextBlack(
                  title: name,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 5),
                BodyTextHint(
                  title: designation,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BusinessReceivedProfileListTile extends StatelessWidget {
  const BusinessReceivedProfileListTile({
    super.key,
    required this.detail,
  });

  final BusinessReferingMemberDetails detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRow(
              icon: AppIcons.profile,
              value: detail.referingMember?.capitalize(),
              color: AppColors.darkText),
          const SizedBox(height: 10),
          _buildRow(
              icon: AppIcons.locationOutLine,
              value: detail.address?.capitalize(),
              color: AppColors.darkGrey),
          const SizedBox(height: 10),
          _buildRow(
            icon: AppIcons.note,
            value: detail.requirements?.capitalize(),
            color: AppColors.darkGrey,
          ),
          const SizedBox(height: 10),
          _buildRow(
            icon: AppIcons.call,
            value: detail.referingPersonContact,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildRow({
    required String icon,
    String? value,
    required Color color,
  }) {
    if (value == null || value.isEmpty) {
      return const SizedBox();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey.shade100,
          ),
          padding: EdgeInsets.all(8),
          child: SvgPicture.asset(
            icon,
            height: 18,
            width: 18,
            colorFilter: const ColorFilter.mode(
              AppColors.darkText,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: BodyTextColors(
            title: value,
            fontSize: 16,
            fontWeight:
                color == AppColors.darkText ? FontWeight.w500 : FontWeight.w400,
            color: color,
          ),
        ),
      ],
    );
  }
}

class ConnectionReferProfile extends StatelessWidget {
  const ConnectionReferProfile({
    super.key,
    required this.connections,
  });

  final Connections connections;

  @override
  Widget build(BuildContext context) {
    final detail = connections.referingMemberDetails;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRow(
              icon: AppIcons.profile,
              value: detail?.referingMember?.capitalize(),
              color: AppColors.darkText),
          const SizedBox(height: 10),
          _buildRow(
              icon: AppIcons.locationOutLine,
              value: detail?.address?.capitalize(),
              color: AppColors.darkGrey),
          const SizedBox(height: 10),
          _buildRow(
            icon: AppIcons.note,
            value: detail?.requirements?.capitalize(),
            color: AppColors.darkGrey,
          ),
          const SizedBox(height: 10),
          _buildRow(
            icon: AppIcons.calender,
            value: detail?.connectionDate,
            color: AppColors.darkGrey,
          ),
          const SizedBox(height: 10),
          _buildRow(
            icon: AppIcons.call,
            value: detail?.referingPersonContact,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildRow({
    required String icon,
    String? value,
    required Color color,
  }) {
    if (value == null || value.isEmpty) {
      return const SizedBox();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey.shade100,
          ),
          padding: EdgeInsets.all(8),
          child: SvgPicture.asset(
            icon,
            height: 18,
            width: 18,
            colorFilter: const ColorFilter.mode(
              AppColors.darkText,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: BodyTextColors(
            title: value,
            fontSize: 16,
            fontWeight:
                color == AppColors.darkText ? FontWeight.w500 : FontWeight.w400,
            color: color,
          ),
        ),
      ],
    );
  }
}

class ConnectionReferredToProfile extends StatelessWidget {
  const ConnectionReferredToProfile({super.key, required this.connections});

  final Connections connections;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 63,
            width: 63,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: CustomNetworkImage(
              imageUrl: connections.referedToMemberDetails?.image ?? '',
            ),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeaderTextBlack(
                  title:
                      connections.referedToMemberDetails?.name?.capitalize() ??
                          '',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 5),
                BodyTextHint(
                  title: connections.referingMemberDetails?.address
                          ?.capitalize() ??
                      '',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                SizedBox(height: 5),
                HeaderTextPrimary(
                  title: connections.referedToMemberDetails?.phoneNumber ?? '',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class IconTitleValueRow extends StatelessWidget {
  final String iconPath;
  final String title;
  final String value;
  final double iconSize;
  final double fontSize;
  final Widget? widget;

  const IconTitleValueRow({
    super.key,
    required this.iconPath,
    required this.title,
    required this.value,
    this.iconSize = 24,
    this.fontSize = 16,
    this.widget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (iconPath.isNotEmpty) ...[
            SvgPicture.asset(
              iconPath,
              height: iconSize,
              width: iconSize,
              colorFilter: const ColorFilter.mode(
                AppColors.darkText,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: HeaderTextBlack(
              title: title,
              fontSize: fontSize,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(width: 10),
          if (widget != null)
            widget!
          else
            Expanded(
              child: BodyTextHint(
                title: value,
                fontSize: fontSize,
                fontWeight: FontWeight.w400,
                // overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            )
        ],
      ),
    );
  }
}
