import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/members_model.dart';
import 'package:bnci/model/team_call_model.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_date_picker.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class AddTeamCall extends StatefulWidget {
  const AddTeamCall({super.key});

  @override
  State<AddTeamCall> createState() => _AddTeamCallState();
}

class _AddTeamCallState extends State<AddTeamCall> {
  late HomeController homeController;

  late TextEditingController clientNameController,
      locationController,
      timeController,
      dateController;

  List<Member> memberList = [];
  List<Member> selectedMembers = [];
  List<int> selectedMemberIds = [];

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    homeController = context.read<HomeController>();
    clientNameController = TextEditingController();
    locationController = TextEditingController();
    timeController = TextEditingController();
    dateController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      getMembers();
    });
  }

  @override
  void dispose() {
    clientNameController.dispose();
    timeController.dispose();
    locationController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> getMembers() async {
    final response = await homeController.getAllMembers();
    if (!mounted) return;

    if (response.status == Status.COMPLETED) {
      setState(() {
        memberList = response.data ?? [];
      });
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> addTeamCall() async {
    final response = await homeController.addTeamCall(
      teamCallData: TeamCallData(
        clientName: clientNameController.text.trim(),
        location: locationController.text.trim(),
        date: dateController.text,
        time: timeController.text,
      ),
      teamMemberIds: selectedMemberIds,
    );
    if (!mounted) return;

    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: '${response.data}');
      context.pop();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  void onMemberSelected(Member member) {
    if (selectedMemberIds.contains(member.id)) return;

    setState(() {
      selectedMembers.add(member);
      selectedMemberIds.add(member.id!);
    });
  }

  void onMemberRemoved(Member member) {
    setState(() {
      selectedMembers.removeWhere((m) => m.id == member.id);
      selectedMemberIds.remove(member.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();

    return CustomSafeArea(
      color: AppColors.scaffoldBackground,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Add Team Call'),
        body: Builder(builder: (context) {
          switch (homeController.membersData.status) {
            case Status.INITIAL:
            case Status.LOADING:
              return CustomLoadingIndicator();
            case Status.COMPLETED:
              return Form(
                key: formKey,
                child: ListView(
                  padding: const EdgeInsets.all(10),
                  children: [
                    HeaderTextWithReq(title: 'Select Member'),
                    SizedBox(height: 8),
                    TeamMemberAutoComplete(
                      members: memberList,
                      selectedMembers: selectedMembers,
                      onSelected: onMemberSelected,
                      onRemoved: onMemberRemoved,
                    ),
                    SizedBox(height: 15),
                    HeaderTextWithReq(title: 'Title'),
                    SizedBox(height: 8),
                    CustomTextField(
                      controller: clientNameController,
                      hintText: 'Enter title',
                      inputType: TextInputType.text,
                      inputAction: TextInputAction.next,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter client name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 15),
                    HeaderTextWithReq(title: 'Location'),
                    SizedBox(height: 8),
                    CustomTextField(
                      controller: locationController,
                      hintText: 'Enter Your location',
                      inputType: TextInputType.text,
                      inputAction: TextInputAction.done,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter discussion';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 15),
                    HeaderTextWithReq(title: 'Date'),
                    SizedBox(height: 8),
                    CustomTextField(
                      controller: dateController,
                      hintText: 'Select date',
                      inputType: TextInputType.text,
                      isReadOnly: true,
                      onTap: () async {
                        final selectDate =
                            await CustomDatePicker().selectCustomLast7DaysDate(
                          context,
                        );
                        if (selectDate != null) {
                          dateController.text =
                              DateFormat('dd-MM-yyyy').format(selectDate);
                        }
                      },
                      inputAction: TextInputAction.done,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please select date';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 15),
                    HeaderTextWithReq(title: 'Time'),
                    SizedBox(height: 8),
                    CustomTextField(
                      controller: timeController,
                      hintText: 'Select Time',
                      inputType: TextInputType.text,
                      isReadOnly: true,
                      onTap: () async {
                        TimeOfDay? pickedTime = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                          builder: (context, child) {
                            return MediaQuery(
                              data: MediaQuery.of(context)
                                  .copyWith(alwaysUse24HourFormat: false),
                              child: Theme(
                                data: ThemeData(
                                  colorScheme: const ColorScheme.light(
                                    primary: AppColors.primary,
                                    onPrimary: Colors.white,
                                    onSurface: Colors.black,
                                  ),
                                  textButtonTheme: TextButtonThemeData(
                                    style: TextButton.styleFrom(
                                        foregroundColor: AppColors.primary),
                                  ),
                                  useMaterial3: false,
                                ),
                                child: child!,
                              ),
                            );
                          },
                        );
                        if (pickedTime != null) {
                          final now = DateTime.now();
                          final dateTime = DateTime(
                            now.year,
                            now.month,
                            now.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                          String formattedTime =
                              DateFormat('hh:mm a').format(dateTime);
                          timeController.text = formattedTime;
                        }
                      },
                      inputAction: TextInputAction.done,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please select time';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              );
            case Status.ERROR:
              return CustomErrorTextWidget(
                title: '${homeController.membersData.message}',
              );
          }
        }),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (homeController.membersData.status == Status.LOADING) ...[
              Container()
            ] else ...[
              homeController.apiResponse.status == Status.LOADING
                  ? ButtonProgressBar()
                  : CustomFullButton(
                      title: 'Submit',
                      onTap: () async {
                        if (formKey.currentState!.validate()) {
                          await addTeamCall();
                        }
                      },
                    )
            ],
          ],
        ),
      ),
    );
  }
}

class TeamMemberAutoComplete extends StatelessWidget {
  final List<Member> members;
  final List<Member> selectedMembers;
  final Function(Member) onSelected;
  final Function(Member) onRemoved;

  const TeamMemberAutoComplete({
    super.key,
    required this.members,
    required this.selectedMembers,
    required this.onSelected,
    required this.onRemoved,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Autocomplete<Member>(
          optionsBuilder: (TextEditingValue value) {
            if (value.text.trim().isEmpty) {
              return const Iterable<Member>.empty();
            }

            return members.where((m) {
              final query = value.text.toLowerCase();

              final isSelected = selectedMembers.any((s) => s.id == m.id);

              final matchesName = (m.name ?? '').toLowerCase().contains(query);

              final matchesPhone =
                  (m.phoneNumber ?? '').toLowerCase().contains(query);

              final matchesCompany =
                  (m.companyName ?? '').toLowerCase().contains(query);

              final matchesChapter =
                  (m.chapterName ?? '').toLowerCase().contains(query);

              final matchesTags = (m.businessTags ?? [])
                  .any((tag) => tag.toLowerCase().contains(query));

              return !isSelected &&
                  (matchesName ||
                      matchesPhone ||
                      matchesCompany ||
                      matchesChapter ||
                      matchesTags);
            }).toList();
          },
          displayStringForOption: (m) => m.name ?? '',
          onSelected: (member) {
            onSelected(member);
          },
          fieldViewBuilder: (context, textController, focusNode, _) {
            return CustomTextField(
              controller: textController,
              focusNode: focusNode,
              hintText: "Select team members",
              maxLines: 1,
              inputAction: TextInputAction.done,
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                color: AppColors.lightText,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final member = options.elementAt(index);
                    return ListTile(
                      visualDensity: VisualDensity(vertical: -3),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(
                            ApiRoutes.baseUrl + (member.image ?? '')),
                      ),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HeaderTextBlack(
                            title: member.name?.capitalize() ?? '',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          BodyTextHint(
                            title: member.companyName?.capitalize() ?? '',
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ],
                      ),
                      subtitle: HeaderTextBlack(
                        title: member.phoneNumber ?? '',
                        fontSize: 11,
                        fontWeight: FontWeight.w300,
                      ),
                      onTap: () => onSelected(member),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            AppIcons.businessHome,
                            color: AppColors.primary,
                            height: 12,
                          ),
                          SizedBox(width: 4),
                          HeaderTextPrimary(
                            title: member.chapterName?.capitalize() ?? '',
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: selectedMembers.map((member) {
            return Chip(
              backgroundColor: AppColors.lightText,
              label: HeaderTextBlack(
                title: member.name?.capitalize() ?? '',
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              deleteIcon: const Icon(
                Icons.close,
                size: 15,
                fontWeight: FontWeight.w700,
              ),
              onDeleted: () => onRemoved(member),
              deleteIconColor: AppColors.darkText,
              color: WidgetStatePropertyAll(
                  AppColors.primaryLight.withValues(alpha: .3)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: BorderSide(
                  color: Colors.transparent,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
