import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/model/members_model.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/constants/themes.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class AddConnection extends StatefulWidget {
  const AddConnection({super.key});

  @override
  State<AddConnection> createState() => _AddConnectionState();
}

class _AddConnectionState extends State<AddConnection> {
  late HomeController homeController;
  late TextEditingController mobileNumberController,
      addressController,
      requirementController,
      referredToController,
      notesController,
      memberSearchController;
  final formKey = GlobalKey<FormState>();

  List<Member> allMembers = [];
  List<Member> members = [];
  /// `true` = My Chapter, `false` = Global (default so all members are visible)
  bool _myChapterOnly = false;
  int? _selectedMemberId;
  final FlutterNativeContactPicker _contactPicker =
      FlutterNativeContactPicker();

  String? referralType;
  String referralRating = 'Good';

  @override
  void initState() {
    homeController = context.read<HomeController>();
    mobileNumberController = TextEditingController();
    addressController = TextEditingController();
    referredToController = TextEditingController();
    requirementController = TextEditingController();
    notesController = TextEditingController();
    memberSearchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.clearReferralStatus();
      homeController.setReferringMember = null;
      getMembers();
    });
    super.initState();
  }

  @override
  void dispose() {
    mobileNumberController.dispose();
    addressController.dispose();
    requirementController.dispose();
    referredToController.dispose();
    notesController.dispose();
    memberSearchController.dispose();
    super.dispose();
  }

  void _clearMemberSelection() {
    _selectedMemberId = null;
    homeController.setReferringMember = null;
    referralType = null;
    memberSearchController.clear();
  }

  void _onMemberSelected(Member member) {
    final id = member.id;
    if (id == null || id <= 0) {
      CustomToast.show(context, title: 'Invalid member selected. Please try again.');
      return;
    }
    _selectedMemberId = id;
    homeController.setReferringMember = id;
    memberSearchController.text = member.name ?? '';

    final profile = context.read<ProfileController>().profileData.data;
    if (profile != null) {
      final myChapterId = profile.chapterId;
      final myChapterName = profile.chapterName?.toLowerCase().trim() ?? '';
      final sameId = myChapterId != null &&
          member.chapterId != null &&
          member.chapterId == myChapterId;
      final memberChapterName = member.chapterName?.toLowerCase().trim() ?? '';
      final sameName = myChapterName.isNotEmpty &&
          memberChapterName.isNotEmpty &&
          memberChapterName == myChapterName;
      setState(() {
        referralType = (sameId || sameName) ? 'Inside' : 'Outside';
      });
    } else {
      setState(() {});
    }
  }

  Future<void> addConnections() async {
    final selectedId = _selectedMemberId ?? homeController.referringMember;
    if (selectedId == null || selectedId <= 0) {
      CustomToast.show(
        context,
        title: 'Please select a member from the list',
      );
      return;
    }

    final connections = Connections(
      referingMember: referredToController.text.trim(),
      referedTo: selectedId,
      referingPersonContact: '+91-${mobileNumberController.text.trim()}',
      address: addressController.text.trim(),
      location: null,
      referralType: referralType,
      referralRating: referralRating,
      requirements: requirementController.text.trim(),
      note: notesController.text.trim(),
    );
    final response =
        await homeController.addConnection(connections: connections);
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      final data = response.data;
      final title = data is Map
          ? (data['message']?.toString() ?? 'Connection added')
          : (data?.toString() ?? 'Connection added');
      CustomToast.show(context, title: title);
      context.pop();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> getMembers() async {
    final profileController = context.read<ProfileController>();
    if (profileController.profileData.data == null) {
      await profileController.getProfile();
    }

    final response = await homeController.getAllMembers();
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      setState(() {
        allMembers = response.data ?? [];
        members = _applyMemberFilter(allMembers);
      });
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  List<Member> _applyMemberFilter(List<Member> source, {bool? myChapterOnly}) {
    final chapterOnly = myChapterOnly ?? _myChapterOnly;
    final activeOnly =
        source.where((member) => member.isActiveForConnection).toList();

    if (!chapterOnly) return List<Member>.from(activeOnly);

    final profile = context.read<ProfileController>().profileData.data;
    final myChapterId = profile?.chapterId;
    final rawMyChapter = profile?.chapterName?.toLowerCase().trim() ?? '';
    final myChapterName =
        (rawMyChapter.isEmpty ||
                rawMyChapter == 'no chapter assigned' ||
                rawMyChapter == '-' ||
                rawMyChapter == 'n/a')
            ? ''
            : rawMyChapter;

    if (myChapterId == null && myChapterName.isEmpty) {
      return <Member>[];
    }

    return activeOnly.where((member) {
      if (!member.hasAssignedChapter) return false;
      final sameId = myChapterId != null &&
          member.chapterId != null &&
          member.chapterId == myChapterId;
      final memberChapterName = member.chapterName?.toLowerCase().trim() ?? '';
      final sameName =
          myChapterName.isNotEmpty && memberChapterName == myChapterName;
      return sameId || sameName;
    }).toList();
  }

  void _setMemberFilter({required bool myChapterOnly}) {
    if (_myChapterOnly == myChapterOnly) return;
    setState(() {
      _myChapterOnly = myChapterOnly;
      members = _applyMemberFilter(allMembers);
      _clearMemberSelection();
    });
  }

  Widget _buildMemberFilterChips() {
    final globalCount =
        _applyMemberFilter(allMembers, myChapterOnly: false).length;
    final chapterCount =
        _applyMemberFilter(allMembers, myChapterOnly: true).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _MemberFilterChip(
                label: 'My Chapter ($chapterCount)',
                selected: _myChapterOnly,
                onTap: () => _setMemberFilter(myChapterOnly: true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MemberFilterChip(
                label: 'Global ($globalCount)',
                selected: !_myChapterOnly,
                onTap: () => _setMemberFilter(myChapterOnly: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${members.length} member${members.length == 1 ? '' : 's'}',
          style: AppTextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.darkGrey,
          ).textStyle,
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
        appBar: ActionBar(title: 'Connection'),
        body: Builder(builder: (context) {
          if (homeController.membersData.status == Status.LOADING) {
            return CustomLoadingIndicator();
          } else {
            return Form(
              key: formKey,
              child: ListView(
                padding: EdgeInsets.all(15),
                children: [
                  HeaderTextWithReq(title: 'Search Member', isReq: false),
                  SizedBox(height: 8),
                  _buildMemberFilterChips(),
                  SizedBox(height: 10),
                  ReferringMemberAutoComplete(
                    key: ValueKey(_myChapterOnly ? 'chapter' : 'global'),
                    items: members,
                    hintText: 'Search Member',
                    controller: memberSearchController,
                    selectedMemberId: _selectedMemberId,
                    onSelected: _onMemberSelected,
                    onCleared: () {
                      setState(() {
                        _selectedMemberId = null;
                        homeController.setReferringMember = null;
                        referralType = null;
                      });
                    },
                  ),
                  if (_myChapterOnly && members.isEmpty && allMembers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'No members found in your chapter. Switch to Global to see all members.',
                      style: AppTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.darkGrey,
                      ).textStyle,
                    ),
                  ],
                  if (!_myChapterOnly && members.isEmpty && allMembers.isEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'No members available to select.',
                      style: AppTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.darkGrey,
                      ).textStyle,
                    ),
                  ],
                  // ReferringMemberDropDown(
                  //   dropdownValue: null,
                  //   items: members,
                  //   hintText: 'Select referring member',
                  //   onChanged: (value) {
                  //     homeController.setReferringMember = value;
                  //   },
                  //   validator: (value) =>
                  //   value == null
                  //       ? 'Please select a referring member'
                  //       : null,
                  // ),
                  SizedBox(height: 15),
                  HeaderTextWithReq(
                      title: 'Referring Person Name', isReq: false),
                  SizedBox(height: 8),
                  // ReferringMemberDropDown(
                  //   dropdownValue: null,
                  //   items: members,
                  //   hintText: 'Select referring to',
                  //   onChanged: (value) {
                  //     homeController.setReferredTo = value;
                  //   },
                  //   validator: (value) =>
                  //       value == null ? 'Please select a referring to' : null,
                  // ),
                  CustomTextField(
                    controller: referredToController,
                    hintText: 'Enter person name',
                    inputType: TextInputType.text,
                    inputAction: TextInputAction.next,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter referred to';
                      } else {
                        return null;
                      }
                    },
                    suffixWidget: IconButton(
                        onPressed: () async {
                          Future<bool> requestContactsPermission() async {
                            var status = await Permission.contacts.status;

                            if (status.isGranted) {
                              return true;
                            } else if (status.isDenied) {
                              var result = await Permission.contacts.request();
                              return result.isGranted;
                            } else if (status.isPermanentlyDenied) {
                              await openAppSettings();
                              return false;
                            }
                            return false;
                          }

                          bool permissionGranted =
                              await requestContactsPermission();
                          if (!permissionGranted) return;

                          try {
                            final Contact? contact =
                                await _contactPicker.selectContact();
                            if (contact != null) {
                              referredToController.text =
                                  contact.fullName ?? '';
                              final rawNum = contact.phoneNumbers?[0]
                                      .replaceAll(RegExp(r'\D'), '') ??
                                  '';
                              mobileNumberController.text = rawNum.length > 10
                                  ? rawNum.substring(rawNum.length - 10)
                                  : rawNum;
                            }
                          } catch (e) {
                            throw Exception('Error picking contact: $e');
                          }
                        },
                        icon: const Icon(Icons.contacts_outlined)),
                  ),
                  SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Referring Person Contact Number'),
                  SizedBox(height: 8),
                  CustomTextField(
                    controller: mobileNumberController,
                    hintText: '10 digit mobile number',
                    inputType: TextInputType.number,
                    inputAction: TextInputAction.next,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter mobile number';
                      } else if (value.length != 10) {
                        return 'Please enter 10 digit mobile number';
                      } else {
                        return null;
                      }
                    },
                    suffixWidget: IconButton(
                        onPressed: () async {
                          Future<bool> requestContactsPermission() async {
                            var status = await Permission.contacts.status;

                            if (status.isGranted) {
                              return true;
                            } else if (status.isDenied) {
                              var result = await Permission.contacts.request();
                              return result.isGranted;
                            } else if (status.isPermanentlyDenied) {
                              await openAppSettings();
                              return false;
                            }
                            return false;
                          }

                          bool permissionGranted =
                              await requestContactsPermission();
                          if (!permissionGranted) return;

                          try {
                            final Contact? contact =
                                await _contactPicker.selectContact();
                            if (contact != null) {
                              referredToController.text =
                                  contact.fullName ?? '';
                              final rawNum2 = contact.phoneNumbers?[0]
                                      .replaceAll(RegExp(r'\D'), '') ??
                                  '';
                              mobileNumberController.text = rawNum2.length > 10
                                  ? rawNum2.substring(rawNum2.length - 10)
                                  : rawNum2;
                            }
                          } catch (e) {
                            throw Exception('Error picking contact: $e');
                          }
                        },
                        icon: const Icon(Icons.contacts_outlined)),
                  ),
                  if (referralType != null) ...[
                    const SizedBox(height: 15),
                    HeaderTextWithReq(title: 'Referral Type', isReq: false),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            referralType == 'Inside' ? Icons.check_circle : Icons.info_outline,
                            color: referralType == 'Inside' ? Colors.green : Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$referralType Referral',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: referralType == 'Inside' ? Colors.green.shade800 : Colors.orange.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Address'),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: addressController,
                    hintText: 'Enter Address',
                    inputType: TextInputType.text,
                    inputAction: TextInputAction.next,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter address';
                      } else {
                        return null;
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Referral Rating', isReq: false),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Good'),
                          value: 'Good',
                          groupValue: referralRating,
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                referralRating = val;
                              });
                            }
                          },
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<String>(
                          title: const Text('Average'),
                          value: 'Average',
                          groupValue: referralRating,
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                referralRating = val;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Need'),
                  SizedBox(height: 8),
                  CustomTextField(
                    controller: requirementController,
                    hintText: 'Enter need',
                    inputType: TextInputType.text,
                    inputAction: TextInputAction.done,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter need';
                      } else {
                        return null;
                      }
                    },
                  ),
                  SizedBox(height: 15),
                  HeaderTextWithReq(title: 'Notes(optional)', isReq: false),
                  SizedBox(height: 8),
                  CustomTextField(
                    controller: notesController,
                    hintText: 'Enter notes',
                    inputType: TextInputType.multiline,
                    maxLines: 3,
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
                      title: 'Create Connection',
                      onTap: () async {
                        if (!formKey.currentState!.validate()) return;
                        final selectedId =
                            _selectedMemberId ?? homeController.referringMember;
                        if (selectedId == null || selectedId <= 0) {
                          CustomToast.show(
                            context,
                            title: 'Please select a member from the list',
                          );
                          return;
                        }
                        await addConnections();
                      },
                    ),
                  ]
                ],
              ),
      ),
    );
  }
}

