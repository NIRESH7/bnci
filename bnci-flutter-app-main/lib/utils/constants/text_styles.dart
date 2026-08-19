import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/utils/constants/color_constants.dart';

class HeaderTextBlack extends StatelessWidget {
  const HeaderTextBlack({
    super.key,
    required this.title,
    required this.fontSize,
    this.fontWeight = FontWeight.w400,
    this.textDecoration = TextDecoration.none,
    this.overflow = TextOverflow.visible,
    this.maxLines,
    this.textAlign,
  });

  final String title;
  final double fontSize;
  final FontWeight fontWeight;
  final TextDecoration textDecoration;
  final TextOverflow overflow;
  final int? maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      overflow: overflow,
      maxLines: maxLines,
      textAlign: textAlign,
      style: GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: AppColors.darkText,
        decoration: textDecoration,
      ),
    );
  }
}

class HeaderTextPrimary extends StatelessWidget {
  const HeaderTextPrimary({
    super.key,
    required this.title,
    required this.fontSize,
    this.fontWeight = FontWeight.w400,
    this.textDecoration = TextDecoration.none,
    this.overflow = TextOverflow.visible,
    this.maxLines,
    this.textAlign,
  });

  final String title;
  final double fontSize;
  final FontWeight fontWeight;
  final TextDecoration textDecoration;
  final TextOverflow overflow;
  final int? maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      overflow: overflow,
      maxLines: maxLines,
      textAlign: textAlign,
      style: GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: AppColors.primary,
        decoration: textDecoration,
      ),
    );
  }
}

class BodyTextHint extends StatelessWidget {
  const BodyTextHint({
    super.key,
    required this.title,
    required this.fontSize,
    this.fontWeight = FontWeight.w400,
    this.overflow = TextOverflow.visible,
    this.textAlign = TextAlign.start,
    this.maxLines,
  });

  final String title;
  final double fontSize;
  final FontWeight fontWeight;
  final TextOverflow overflow;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      overflow: overflow,
      textAlign: textAlign,
      maxLines: maxLines,
      style: GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: AppColors.darkGrey,
      ),
    );
  }
}

class BodyTextColors extends StatelessWidget {
  const BodyTextColors({
    super.key,
    required this.title,
    required this.fontSize,
    this.fontWeight = FontWeight.w400,
    required this.color,
    this.textAlign = TextAlign.start,
    this.overflow = TextOverflow.visible,
  });

  final String title;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final TextAlign textAlign;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: textAlign,
      overflow: overflow,
      style: GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
    );
  }
}

class HeaderTextWithReq extends StatelessWidget {
  const HeaderTextWithReq({
    super.key,
    required this.title,
    this.isReq = true,
  });

  final String title;
  final bool isReq;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      textAlign: TextAlign.start,
      TextSpan(
        children: [
          TextSpan(
            text: title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.darkText,
            ),
          ),
          TextSpan(
            text: isReq ? ' *' : '',
            style: GoogleFonts.inter(
              fontSize: 16,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class AppTextStyle {
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final Color? decorationColor;
  final TextDecoration? decoration;

  AppTextStyle({
    required this.fontSize,
    required this.fontWeight,
    this.decoration,
    this.decorationColor,
    required this.color,
  });

  TextStyle get textStyle => GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        decoration: decoration,
        decorationColor: decorationColor,
        color: color,
      );
}
