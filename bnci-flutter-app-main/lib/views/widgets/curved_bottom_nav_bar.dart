import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:bnci/utils/constants/color_constants.dart';

class CurvedNavigationBarItem {
  final String iconPath;
  final String label;

  CurvedNavigationBarItem({
    required this.iconPath,
    required this.label,
  });
}

class CurvedBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<CurvedNavigationBarItem> items;
  final Color backgroundColor;
  final Color borderColor;
  final double shadowElevation;

  const CurvedBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor = Colors.white,
    this.borderColor = const Color(0xFFE2E8F0), // Clean modern slate border
    this.shadowElevation = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    const double barHeight = 62.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double totalWidth = constraints.maxWidth;

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: currentIndex.toDouble()),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (context, animValue, child) {
            return Container(
              height: barHeight,
              width: totalWidth,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(40), // More rounded corners
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.01),
                    blurRadius: 4,
                    offset: const Offset(0, -1),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFFF1F5F9), // Light slate border
                  width: 1.0,
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Sliding Elegant Highlight Pill (SaaS Pill style) removed as requested


                  // 2. Flat Icons & Labels Row
                  Positioned.fill(
                    child: Row(
                      children: List.generate(items.length, (index) {
                        final item = items[index];

                        // Calculate distance from animated index to current item index
                        final double distance = (animValue - index).abs();
                        // Active factor goes from 1.0 (fully active) to 0.0 (fully inactive)
                        final double activeFactor = (1.0 - distance).clamp(0.0, 1.0);

                        // Smoothly transition colors from slate/grey to primary color
                        final Color iconTextColor = Color.lerp(
                          const Color(0xFF94A3B8), // slate 400
                          AppColors.primary,
                          activeFactor,
                        )!;

                        return Expanded(
                          child: InkWell(
                            onTap: () => onTap(index),
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  item.iconPath,
                                  height: 18,
                                  colorFilter: ColorFilter.mode(
                                    iconTextColor,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: activeFactor > 0.5 ? FontWeight.w600 : FontWeight.w500,
                                      color: iconTextColor,
                                      height: 1.2,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