class _MemberFilterChip extends StatelessWidget {
  const _MemberFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.textFieldBorderColor,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.darkText,
            ).textStyle,
          ),
        ),
      ),
    );
  }
}

class ConnectionCheckBoxListTile extends StatelessWidget {
  const ConnectionCheckBoxListTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        checkboxTheme: CheckboxThemeData(
          side: WidgetStateBorderSide.resolveWith(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return const BorderSide(
                  color: AppColors.primary,
                  width: 1,
                );
              }
              return const BorderSide(
                color: AppColors.primary,
                width: 1,
              );
            },
          ),
        ),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        checkColor: AppColors.scaffoldBackground,
        activeColor: AppColors.primary,
        visualDensity: const VisualDensity(vertical: -3),
        title: BodyTextHint(
          title: title,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

class ReferringMemberAutoComplete extends StatelessWidget {
  const ReferringMemberAutoComplete({
    super.key,
    required this.items,
    required this.onSelected,
    required this.hintText,
    this.controller,
    this.selectedMemberId,
    this.onCleared,
  });

  final List<Member> items;
  final Function(Member) onSelected;
  final String hintText;
  final TextEditingController? controller;
  final int? selectedMemberId;
  final VoidCallback? onCleared;

  static String? _memberImageUrl(String? image) {
    final path = (image ?? '').trim();
    if (path.isEmpty || path == 'null') return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '${ApiRoutes.baseUrl}$path';
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<Member>(
      displayStringForOption: (Member option) => option.name ?? '',
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return items;
        }

        final query = textEditingValue.text.toLowerCase();

        return items.where((member) {
          final matchesName = (member.name ?? '').toLowerCase().contains(query);

          final matchesPhone =
              (member.phoneNumber ?? '').toLowerCase().contains(query);

          final matchesDesignation =
              (member.designation ?? '').toLowerCase().contains(query);

          final matchesCompany =
              (member.companyName ?? '').toLowerCase().contains(query);

          final matchesChapter =
              (member.chapterName ?? '').toLowerCase().contains(query);

          final matchesTags = (member.businessTags ?? [])
              .any((tag) => tag.toLowerCase().contains(query));

                          final matchesDistrict =
                              (member.district ?? '').toLowerCase().contains(query);

                          return matchesName ||
                              matchesPhone ||
                              matchesDesignation ||
                              matchesCompany ||
                              matchesChapter ||
                              matchesDistrict ||
                              matchesTags;
        });
      },
      onSelected: (Member selection) {
        onSelected(selection);
      },
      fieldViewBuilder:
          (context, textEditingController, focusNode, onFieldSubmitted) {
        // Keep Autocomplete internal controller aligned with external one.
        if (controller != null &&
            textEditingController.text != controller!.text) {
          textEditingController.value = controller!.value;
        }

        return TextFormField(
          controller: textEditingController,
          focusNode: focusNode,
          onChanged: (value) {
            if (controller != null && controller!.text != value) {
              controller!.value = TextEditingValue(
                text: value,
                selection: TextSelection.collapsed(offset: value.length),
              );
            }
            // Typing after a selection invalidates it until user picks again.
            if (selectedMemberId != null && selectedMemberId! > 0) {
              Member? selected;
              for (final m in items) {
                if (m.id == selectedMemberId) {
                  selected = m;
                  break;
                }
              }
              final selectedName = (selected?.name ?? '').trim().toLowerCase();
              if (value.trim().toLowerCase() != selectedName) {
                onCleared?.call();
              }
            }
          },
          validator: (_) {
            if (selectedMemberId == null || selectedMemberId! <= 0) {
              return 'Please select a member from the list';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hintText,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      },
      optionsViewBuilder: (context, onSelectedOption, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            color: AppColors.lightText,
            child: SizedBox(
              width: MediaQuery.of(context).size.width - 30,
              height: 360,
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
                    leading: Builder(
                      builder: (context) {
                        final imageUrl = _memberImageUrl(member.image);
                        final initial = (member.name ?? '?').trim();
                        return CircleAvatar(
                          backgroundImage:
                              imageUrl != null ? NetworkImage(imageUrl) : null,
                          child: imageUrl == null
                              ? Text(
                                  initial.isNotEmpty
                                      ? initial[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(fontSize: 14),
                                )
                              : null,
                        );
                      },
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
                    onTap: () => onSelectedOption(member),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          AppIcons.businessHome,
                          color: AppColors.primary,
                          height: 12,
                        ),
                        const SizedBox(width: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 120),
                          child: HeaderTextPrimary(
                            title: member.locationLabel,
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

// class ReferringMemberDropDown extends StatelessWidget {
//   const ReferringMemberDropDown({
//     super.key,
//     required this.dropdownValue,
//     required this.items,
//     required this.onChanged,
//     required this.hintText,
//     this.validator,
//     this.horizontalPadding = 8,
//   });
//
//   final int? dropdownValue;
//   final List<Member> items;
//   final ValueChanged<int?> onChanged;
//   final String hintText;
//   final FormFieldValidator<int>? validator;
//   final double horizontalPadding;
//
//   @override
//   Widget build(BuildContext context) {
//     return DropdownButtonHideUnderline(
//       child: DropdownButtonFormField2<int>(
//         isExpanded: true,
//         decoration: InputDecoration(
//           contentPadding: EdgeInsets.symmetric(
//             horizontal: horizontalPadding,
//             vertical: 15,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ),
//         barrierColor: Colors.transparent,
//         iconStyleData: IconStyleData(
//           icon: SvgPicture.asset(
//             AppIcons.dropDownArrow,
//             height: 24,
//             colorFilter: const ColorFilter.mode(
//               AppColors.darkText,
//               BlendMode.srcIn,
//             ),
//           ),
//         ),
//         dropdownStyleData: DropdownStyleData(
//           padding: const EdgeInsets.fromLTRB(0, 10, 10, 0),
//           maxHeight: 280,
//           offset: const Offset(0, -10),
//           elevation: 0,
//           decoration: BoxDecoration(
//             color: AppColors.scaffoldBackground,
//             border: Border.all(color: AppColors.textFieldBorderColor),
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ),
//         menuItemStyleData: const MenuItemStyleData(
//           padding: EdgeInsets.only(left: 15),
//           height: 60,
//         ),
//         hint: BodyTextHint(
//           title: hintText,
//           fontSize: 14,
//           fontWeight: FontWeight.w400,
//         ),
//         value: dropdownValue,
//         onChanged: onChanged,
//         validator: (value) {
//           if (validator != null) {
//             return validator!(value);
//           }
//           return null;
//         },
//         items: items.map((item) {
//           return DropdownMenuItem<int>(
//             value: item.id,
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   height: 45,
//                   width: 45,
//                   decoration: const BoxDecoration(shape: BoxShape.circle),
//                   clipBehavior: Clip.antiAlias,
//                   child: CustomNetworkImage(
//                     imageUrl: item.image ?? '',
//                   ),
//                 ),
//                 const SizedBox(width: 15),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       HeaderTextBlack(
//                         title: item.name?.capitalize() ?? '',
//                         fontSize: 14,
//                         fontWeight: FontWeight.w500,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 5),
//                       BodyTextHint(
//                         title: item.designation?.capitalize() ?? 'N/A',
//                         fontSize: 14,
//                         fontWeight: FontWeight.w400,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }).toList(),
//         selectedItemBuilder: (BuildContext context) {
//           return items.map((item) {
//             return Container(
//               alignment: Alignment.centerLeft,
//               child: HeaderTextBlack(
//                 title: item.name?.capitalize() ?? '',
//                 fontSize: 14,
//                 fontWeight: FontWeight.w400,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             );
//           }).toList();
//         },
//       ),
//     );
//   }
// }
