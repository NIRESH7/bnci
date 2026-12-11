import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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
import 'package:bnci/views/widgets/custom_date_picker.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class AddMeetup extends StatefulWidget {
  const AddMeetup({super.key});

  @override
  State<AddMeetup> createState() => _AddMeetupState();
}

class _AddMeetupState extends State<AddMeetup> {
  late HomeController homeController;
  final formKey = GlobalKey<FormState>();
  late TextEditingController meetupLocationController,
      discussionController,
      meetupDateController;

  List<Member> members = [];
  String selectedInvitedBy = 'Myself';
  int? selectedMemberId;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    meetupLocationController = TextEditingController();
    discussionController = TextEditingController();
    meetupDateController = TextEditingController();
    homeController.setMeetupWith = null;
    selectedMemberId = null;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        getMembers();
      },
    );
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    meetupLocationController.dispose();
    discussionController.dispose();
    meetupDateController.dispose();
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

  Future<void> addMeetUp() async {
    final meetupMemberId = selectedMemberId ?? homeController.meetupWith;
    if (meetupMemberId == null || meetupMemberId <= 0) {
      CustomToast.show(
        context,
        title: 'Please select a member from the list',
      );
      return;
    }

    final response = await homeController.addMeetup(
      meetupWith: meetupMemberId,
      meetupLocation: meetupLocationController.text.trim(),
      discussion: discussionController.text.trim(),
      meetupDate: meetupDateController.text.trim(),
      invitedBy: selectedInvitedBy,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: '${response.data}');
      // Trigger background refresh so home screen counts update immediately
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

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Add PERSONAL MEET'),
        body: Builder(builder: (context) {
          if (homeController.membersData.status == Status.LOADING) {
            return CustomLoadingIndicator();
          } else {
            return Form(
              key: formKey,
              child: ListView(
                padding: EdgeInsets.all(15),
                children: [
                  HeaderTextWithReq(title: 'PERSONAL MEET With'),
                  SizedBox(height: 6),
                  ReferringMemberAutoComplete(
                    items: members,
                    hintText: 'PERSONAL MEET With',
                    selectedMemberId: selectedMemberId,
                    onSelected: (member) {
                      homeController.setMeetupWith = member.id;
                      setState(() {
                        selectedMemberId = member.id;
                      });
                    },
                    onCleared: () {
                      homeController.setMeetupWith = null;
                      setState(() {
                        selectedMemberId = null;
                      });
                    },
                  ),
                  SizedBox(height: 10),
                  HeaderTextWithReq(title: 'PERSONAL MEET Location'),
                  SizedBox(height: 6),
                  CustomTextField(
                    controller: meetupLocationController,
                    hintText: 'Enter PERSONAL MEET Location',
                    inputType: TextInputType.text,
                    inputAction: TextInputAction.next,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter meetup location';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 10),
                  HeaderTextWithReq(title: 'Discussion'),
                  SizedBox(height: 6),
                  CustomTextField(
                    controller: discussionController,
                    hintText: 'Enter Your Discussion',
                    inputType: TextInputType.text,
                    inputAction: TextInputAction.done,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter discussion';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 10),
                  HeaderTextWithReq(
                    title: 'PERSONAL MEET Date',
                    isReq: false,
                  ),
                  SizedBox(height: 6),
                  CustomTextField(
                    controller: meetupDateController,
                    hintText: 'Select meetup date',
                    inputType: TextInputType.text,
                    inputAction: TextInputAction.done,
                    isReadOnly: true,
                    onTap: () async {
                      final DateTime? pickedDate =
                          await CustomDatePicker().selectCustomLast7DaysDate(
                        context,
                      );
                      if (pickedDate != null) {
                        meetupDateController.text =
                            DateFormat('dd-MMM-yyyy').format(pickedDate);
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select meetup date';
                      }
                      final parsedDate = DateFormat('dd-MMM-yyyy').parse(value);
                      final today = DateTime.now();
                      final todayDate =
                          DateTime(today.year, today.month, today.day);
                      final firstAllowed =
                          todayDate.subtract(const Duration(days: 6));
                      final selectedDate = DateTime(
                        parsedDate.year,
                        parsedDate.month,
                        parsedDate.day,
                      );
                      if (selectedDate.isBefore(firstAllowed) ||
                          selectedDate.isAfter(todayDate)) {
                        return 'Please select a date within the last 7 days';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 10),
                  HeaderTextWithReq(title: 'Invited By', isReq: false),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Myself'),
                          value: 'Myself',
                          groupValue: selectedInvitedBy,
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                selectedInvitedBy = val;
                              });
                            }
                          },
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Invited By'),
                          value: 'Invited By',
                          groupValue: selectedInvitedBy,
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                selectedInvitedBy = val;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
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
                      title: 'Create PERSONAL MEET',
                      onTap: () async {
                        if (formKey.currentState!.validate()) {
                          await addMeetUp();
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
