import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/slip_stats_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/views/main_dashboard/home/widgets/slip_stats_card_shell.dart';

class PastSlipsCard extends StatelessWidget {
  const PastSlipsCard({
    super.key,
    this.isLoading = false,
  });

  final bool isLoading;

  static final _currencyFormat = NumberFormat('#,##,###', 'en_IN');

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    final period = controller.slipStatsPeriod;
    final window =
        controller.slipStatsData.data?.windows?.windowForTab(period) ??
            SlipStatsWindow.empty();

    return SlipStatsCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MY BUSINESS',
            style: AppTextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ).textStyle.copyWith(letterSpacing: 0.8),
          ),
          const SizedBox(height: 10),
          _PeriodTabs(
            selected: period,
            onSelected: controller.setSlipStatsPeriod,
          ),
          const SizedBox(height: 16),
          if (isLoading) ...[
            const _StatRowSkeleton(),
            const SizedBox(height: 12),
            const _StatRowSkeleton(),
            const SizedBox(height: 12),
            const _StatRowSkeleton(),
            const SizedBox(height: 12),
            const _StatRowSkeleton(),
          ] else ...[
            _StatRow(
              label: 'Personal Meet',
              value: '${window.personalMeet}',
              onTap: () => context.pushNamed(AppRoutes.meetups),
            ),
            const SizedBox(height: 12),
            _StatRow(
              label: 'Connection Given',
              value: '${window.totalConnectionsGiven}',
              onTap: () => context.pushNamed(AppRoutes.connections),
            ),
            const SizedBox(height: 12),
            _StatRow(
              label: 'Connection Received',
              value: '${window.totalConnectionsReceived}',
              onTap: () => context.pushNamed(AppRoutes.connections),
            ),
            const SizedBox(height: 12),
            _StatRow(
              label: 'TCBV',
              subtitle: 'Total Converted Business Value',
              value: _currencyFormat.format(window.tcbb),
              isCurrency: true,
              onTap: () => context.pushNamed(AppRoutes.businessReceived),
            ),
          ],
        ],
      ),
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({
    required this.selected,
    required this.onSelected,
  });

  final SlipStatsPeriod selected;
  final ValueChanged<SlipStatsPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _TabChip(
            label: 'THIS MONTH',
            isSelected: selected == SlipStatsPeriod.thisMonth,
            onTap: () => onSelected(SlipStatsPeriod.thisMonth),
          ),
          const SizedBox(width: 6),
          _TabChip(
            label: '6 MONTHS',
            isSelected: selected == SlipStatsPeriod.last6Months,
            onTap: () => onSelected(SlipStatsPeriod.last6Months),
          ),
          const SizedBox(width: 6),
          _TabChip(
            label: 'LIFETIME',
            isSelected: selected == SlipStatsPeriod.lifetime,
            onTap: () => onSelected(SlipStatsPeriod.lifetime),
          ),
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? AppColors.primary : GenericColors.borderGrey,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: AppTextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.lightText : AppColors.darkText,
          ).textStyle,
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    this.subtitle,
    this.isCurrency = false,
    this.onTap,
  });

  final String label;
  final String? subtitle;
  final String value;
  final bool isCurrency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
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
            if (isCurrency)
              const Icon(
                Icons.currency_rupee,
                size: 14,
                color: AppColors.primary,
              ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  style: AppTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ).textStyle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRowSkeleton extends StatelessWidget {
  const _StatRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 14,
            decoration: BoxDecoration(
              color: GenericColors.lightBgColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          height: 14,
          width: 64,
          decoration: BoxDecoration(
            color: GenericColors.lightBgColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}
