import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/model/profile_data_model.dart';
import 'package:bnci/utils/about_me_viewer.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/document_picker.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_drop_downs.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class EditPersonalInfo extends StatefulWidget {
  const EditPersonalInfo({super.key, required this.profileData});

  final ProfileData profileData;

  @override
  State<EditPersonalInfo> createState() => _EditPersonalInfoState();
}

class _EditPersonalInfoState extends State<EditPersonalInfo> {
  late ProfileData profileData;
  late ProfileController profileController;
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final mobileNumberController = TextEditingController();
  final secondaryMobileController = TextEditingController();
  final dobController = TextEditingController();
  final instagramController = TextEditingController();
  final youtubeController = TextEditingController();
  final facebookController = TextEditingController();

  final ValueNotifier<dynamic> profileImageNotifier = ValueNotifier(null);
  final ValueNotifier<dynamic> aboutMeDocNotifier = ValueNotifier(null);
  String? aboutMeDocName;

  @override
  void initState() {
    super.initState();
    profileData = widget.profileData;
    profileController = context.read<ProfileController>();
    nameController.text = profileData.name ?? '';
    mobileNumberController.text = profileData.phoneNumber ?? '';
    secondaryMobileController.text = profileData.secondaryPhoneNumber ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getProfileData();
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileNumberController.dispose();
    secondaryMobileController.dispose();
    dobController.dispose();
    instagramController.dispose();
    youtubeController.dispose();
    facebookController.dispose();
    profileImageNotifier.dispose();
    aboutMeDocNotifier.dispose();
    super.dispose();
  }

  Future<void> getProfileData() async {
    final response = await profileController.getProfile();
    if (response.status == Status.COMPLETED && response.data != null) {
      profileData = response.data!;
    }

    nameController.text = profileData.name ?? '';
    mobileNumberController.text = profileData.phoneNumber ?? '';
    secondaryMobileController.text = profileData.secondaryPhoneNumber ?? '';
    if (profileData.dob != null) {
      final data = profileData.dob?.split('-');
      if (data != null && data.length == 3) {
        profileController.setDayValue = data[0];
        profileController.setMonthValue = data[1];
        profileController.setYearValue = data[2];
        dobController.text = '${data[0]}-${data[1]}-${data[2]}';
      } else {
        dobController.text = profileData.dob ?? '';
      }
    }
    profileController.setBloodGroup =
        profileController.matchBloodGroup(profileData.bloodGroup);
    instagramController.text = profileData.instagramLink ?? '';
    youtubeController.text = profileData.youtubeLink ?? '';
    facebookController.text = profileData.facebookLink ?? '';
    aboutMeDocName = _documentLabel(profileData.aboutMeDoc);
    if (mounted) setState(() {});
  }

  String? _documentLabel(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    return path.split('/').last;
  }

