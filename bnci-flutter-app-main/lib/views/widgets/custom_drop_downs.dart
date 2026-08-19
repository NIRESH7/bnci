import 'package:country_code_picker/country_code_picker.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/constants/themes.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class CustomDropDownField extends StatelessWidget {
  const CustomDropDownField({
    super.key,
    required this.dropdownValue,
    required this.items,
    required this.onChanged,
    required this.hintText,
    this.icon = '',
    this.validator,
    this.maxHeight,
    this.color = AppColors.darkText,
    this.horizontalPadding = 8,
  });

  final String? dropdownValue;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String hintText;
  final String icon;
  final FormFieldValidator<String>? validator;
  final double? maxHeight;
  final Color color;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButtonFormField2(
        isExpanded: true,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 15,
          ),
          errorStyle: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          prefixIcon: icon.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: SvgPicture.asset(
                    icon,
                    height: 20,
                    width: 20,
                    colorFilter: ColorFilter.mode(
                      AppColors.secondaryColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
        ),
        barrierColor: Colors.transparent,
        iconStyleData: IconStyleData(
          icon: SvgPicture.asset(
            AppIcons.dropDownArrow,
            height: 24,
            colorFilter: ColorFilter.mode(
              color,
              BlendMode.srcIn,
            ),
          ),
        ),
        dropdownStyleData: DropdownStyleData(
          padding: EdgeInsets.zero,
          maxHeight: maxHeight ?? 280,
          decoration: Themes.dropDownBoxDecoration(),
        ),
        menuItemStyleData: MenuItemStyleData(
          padding: EdgeInsets.only(left: 15),
        ),
        hint: Text(
          hintText,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.secondaryColor,
          ).textStyle,
        ),
        value: dropdownValue,
        onChanged: onChanged,
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: AppTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.darkText,
              ).textStyle,
            ),
          );
        }).toList(),
        selectedItemBuilder: (BuildContext context) {
          return items.map((String value) {
            return Container(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: AppTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.darkText,
                ).textStyle,
              ),
            );
          }).toList();
        },
        validator: validator,
      ),
    );
  }
}

class CustomCountryPicker extends StatelessWidget {
  const CustomCountryPicker({
    super.key,
    required this.onChanged,
  });

  final ValueChanged<CountryCode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.circular(12),
        border: Border.all(
          color: AppColors.textFieldBorderColor,
        ),
      ),
      child: CountryCodePicker(
        padding: EdgeInsets.zero,
        margin: EdgeInsets.only(right: 5),
        onChanged: onChanged,
        initialSelection: 'IN',
        favorite: [' +91', 'IN'],
        showCountryOnly: false,
        showOnlyCountryWhenClosed: false,
        alignLeft: true,
        flagWidth: 26,
        searchPadding: EdgeInsets.symmetric(horizontal: 15),
        dialogBackgroundColor: AppColors.scaffoldBackground,
        boxDecoration: BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: BorderRadiusDirectional.circular(12),
          border: Border.all(color: AppColors.textFieldBorderColor),
        ),
        searchDecoration: InputDecoration(
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppColors.textFieldBorderColor,
              width: 1,
            ),
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SvgPicture.asset(
              AppIcons.search,
              height: 24,
              width: 24,
            ),
          ),
          enabledBorder: DecoratedInputBorder(
            child: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.textFieldBorderColor,
                width: 1,
              ),
            ),
            shadow: BoxShadow(
              color: AppColors.darkText.withValues(alpha: .06),
              blurRadius: 30,
              spreadRadius: 0,
            ),
          ),
        ),
        headerTextStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.darkText,
        ),
        dialogTextStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.darkText,
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.darkText,
        ),
        searchStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.darkText,
        ),
      ),
    );
  }
}

class BottomSheetContainer extends StatelessWidget {
  const BottomSheetContainer({
    super.key,
    required this.children,
    this.actions,
  });

  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(top: 10),
        constraints:
            BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .9),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                width: 60,
                decoration: BoxDecoration(
                  color: AppColors.secondaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(right: 15, left: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (actions != null) ...actions!,
                    if (actions != null) const SizedBox(width: 15),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.clear, size: 22),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
