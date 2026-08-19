import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/model/profile_data_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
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
  late TextEditingController nameController,
      mobileNumberController,
      emailController,
      addressController,
      chapterController,
      countryController,
      stateController,
      dobController;

  final ValueNotifier<dynamic> profileImageNotifier = ValueNotifier(null);

  @override
  void initState() {
    // TODO: implement initState
    profileData = widget.profileData;
    profileController = context.read<ProfileController>();
    nameController = TextEditingController();
    mobileNumberController = TextEditingController();
    emailController = TextEditingController();
    addressController = TextEditingController();
    chapterController = TextEditingController();
    countryController = TextEditingController();
    stateController = TextEditingController();
    dobController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getProfileData();
    });
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    nameController.dispose();
    mobileNumberController.dispose();
    emailController.dispose();
    addressController.dispose();
    chapterController.dispose();
    countryController.dispose();
    stateController.dispose();
    dobController.dispose();
    super.dispose();
  }

  Future<void> getProfileData() async {
    final response = await profileController.getProfile();
    if (response.status == Status.COMPLETED && response.data != null) {
      profileData = response.data!;
    }

    nameController.text = profileData.name ?? '';
    mobileNumberController.text = profileData.phoneNumber ?? '';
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
    emailController.text = profileData.emailId ?? '';
    addressController.text = profileData.address ?? '';
    chapterController.text = profileData.chapterName ?? '';
    countryController.text = profileData.country ?? '';
    stateController.text = profileData.state ?? '';
    if (mounted) setState(() {});
  }

  Future<void> editProfile() async {
    final ProfileData profile = ProfileData(
      image: profileImageNotifier.value ?? profileData.image ?? '',
      name: nameController.text.trim(),
      phoneNumber: profileData.phoneNumber,
      dob:
          '${profileController.day}-${profileController.month}-${profileController.year}',
      bloodGroup: profileController.bloodGroup,
      emailId: profileData.emailId,
      address: profileData.address,
      designation: profileData.designation ?? "",
      businessAddress: profileData.businessAddress ?? '',
      businessDistrict: profileData.businessDistrict,
      businessState: profileData.businessState,
      businessTags: profileData.businessTags ?? "",
    );
    final response = await profileController.editProfile(
      profileData: profile,
      image: profileImageNotifier.value ?? profileData.image,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: 'Business Info Updated Successfully');
      context.pop();
      await profileController.getProfile();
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
            padding: EdgeInsets.all(15),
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
                        decoration: BoxDecoration(shape: BoxShape.circle),
                        clipBehavior: Clip.antiAlias,
                        child: ValueListenableBuilder(
                          valueListenable: profileImageNotifier,
                          builder: (context, file, child) {
                            if (file != null) {
                              if (kIsWeb) {
                                return Image.network(
                                  file.path,
                                  fit: BoxFit.cover,
                                );
                              } else {
                                return Image.file(
                                  File(file.path),
                                  fit: BoxFit.cover,
                                );
                              }
                            } else {
                              return CustomNetworkImage(
                                imageUrl: profileData.image ?? '',
                              );
                            }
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
              SizedBox(height: 20),
              HeaderTextWithReq(title: 'Name', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: nameController,
                hintText: 'Enter name',
                inputType: TextInputType.text,
                inputAction: TextInputAction.next,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Mobile Number', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: mobileNumberController,
                hintText: 'Mobile Number',
                isReadOnly: true,
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'DOB'),
              SizedBox(height: 8),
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
                    final monthStr = pickedDate.month.toString().padLeft(2, '0');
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
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Mail ID ', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: emailController,
                hintText: 'Enter email id',
                isReadOnly: true,
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Address ', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: addressController,
                hintText: 'Enter your address',
                inputType: TextInputType.multiline,
                maxLines: 4,
                isReadOnly: true,
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Chapter', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: chapterController,
                hintText: 'Chapter',
                isReadOnly: true,
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Country', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: countryController,
                hintText: 'Country',
                isReadOnly: true,
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'State', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: stateController,
                hintText: 'State',
                isReadOnly: true,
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
}
