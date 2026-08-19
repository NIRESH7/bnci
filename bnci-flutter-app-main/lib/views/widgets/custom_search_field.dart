import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';

class CustomSearchField extends StatelessWidget {
  const CustomSearchField({
    super.key,
    required this.controller,
    this.hintText,
    this.inputType,
    this.inputAction,
    this.isReadOnly = false,
    this.onTap,
    this.suffixOnTap,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? hintText;
  final TextInputType? inputType;
  final TextInputAction? inputAction;
  final bool isReadOnly;
  final VoidCallback? onTap;
  final VoidCallback? suffixOnTap;
  final Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        return TextFormField(
          controller: controller,
          cursorColor: AppColors.primary,
          keyboardType: inputType,
          textInputAction: inputAction,
          textCapitalization: TextCapitalization.sentences,
          onChanged: onChanged,
          readOnly: isReadOnly,
          onTap: onTap,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.darkText,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.textFieldBorderColor,
                width: 1,
              ),
            ),
            hintStyle: AppTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: AppColors.secondaryColor,
            ).textStyle,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.textFieldBorderColor,
                width: 1,
              ),
            ),
            border: InputBorder.none,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
            suffixIcon: Padding(
              padding: EdgeInsets.only(right: value.text.isNotEmpty ? 4 : 12),
              child: value.text.isNotEmpty
                  ? IconButton(
                      icon: SvgPicture.asset(
                        AppIcons.cancel,
                        height: 20,
                        width: 20,
                        colorFilter: ColorFilter.mode(
                          AppColors.secondaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      onPressed: () {
                        controller.clear();
                        if (suffixOnTap != null) {
                          suffixOnTap!();
                        }
                        if (onChanged != null) onChanged!('');
                      },
                    )
                  : SvgPicture.asset(
                      AppIcons.search,
                      height: 20,
                      width: 20,
                      colorFilter: ColorFilter.mode(
                        AppColors.secondaryColor,
                        BlendMode.srcIn,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