  Future<void> editProfile() async {
    final day = profileController.day;
    final month = profileController.month;
    final year = profileController.year;
    final dobValue = (day != null && month != null && year != null)
        ? '$day-$month-$year'
        : (dobController.text.trim().isNotEmpty
            ? dobController.text.trim()
            : profileData.dob ?? '');

    final ProfileData profile = ProfileData(
      image: profileImageNotifier.value ?? profileData.image ?? '',
      name: profileData.name,
      phoneNumber: profileData.phoneNumber,
      secondaryPhoneNumber: secondaryMobileController.text.trim(),
      dob: dobValue,
      bloodGroup: profileController.bloodGroup ?? profileData.bloodGroup,
      emailId: profileData.emailId,
      address: profileData.address,
      instagramLink: instagramController.text.trim(),
      youtubeLink: youtubeController.text.trim(),
      facebookLink: facebookController.text.trim(),
      aboutMeDoc: profileData.aboutMeDoc,
      designation: profileData.designation ?? "",
      businessAddress: profileData.businessAddress ?? '',
      businessDistrict: profileData.businessDistrict,
      businessState: profileData.businessState,
      businessTags: profileData.businessTags ?? "",
    );
    final response = await profileController.editProfile(
      profileData: profile,
      image: profileImageNotifier.value ?? profileData.image,
      aboutMeDoc: aboutMeDocNotifier.value ??
          (aboutMeDocName == null ? '' : profileData.aboutMeDoc),
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED && response.data != null) {
      CustomToast.show(context, title: 'Profile Updated Successfully');
      context.pop();
      await profileController.getProfile();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status == Status.COMPLETED
            ? Status.ERROR
            : response.status,
        message: response.message ?? 'Failed to update profile',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    profileController = context.watch<ProfileController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(
          title: 'Edit Personal Info',
        ),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(15),
            children: [
              GestureDetector(
                onTap: () {
                  CustomImagePicker.showImagePicker(
                    context,
                    cameraOnTap: () {
                      _pickImage(ImageSource.camera);
                      Navigator.pop(context);
                    },
                    galleryOnTap: () {
                      _pickImage(ImageSource.gallery);
                      Navigator.pop(context);
                    },
                  );
                },
                child: Center(
                  child: Stack(
                    children: [
                      Container(
                        height: 98,
                        width: 98,
                        decoration: const BoxDecoration(shape: BoxShape.circle),
                        clipBehavior: Clip.antiAlias,
                        child: ValueListenableBuilder(
                          valueListenable: profileImageNotifier,
                          builder: (context, file, child) {
                            if (file != null) {
                              if (kIsWeb) {
                                if (file is XFile) {
                                  return Image.network(
                                    file.path,
                                    fit: BoxFit.cover,
                                  );
                                }
                              } else if (file is File) {
                                return Image.file(
                                  file,
                                  fit: BoxFit.cover,
                                );
                              }
                            }
                            return CustomNetworkImage(
                              imageUrl: profileData.image ?? '',
                            );
                          },
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          height: 29,
                          width: 29,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary,
                            border: Border.all(
                              width: 1,
                              color: AppColors.scaffoldBackground,
                            ),
                          ),
                          child: Center(
                            child: SvgPicture.asset(
                              AppIcons.edit,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              HeaderTextWithReq(title: 'Name', isReq: false),
              const SizedBox(height: 8),
              CustomTextField(
                controller: nameController,
                hintText: 'Name',
                isReadOnly: true,
              ),
              const SizedBox(height: 15),
              HeaderTextWithReq(title: 'Mobile Number', isReq: false),
              const SizedBox(height: 8),
              CustomTextField(
                controller: mobileNumberController,
                hintText: 'Mobile Number',
                isReadOnly: true,
              ),
              const SizedBox(height: 15),
              HeaderTextWithReq(title: 'Additional Mobile Number', isReq: false),
              const SizedBox(height: 8),
              CustomTextField(
                controller: secondaryMobileController,
                hintText: 'Enter additional mobile number',
                inputType: TextInputType.phone,
                inputAction: TextInputAction.next,
              ),
              const SizedBox(height: 15),
              HeaderTextWithReq(title: 'DOB'),
              const SizedBox(height: 8),
              CustomTextField(
                controller: dobController,
                hintText: 'Select DOB',
                isReadOnly: true,
                suffixIcon: AppIcons.calender,
                onTap: () async {
                  DateTime? initialDate;
                  if (dobController.text.isNotEmpty) {
                    try {
                      final parts = dobController.text.split('-');
                      initialDate = DateTime(
                        int.parse(parts[2]),
                        int.parse(parts[1]),
                        int.parse(parts[0]),
                      );
                    } catch (_) {}
                  }
                  initialDate ??= DateTime.now();

                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: initialDate,
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: AppColors.primary,
                            onPrimary: AppColors.lightText,
                            onSurface: AppColors.darkText,
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                            ),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (pickedDate != null) {
                    final dayStr = pickedDate.day.toString().padLeft(2, '0');
                    final monthStr =
                        pickedDate.month.toString().padLeft(2, '0');
                    final yearStr = pickedDate.year.toString();
                    dobController.text = '$dayStr-$monthStr-$yearStr';
                    profileController.setDayValue = dayStr;
                    profileController.setMonthValue = monthStr;
                    profileController.setYearValue = yearStr;
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select DOB';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              HeaderTextWithReq(title: 'Blood Group', isReq: false),
              const SizedBox(height: 8),
              CustomDropDownField(
                dropdownValue: profileController.bloodGroup,
                items: profileController.bloodGroups,
                hintText: 'Select blood group',
                onChanged: (value) {
                  profileController.setBloodGroup = value;
                },
              ),
              const SizedBox(height: 15),
              HeaderTextWithReq(title: 'Instagram Link', isReq: false),
              const SizedBox(height: 8),
              CustomTextField(
                controller: instagramController,
                hintText: 'https://instagram.com/username',
                inputType: TextInputType.url,
                inputAction: TextInputAction.next,
              ),
              const SizedBox(height: 15),
              HeaderTextWithReq(title: 'YouTube Link', isReq: false),
              const SizedBox(height: 8),
              CustomTextField(
                controller: youtubeController,
                hintText: 'https://youtube.com/@channel',
                inputType: TextInputType.url,
                inputAction: TextInputAction.next,
              ),
              const SizedBox(height: 15),
              HeaderTextWithReq(title: 'Facebook Link', isReq: false),
              const SizedBox(height: 8),
              CustomTextField(
                controller: facebookController,
                hintText: 'https://facebook.com/username',
                inputType: TextInputType.url,
                inputAction: TextInputAction.next,
              ),
              const SizedBox(height: 15),
              HeaderTextWithReq(title: 'About Me (PDF / DOC)', isReq: false),
              const SizedBox(height: 8),
              ValueListenableBuilder(
                valueListenable: aboutMeDocNotifier,
                builder: (context, pickedDoc, child) {
                  String? label;
                  if (pickedDoc != null) {
                    try {
                      label = pickedDoc.name?.toString();
                    } catch (_) {}
                    if ((label == null || label.isEmpty)) {
                      try {
                        final path = pickedDoc.path?.toString() ?? '';
                        if (path.isNotEmpty) {
                          label = path.split('/').last;
                        }
                      } catch (_) {}
                    }
                  }
                  label ??= aboutMeDocName;
                  final hasSavedDoc =
                      (profileData.aboutMeDoc ?? '').trim().isNotEmpty;
                  final canView = pickedDoc != null || hasSavedDoc;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickAboutMeDocument,
                        icon: const Icon(Icons.upload_file_outlined),
                        label: Text(
                          label ?? 'Upload PDF or DOC',
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: AppColors.primary,
                          side: BorderSide(
                            color: AppColors.primary.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      if (label != null && label.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'Selected: $label',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      if (canView) ...[
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => viewAboutMeDocument(
                            context: context,
                            savedPath: profileData.aboutMeDoc,
                            pickedFile: pickedDoc,
                          ),
                          icon: const Icon(Icons.visibility_outlined),
                          label: const Text('View document'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            foregroundColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
              if ((aboutMeDocName ?? '').isNotEmpty ||
                  aboutMeDocNotifier.value != null ||
                  (profileData.aboutMeDoc ?? '').isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () {
                      aboutMeDocNotifier.value = null;
                      aboutMeDocName = null;
                      profileData.aboutMeDoc = '';
                      setState(() {});
                    },
                    child: const Text(
                      'Remove document',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (profileController.apiResponse.status == Status.LOADING)
              ButtonProgressBar()
            else
              CustomFullButton(
                title: 'Submit',
                onTap: () async {
                  if (formKey.currentState!.validate()) {
                    await editProfile();
                  }
                },
              )
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        if (kIsWeb) {
          profileImageNotifier.value = pickedFile;
        } else {
          final croppedFile = await CustomImageCropper.cropImage(
            pickedFile.path,
            isProfile: true,
          );
          if (croppedFile != null) {
            profileImageNotifier.value = File(croppedFile.path);
          }
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  Future<void> _pickAboutMeDocument() async {
    try {
      final file = await pickAboutMeDocument();
      if (file == null) {
        // User cancelled — keep any previously selected file, no error toast.
        return;
      }
      if (file.bytes == null && (file.path == null || file.path!.isEmpty)) {
        if (mounted) {
          CustomToast.show(context, title: 'Could not read document');
        }
        return;
      }
      aboutMeDocNotifier.value = file;
      aboutMeDocName = file.name;
      if (mounted) {
        setState(() {});
        CustomToast.show(context, title: 'Document selected: ${file.name}');
      }
    } catch (e) {
      debugPrint('Error picking document: $e');
      if (mounted) {
        CustomToast.show(context, title: 'Unable to pick document');
      }
    }
  }
}
