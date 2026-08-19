import 'package:flutter/cupertino.dart';
import 'package:bnci/utils/constants/color_constants.dart';

class Themes {
  static BoxDecoration borderBoxDecoration = BoxDecoration(
    borderRadius: BorderRadius.circular(8),
    border: Border.all(
      color: GenericColors.borderGrey,
    ),
  );

  static dropDownBoxDecoration({double radius = 2}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: AppColors.lightText,
      boxShadow: [
        BoxShadow(
          color: GenericColors.borderGrey,
          blurRadius: 30,
          spreadRadius: 0,
          offset: Offset(0, 0),
        )
      ],
    );
  }
}
