import 'package:flutter/material.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/text_styles.dart';

class ButtonProgressBar extends StatelessWidget {
  const ButtonProgressBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: ElevatedButton(
          style: ButtonStyle(
            minimumSize: WidgetStateProperty.all(const Size.fromRadius(25)),
            shape: WidgetStateProperty.all(const CircleBorder()),
            backgroundColor: WidgetStatePropertyAll(
              AppColors.primary,
            ),
          ),
          onPressed: null,
          child: const SizedBox(
            height: 25,
            width: 25,
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              color: AppColors.scaffoldBackground,
            ),
          ),
        ),
      ),
    );
  }
}

class CustomFullButton extends StatelessWidget {
  const CustomFullButton({
    super.key,
    required this.title,
    required this.onTap,
    this.isLogout = false,
  });

  final String title;
  final VoidCallback onTap;
  final bool isLogout;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        width: double.maxFinite,
        margin: isLogout
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
        ),
        child: Center(
          child: BodyTextColors(
            title: title,
            fontSize: 16,
            color: AppColors.lightText,
          ),
        ),
      ),
    );
  }
}

class CustomOutLineButton extends StatelessWidget {
  const CustomOutLineButton({
    super.key,
    required this.title,
    required this.onTap,
  });

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        width: double.maxFinite,
        margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primary,
          ),
        ),
        child: Center(
          child: BodyTextColors(
            title: title,
            fontSize: 16,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

// ---------------------------- POP UP MENU BUTTONS ----------------------------

class PopupMenuItemData {
  final String title;
  final dynamic value;
  final VoidCallback onTap;
  final bool isChecked;

  PopupMenuItemData({
    required this.title,
    required this.value,
    required this.onTap,
    this.isChecked = false,
  });
}

class CustomPopupMenuButton extends StatelessWidget {
  const CustomPopupMenuButton({
    super.key,
    this.width = 170,
    required this.items,
    this.iconColor = AppColors.primary,
    this.isNotFilter = false,
  });

  final double width;
  final List<PopupMenuItemData> items;
  final Color iconColor;
  final bool isNotFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      width: 30,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: GenericColors.backButtonBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: PopupMenuTheme(
        data: PopupMenuThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: GenericColors.borderGrey,
              width: 1,
            ),
          ),
          surfaceTintColor: Colors.white,
          color: Colors.white,
          position: PopupMenuPosition.under,
          iconColor: iconColor,
        ),
        child: PopupMenuButton(
          color: AppColors.scaffoldBackground,
          padding: EdgeInsets.zero,
          icon: Icon(
            isNotFilter ? Icons.filter_list_alt : Icons.more_vert_sharp,
            size: 20,
            color: iconColor,
          ),
          constraints: BoxConstraints.tightFor(width: width),
          onSelected: (value) {
            final selectedItem = items.firstWhere(
              (item) => item.value == value,
            );
            selectedItem.onTap();
          },
          itemBuilder: (BuildContext context) {
            return items.map((item) {
              return PopupMenuItem(
                height: 30,
                value: item.value,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: item.isChecked,
                        onChanged: null,
                        fillColor: WidgetStateProperty.resolveWith<Color>(
                          (states) {
                            if (states.contains(WidgetState.selected)) {
                              return AppColors.primary;
                            }
                            return Colors.transparent;
                          },
                        ),
                        checkColor: Colors.white,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: HeaderTextBlack(
                          title: item.title,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }
}
