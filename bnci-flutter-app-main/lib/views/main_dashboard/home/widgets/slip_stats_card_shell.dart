import 'package:flutter/material.dart';
import 'package:bnci/utils/constants/color_constants.dart';

/// White card with red diagonal accent matching reference app slips cards.
class SlipStatsCardShell extends StatelessWidget {
  const SlipStatsCardShell({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: 15),
  });

  final Widget child;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GenericColors.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -18,
            left: -18,
            child: Transform.rotate(
              angle: 0.785398,
              child: Container(
                width: 48,
                height: 48,
                color: AppColors.primary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 18, 16, 16),
            child: child,
          ),
        ],
      ),
    );
  }
}
