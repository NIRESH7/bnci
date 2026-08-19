import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/model/profile_data_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_drop_downs.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class EditBusinessInfo extends StatefulWidget {
  const EditBusinessInfo({super.key, required this.profileData});

  final ProfileData profileData;

  @override
  State<EditBusinessInfo> createState() => _EditBusinessInfoState();
}

class _EditBusinessInfoState extends State<EditBusinessInfo> {
  final TextEditingController _districtSearchController = TextEditingController();
  late ProfileController profileController;
  late ProfileData profileData;
  final formKey = GlobalKey<FormState>();
  late TextEditingController designationController, businessAddressController;

  final ValueNotifier<dynamic> profileImageNotifier = ValueNotifier(null);

  @override
  void initState() {
    // TODO: implement initState
    profileData = widget.profileData;
    profileController = context.read<ProfileController>();
    designationController = TextEditingController();
    businessAddressController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (profileData.businessTags != null &&
          profileData.businessTags!.isNotEmpty) {
        profileController.clearBusinessTags();
      }
      getBusinessTags();
      getProfileData();
    });
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    designationController.dispose();
    businessAddressController.dispose();
    _districtSearchController.dispose();
    super.dispose();
  }

  Future<void> getProfileData() async {
    designationController.text = profileData.designation ?? '';
    businessAddressController.text = profileData.businessAddress ?? '';
    profileController.setBusinessDistrict = profileData.businessDistrict;
    String? state = profileData.businessState;
    if (state != null) {
      if (state.toLowerCase().replaceAll(' ', '') == 'tamilnadu') {
        state = 'Tamil Nadu';
      }
    }
    profileController.setBusinessState = state;
    if (profileData.businessTags != null &&
        profileData.businessTags!.isNotEmpty) {
      final String rawTags = profileData.businessTags.toString();
      List<String> keywords = [];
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
      for (var keyword in keywords) {
        profileController.toggleBusinessTags(keyword);
      }
    }
  }

  Future<void> getBusinessTags() async {
    final response = await profileController.getBusinessTags();
    if (!mounted) return;
    if (response.status == Status.ERROR) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> editProfile() async {
    final ProfileData profile = ProfileData(
      image: profileImageNotifier.value ?? profileData.image ?? '',
      name: profileData.name,
      phoneNumber: profileData.phoneNumber,
      dob: profileData.dob,
      bloodGroup: profileData.bloodGroup,
      emailId: profileData.emailId,
      address: profileData.address,
      designation: designationController.text.trim(),
      businessAddress: businessAddressController.text.trim(),
      businessDistrict: profileController.businessDistrict,
      businessState: profileController.businessState,
      businessTags: jsonEncode(profileController.businessTags),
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
          title: 'Edit Business Info',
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
                                imageUrl: profileData.image,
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
              HeaderTextWithReq(title: 'Designation', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: designationController,
                hintText: 'Enter designation',
                inputType: TextInputType.text,
                inputAction: TextInputAction.next,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter designation';
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Business Address', isReq: false),
              SizedBox(height: 8),
              CustomTextField(
                controller: businessAddressController,
                hintText: 'Enter business address',
                maxLines: 4,
                inputType: TextInputType.multiline,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter designation';
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Business District', isReq: false),
              SizedBox(height: 8),
              DropdownButtonHideUnderline(
                child: DropdownButtonFormField2<String>(
                  isExpanded: true,
                  value: profileController.businessDistrict,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 15,
                    ),
                    errorStyle: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  hint: Text(
                    'Select business district',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                  iconStyleData: IconStyleData(
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.darkText,
                      size: 24,
                    ),
                  ),
                  dropdownStyleData: DropdownStyleData(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.scaffoldBackground,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    scrollbarTheme: ScrollbarThemeData(
                      radius: const Radius.circular(40),
                      thickness: WidgetStateProperty.all(4),
                      thumbVisibility: WidgetStateProperty.all(true),
                    ),
                  ),
                  menuItemStyleData: const MenuItemStyleData(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  dropdownSearchData: DropdownSearchData(
                    searchController: _districtSearchController,
                    searchInnerWidgetHeight: 56,
                    searchInnerWidget: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                      child: TextField(
                        controller: _districtSearchController,
                        autofocus: true,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.darkText,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          hintText: 'Search district...',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 14,
                            color: AppColors.secondaryColor,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: AppColors.secondaryColor,
                            size: 20,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: AppColors.textFieldBorderColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: AppColors.textFieldBorderColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    searchMatchFn: (item, searchValue) {
                      return item.value
                          .toString()
                          .toLowerCase()
                          .contains(searchValue.toLowerCase());
                    },
                  ),
                  onMenuStateChange: (isOpen) {
                    if (!isOpen) {
                      _districtSearchController.clear();
                    }
                  },
                  onChanged: (value) {
                    profileController.setBusinessDistrict = value;
                  },
                  items: profileController.districts.map((district) {
                    return DropdownMenuItem<String>(
                      value: district,
                      child: Text(
                        district,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.darkText,
                        ),
                      ),
                    );
                  }).toList(),
                  selectedItemBuilder: (context) {
                    return profileController.districts.map((district) {
                      return Container(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          district,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.darkText,
                          ),
                        ),
                      );
                    }).toList();
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select business district';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Member’s Business State', isReq: false),
              SizedBox(height: 8),
              CustomDropDownField(
                dropdownValue: profileController.businessState,
                items: const ['Tamil Nadu'],
                onChanged: (value) {
                  profileController.setBusinessState = value;
                },
                hintText: 'Select member’s business state',
                validator: (value) {
                  if (value == null) {
                    return 'Please select member’s business state';
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 30),
              HeaderTextPrimary(
                title: 'Business Keywords',
                fontSize: 20,
                fontWeight: FontWeight.w500,
              ),
              SizedBox(height: 10),
              Builder(
                builder: (context) {
                  switch (profileController.businessTagsData.status) {
                    case Status.INITIAL:
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: CustomLoadingIndicator(),
                      );
                    case Status.LOADING:
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: CustomLoadingIndicator(),
                      );
                    case Status.COMPLETED:
                      final businessTags =
                          profileController.businessTagsData.data ?? [];
                      if (businessTags.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: NoDataText(title: 'No data found'),
                        );
                      }
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(
                          businessTags.length,
                          (index) {
                            bool isSelected = profileController.businessTags
                                .contains(businessTags[index].tagName);
                            return GestureDetector(
                              onTap: () {
                                profileController.toggleBusinessTags(
                                  businessTags[index].tagName ?? '',
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.blueAccent.withValues(alpha: .1)
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.blueAccent.shade100
                                        : GenericColors.borderGrey,
                                  ),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 4,
                                ),
                                child: HeaderTextBlack(
                                  title: businessTags[index]
                                          .tagName
                                          ?.capitalize() ??
                                      '',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    case Status.ERROR:
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: CustomErrorTextWidget(
                          title:
                              '${profileController.businessTagsData.message}',
                        ),
                      );
                  }
                },
              ),
              SizedBox(height: 10),
              // ...List.generate(profileController.businessKeywords.length,
              //     (index) {
              //   return Padding(
              //     padding: const EdgeInsets.only(top: 15),
              //     child: Row(
              //       crossAxisAlignment: CrossAxisAlignment.start,
              //       children: [
              //         Expanded(
              //           child: CustomTextField(
              //             controller: profileController.businessKeywords[index],
              //             hintText: 'Enter keyword',
              //             inputType: TextInputType.text,
              //             inputAction: TextInputAction.done,
              //           ),
              //         ),
              //         SizedBox(width: 20),
              //         GestureDetector(
              //           onTap: () => profileController.removeKeyword(index),
              //           child: Container(
              //             height: 24,
              //             width: 24,
              //             margin: EdgeInsets.only(top: 15),
              //             decoration: BoxDecoration(
              //               color: GenericColors.darkRed,
              //               shape: BoxShape.circle,
              //             ),
              //             child: Center(
              //               child: Icon(
              //                 CupertinoIcons.minus,
              //                 size: 20,
              //                 color: AppColors.lightText,
              //               ),
              //             ),
              //           ),
              //         ),
              //       ],
              //     ),
              //   );
              // }),
              // SizedBox(height: 15),
              // Align(
              //   alignment: Alignment.centerRight,
              //   child: GestureDetector(
              //     onTap: () => profileController.addKeyword(),
              //     child: Container(
              //       color: AppColors.scaffoldBackground,
              //       child: Row(
              //         mainAxisSize: MainAxisSize.min,
              //         crossAxisAlignment: CrossAxisAlignment.end,
              //         children: [
              //           HeaderTextPrimary(
              //             title: 'Add Keyword',
              //             fontSize: 14,
              //             fontWeight: FontWeight.w500,
              //           ),
              //           SizedBox(width: 8),
              //           Container(
              //             height: 18,
              //             width: 18,
              //             margin: EdgeInsets.only(top: 15),
              //             decoration: BoxDecoration(
              //               border: Border.all(color: AppColors.primary),
              //               shape: BoxShape.circle,
              //             ),
              //             child: Center(
              //               child: Icon(
              //                 CupertinoIcons.plus,
              //                 size: 16,
              //                 color: AppColors.primary,
              //               ),
              //             ),
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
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
