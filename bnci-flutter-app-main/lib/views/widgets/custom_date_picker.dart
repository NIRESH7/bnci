import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/utils/constants/color_constants.dart';

class CustomDatePicker {
  Future<DateTime?> selectCustomDate(
    BuildContext context, {
    DateTime? firstDateTime,
  }) async {
    final DateTime today = DateTime.now();
    final DateTime todayDate = DateTime(today.year, today.month, today.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: todayDate,
      firstDate: firstDateTime ?? DateTime(1950),
      lastDate: DateTime(2101),
      useRootNavigator: false,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    return picked;
  }

  Future<DateTime?> selectCustomLast7DaysDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime firstDate = today.subtract(const Duration(days: 6));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: firstDate,
      lastDate: today,
      useRootNavigator: false,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
            ),
          ),
          child: Transform.scale(
            scale: 0.85,
            child: child,
          ),
        );
      },
    );

    return picked;
  }

  Future<DateTimeRange?> showCustomDateRangePicker(BuildContext context) async {
    return await showDateRangePicker(
      helpText: 'Select Date Range',
      context: context,
      useRootNavigator: false,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),
          ),
          child: Transform.scale(
            scale: .9,
            child: child,
          ),
        );
      },
    );
  }

  TextTheme calenderTextTheme = TextTheme(
    bodyMedium: GoogleFonts.inter(
      fontSize: 14,
      color: Colors.black,
    ),
    titleLarge: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: AppColors.primary,
    ),
    bodyLarge: GoogleFonts.inter(),
    bodySmall: GoogleFonts.inter(),
    headlineLarge: GoogleFonts.inter(),
    headlineMedium: GoogleFonts.inter(),
    headlineSmall: GoogleFonts.inter(),
    titleMedium: GoogleFonts.inter(),
    titleSmall: GoogleFonts.inter(),
    displayLarge: GoogleFonts.inter(),
    displayMedium: GoogleFonts.inter(),
    displaySmall: GoogleFonts.inter(),
  );
}
