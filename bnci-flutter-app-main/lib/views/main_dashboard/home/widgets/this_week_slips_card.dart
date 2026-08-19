import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:bnci/model/slip_stats_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/views/main_dashboard/home/widgets/slip_stats_card_shell.dart';

class ThisWeekSlipsCard extends StatelessWidget {
  const ThisWeekSlipsCard({
    super.key,
    required this.chapterWeek,
    this.chapterDayLabel,
    this.isLoading = false,
    this.onAddComplete,
  });

  final ChapterWeekSlips? chapterWeek;
  final String? chapterDayLabel;
  final bool isLoading;
  final VoidCallback? onAddComplete;

  static final _currencyFormat = NumberFormat('#,##,###', 'en_IN');

  @override
  Widget build(BuildContext context) {
    final week = chapterWeek ?? ChapterWeekSlips();
    final meetHint = chapterDayLabel != null && chapterDayLabel!.isNotEmpty
        ? ' · meet $chapterDayLabel'
        : '';

    return SlipStatsCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "THIS WEEK'S SLIPS",
            style: AppTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ).textStyle.copyWith(letterSpacing: 0.8),
          ),
          const SizedBox(height: 4),
          if (week.periodLabel.isNotEmpty)
            Text(
              '${week.periodLabel}$meetHint',
              style: AppTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.darkText,
              ).textStyle,
            ),
          const SizedBox(height: 14),
          if (isLoading) ...[
            const _SlipRowSkeleton(),
            const SizedBox(height: 10),
            const _SlipRowSkeleton(),
            const SizedBox(height: 10),
            const _SlipRowSkeleton(),
            const SizedBox(height: 10),
            const _SlipRowSkeleton(),
          ] else ...[
            _SlipCountRow(
              icon: AppIcons.meetup,
              label: 'Personal Meet',
              count: week.personalMeet,
              onAdd: () => _navigateAndRefresh(
                context,
                AppRoutes.addMeetup,
                onAddComplete,
              ),
            ),
            const SizedBox(height: 10),
            _SlipCountRow(
              icon: AppIcons.connections,
              label: 'Connection Given',
              count: week.totalConnectionsGiven,
              onAdd: () => _navigateAndRefresh(
                context,
                AppRoutes.addConnection,
                onAddComplete,
              ),
            ),
            const SizedBox(height: 10),
            _SlipCountRow(
              icon: AppIcons.connections,
              label: 'Connection Received',
              count: week.totalConnectionsReceived,
              onAdd: () => _navigateAndRefresh(
                context,
                AppRoutes.connections,
                onAddComplete,
              ),
            ),
            const SizedBox(height: 10),
            _SlipAmountRow(
              icon: AppIcons.rupee,
              label: 'TCBV',
              subtitle: 'Total Converted Business Value',
              value: _currencyFormat.format(week.tcbb),
              onAdd: () => _navigateAndRefresh(
                context,
                AppRoutes.addAppreciation,
                onAddComplete,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _navigateAndRefresh(
    BuildContext context,
    String route,
    VoidCallback? onComplete, {
    Object? extra,
  }) async {
    if (extra != null) {
      await context.pushNamed(route, extra: extra);
    } else {
      await context.pushNamed(route);
    }
    onComplete?.call();
  }
}

class _SlipCountRow extends StatelessWidget {
  const _SlipCountRow({
    required this.icon,
    required this.label,
    required this.count,
    required this.onAdd,
  });

  final String icon;
  final String label;
  final int count;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          height: 22,
          width: 22,
          colorFilter: const ColorFilter.mode(
            AppColors.primary,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: AppTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.darkText,
            ).textStyle,
          ),
        ),
        Text(
          '$count',
          style: AppTextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ).textStyle,
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            height: 28,
            width: 28,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 18),
          ),
        ),
      ],
    );
  }
}

class _SlipAmountRow extends StatelessWidget {
  const _SlipAmountRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onAdd,
    this.subtitle,
  });

  final String icon;
  final String label;
  final String? subtitle;
  final String value;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          height: 22,
          width: 22,
          colorFilter: const ColorFilter.mode(
            AppColors.primary,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText,
                ).textStyle,
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: AppTextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColors.darkGrey,
                  ).textStyle,
                ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.currency_rupee, size: 14, color: AppColors.primary),
            Text(
              value,
              style: AppTextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ).textStyle,
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                height: 28,
                width: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SlipRowSkeleton extends StatelessWidget {
  const _SlipRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 22,
          width: 22,
          decoration: BoxDecoration(
            color: GenericColors.lightBgColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 14,
            decoration: BoxDecoration(
              color: GenericColors.lightBgColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        Container(
          height: 22,
          width: 36,
          decoration: BoxDecoration(
            color: GenericColors.lightBgColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}
