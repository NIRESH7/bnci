import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/utils/constants/color_constants.dart';

class AppTheme {
  static ThemeData getAppTheme(BuildContext context) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      useMaterial3: true,
      fontFamily: 'Inter',

      ///textFormField input decoration
      inputDecorationTheme: InputDecorationTheme(
        fillColor: Colors.white,
        filled: true,
        labelStyle: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.secondaryColor,
          fontWeight: FontWeight.w400,
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.secondaryColor,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 24,
          minHeight: 24,
        ),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 24,
          minHeight: 24,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.textFieldBorderColor,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.textFieldBorderColor,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.primary,
            width: 1,
          ),
        ),
      ),

      ///dropdown theme
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.primary,
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(
            AppColors.lightText,
          ),
          // Background color
          elevation: WidgetStateProperty.all(8.0),
        ),
      ),
    );
  }
}
