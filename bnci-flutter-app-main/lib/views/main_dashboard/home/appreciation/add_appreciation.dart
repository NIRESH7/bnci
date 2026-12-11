import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/members_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/home/connections/add_connection.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class AddAppreciation extends StatefulWidget {
  const AddAppreciation({super.key});

  @override
  State<AddAppreciation> createState() => _AddAppreciationState();
}

class _AddAppreciationState extends State<AddAppreciation> {
  late HomeController homeController;
  final formKey = GlobalKey<FormState>();
  late TextEditingController amountController, remarksDateController;

  List<Member> members = [];
  Member? selectedMember;
  String businessType = 'New';
  String? referralType;

  @override
  void initState() {
    homeController = context.read<HomeController>();
    amountController = TextEditingController();
    remarksDateController = TextEditingController();
    homeController.setMeetupWith = null;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        getMembers();
      },
    );
    super.initState();
  }

  @override
  void dispose() {
    remarksDateController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> getMembers() async {
    final response = await homeController.getAllMembers();
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      setState(() {
        members = response.data ?? [];
      });
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> addAppreciations() async {
    final selectedId = selectedMember?.id ?? homeController.meetupWith;
    if (selectedId == null || selectedId <= 0) {
      CustomToast.show(context, title: 'Please select a member', isError: true);
      return;
    }
    final comments = remarksDateController.text.trim();
    String remarksStr = comments;
    if (businessType.isNotEmpty) {
      if (referralType != null) {
        remarksStr =
            'Business Type: $businessType | Referral Type: $referralType | Comments: $comments';
      } else {
        remarksStr = 'Business Type: $businessType | Comments: $comments';
      }
    }
    final response = await homeController.addAppreciations(
      connectionMemberId: selectedId,
      amount: amountController.text.trim(),
      remarks: remarksStr,
      businessType: businessType,
      referralType: referralType,
      comments: comments,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      final data = response.data;
      final toastTitle = data is Map
          ? (data['message']?.toString() ?? 'Appreciation added')
          : '${data ?? 'Appreciation added'}';
      CustomToast.show(context, title: toastTitle);
      homeController.refreshHomeAndSlipStats();
      context.pop();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  String _display(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? '—' : text;
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.darkGrey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _memberDetailsCard() {
    final member = selectedMember;
    if (member == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 15),
        Text(
          'Member Details',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          decoration: BoxDecoration(
            color: GenericColors.lightBgColor.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.textFieldBorderColor),
          ),
          child: Column(
            children: [
              _detailRow('Name', _display(member.name)),
              _detailRow('Country', _display(member.country)),
              _detailRow('State', _display(member.state)),
              _detailRow('District', _display(member.district)),
            ],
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
        appBar: ActionBar(title: 'Add TCBV'),
        body: Builder(builder: (context) {
          if (homeController.membersData.status == Status.LOADING) {
            return CustomLoadingIndicator();
          } else {
            return Form(
              key: formKey,
              child: ListView(
                padding: EdgeInsets.all(15),
                children: [
                  HeaderTextWithReq(title: 'Search Member'),
                  SizedBox(height: 8),
                  ReferringMemberAutoComplete(
                    items: members,
                    hintText: 'Search member',
                    selectedMemberId: selectedMember?.id,
                    onSelected: (member) {
                      homeController.setMeetupWith = member.id;
                      setState(() {
                        selectedMember = member;
                      });
                    },
                    onCleared: () {
                      homeController.setMeetupWith = null;
                      setState(() {
                        selectedMember = null;
                      });
                    },
                  ),
                  _memberDetailsCard(),
                  SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Business Amount'),
                  SizedBox(height: 8),
                  CustomTextField(
                    controller: amountController,
                    hintText: 'Enter business amount',
                    inputType: TextInputType.number,
                    inputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter business amount';
                      }
                      if (!RegExp(r'^\d+$').hasMatch(value.trim())) {
                        return 'Please enter numbers only';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Business Type'),
                  SizedBox(height: 8),
                  InputDecorator(
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 15,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      businessType,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.darkText,
                      ),
                    ),
                  ),
                  SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Referral Type'),
                  SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: referralType,
                    hint: const Text('Select Referral Type'),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 15,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'Inside', child: Text('Inside')),
                      DropdownMenuItem(
                          value: 'Outside', child: Text('Outside')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        referralType = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select referral type';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Comments'),
                  SizedBox(height: 8),
                  CustomTextField(
                    controller: remarksDateController,
                    hintText: 'Enter Your comments',
                    maxLines: 3,
                    inputType: TextInputType.multiline,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter comments';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                ],
              ),
            );
          }
        }),
        bottomNavigationBar: homeController.membersData.status == Status.LOADING
            ? SizedBox(height: 5)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (homeController.apiResponse.status == Status.LOADING) ...[
                    ButtonProgressBar(),
                  ] else ...[
                    CustomFullButton(
                      title: 'Submit',
                      onTap: () async {
                        if (formKey.currentState!.validate()) {
                          await addAppreciations();
                        }
                      },
                    ),
                  ]
                ],
              ),
      ),
    );
  }
}
