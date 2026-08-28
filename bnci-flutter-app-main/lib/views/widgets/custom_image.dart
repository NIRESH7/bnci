import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:bnci/routes/api_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';

class CustomNetworkImage extends StatelessWidget {
  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    this.placeHolderHeight = 36,
    this.emptyMessage,
  });

  final String imageUrl;
  final double placeHolderHeight;
  final String? emptyMessage;

  Widget _emptyBox() {
    return Container(
      color: AppColors.lightGery,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: emptyMessage == null
          ? const SizedBox.shrink()
          : Text(
              emptyMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl.trim();
    if (url.isEmpty) {
      return _emptyBox();
    }
    return CachedNetworkImage(
      imageUrl: url.startsWith('http') ? url : ApiRoutes.baseUrl + url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (context, child) {
        return Container(
          color: AppColors.lightGery,
        );
      },
      errorWidget: (context, url, error) {
        return _emptyBox();
      },
    );
  }
}

class CustomImageCropper {
  static List<CropAspectRatioPresetData> get _aspectRatioPresets => const [
        CropAspectRatioPreset.original,
        CropAspectRatioPreset.square,
        CropAspectRatioPreset.ratio4x3,
        CropAspectRatioPreset.ratio7x5,
        CropAspectRatioPreset.ratio16x9,
      ];

  static Future<CroppedFile?> cropImage(String imagePath,
      {bool isProfile = false}) async {
    try {
      final cropStyle =
          isProfile ? CropStyle.circle : CropStyle.rectangle;
      return await ImageCropper().cropImage(
        sourcePath: imagePath,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'BNCI',
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: AppColors.lightText,
            statusBarLight: false,
            navBarLight: false,
            backgroundColor: Colors.black,
            activeControlsWidgetColor: AppColors.primaryLight,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            cropStyle: cropStyle,
            aspectRatioPresets: _aspectRatioPresets,
          ),
          IOSUiSettings(
            title: 'BNCI',
            doneButtonTitle: 'Done',
            cancelButtonTitle: 'Cancel',
            embedInNavigationController: true,
            hidesNavigationBar: false,
            cropStyle: cropStyle,
            aspectRatioPresets: _aspectRatioPresets,
          ),
        ],
      );
    } catch (e) {
      debugPrint('Error cropping image: $e');
      return null;
    }
  }
}

class CustomImagePicker {
  static Future<void> showImagePicker(
    BuildContext context, {
    required VoidCallback cameraOnTap,
    required VoidCallback galleryOnTap,
  }) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(8),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: StatefulBuilder(
            builder: (context, setState) {
              return Container(
                width: MediaQuery.of(context).size.width,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  color: AppColors.scaffoldBackground,
                ),
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        visualDensity: VisualDensity(vertical: -2),
                        leading: SvgPicture.asset(
                          AppIcons.camera,
                          colorFilter: ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                        title: HeaderTextBlack(
                          title: 'Take Picture',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        onTap: cameraOnTap,
                      ),
                      ListTile(
                        visualDensity: VisualDensity(vertical: -2),
                        leading: SvgPicture.asset(
                          AppIcons.gallery,
                          colorFilter: ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                        title: HeaderTextBlack(
                          title: 'Choose Photo',
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        onTap: galleryOnTap,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
