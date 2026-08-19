import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/utils/constants/color_constants.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    this.controller,
    this.hintText,
    this.suffixIcon,
    this.inputType,
    this.inputAction,
    this.maxLines,
    this.validator,
    this.prefixWidget,
    this.onTap,
    this.suffixOnTap,
    this.isReadOnly = false,
    this.maxLength,
    this.isFillColor = false,
    this.onFieldSubmitted,
    this.textCapitalization = TextCapitalization.sentences,
    this.focusNode,
    this.onChanged,
    this.suffixWidget,
    this.obscureText = false,
    this.inputFormatters,
  });

  final TextEditingController? controller;
  final String? hintText;
  final String? suffixIcon;
  final TextInputType? inputType;
  final TextInputAction? inputAction;
  final int? maxLines;
  final FormFieldValidator<String>? validator;
  final Widget? prefixWidget;
  final VoidCallback? onTap, suffixOnTap;
  final bool isReadOnly;
  final int? maxLength;
  final bool isFillColor;
  final TextCapitalization textCapitalization;
  final Function(String)? onFieldSubmitted;
  final Function(String)? onChanged;
  final FocusNode? focusNode;
  final bool obscureText;
  final Widget? suffixWidget;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textInputAction: inputAction,
      maxLines: maxLines,
      keyboardType: inputType,
      obscureText: obscureText,
      cursorColor: AppColors.primary,
      onTap: onTap,
      readOnly: isReadOnly,
      maxLength: maxLength,
      focusNode: focusNode,
      textCapitalization: textCapitalization,
      onFieldSubmitted: onFieldSubmitted,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.darkText,
      ),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        fillColor:
            isFillColor ? Colors.transparent : AppColors.scaffoldBackground,
        filled: true,
        hintText: hintText,
        counterText: '',
        errorStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color:
                isReadOnly ? AppColors.textFieldBorderColor : AppColors.primary,
            width: 1,
          ),
        ),
        prefixIcon: prefixWidget == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                ),
                child: prefixWidget,
              ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.secondaryColor,
        ),
        suffixIcon: suffixWidget ??
            Padding(
              padding: const EdgeInsets.only(
                right: 20,
              ),
              child: suffixIcon != null
                  ? GestureDetector(
                      onTap: suffixOnTap,
                      child: SvgPicture.asset(
                        suffixIcon!,
                        height: 24,
                        width: 24,
                        colorFilter: ColorFilter.mode(
                          AppColors.secondaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    )
                  : null,
            ),
      ),
      validator: validator,
    );
  }
}

class DecoratedInputBorder extends InputBorder {
  DecoratedInputBorder({
    required this.child,
    required this.shadow,
  }) : super(borderSide: child.borderSide);

  final InputBorder child;

  final BoxShadow shadow;

  @override
  bool get isOutline => child.isOutline;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      child.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      child.getOuterPath(rect, textDirection: textDirection);

  @override
  EdgeInsetsGeometry get dimensions => child.dimensions;

  @override
  InputBorder copyWith(
      {BorderSide? borderSide,
      InputBorder? child,
      BoxShadow? shadow,
      bool? isOutline}) {
    return DecoratedInputBorder(
      child: (child ?? this.child).copyWith(borderSide: borderSide),
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  ShapeBorder scale(double t) {
    final scalledChild = child.scale(t);
    return DecoratedInputBorder(
      child: scalledChild is InputBorder ? scalledChild : child,
      shadow: BoxShadow.lerp(null, shadow, t)!,
    );
  }

  @override
  void paint(Canvas canvas, Rect rect,
      {double? gapStart,
      double gapExtent = 0.0,
      double gapPercentage = 0.0,
      TextDirection? textDirection}) {
    final clipPath = Path()
      ..addRect(const Rect.fromLTWH(-5000, -5000, 10000, 10000))
      ..addPath(getInnerPath(rect), Offset.zero)
      ..fillType = PathFillType.evenOdd;
    canvas.clipPath(clipPath);

    final Paint paint = shadow.toPaint();
    final Rect bounds = rect.shift(shadow.offset).inflate(shadow.spreadRadius);

    canvas.drawPath(getOuterPath(bounds), paint);

    child.paint(canvas, rect,
        gapStart: gapStart,
        gapExtent: gapExtent,
        gapPercentage: gapPercentage,
        textDirection: textDirection);
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) return false;
    return other is DecoratedInputBorder &&
        other.borderSide == borderSide &&
        other.child == child;
  }

  @override
  int get hashCode => Object.hash(borderSide, child, shadow);

  @override
  String toString() {
    return '${objectRuntimeType(this, 'DecoratedInputBorder')}($borderSide, $shadow, $child)';
  }
}
