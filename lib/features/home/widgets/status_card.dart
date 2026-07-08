import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../models/officer.dart';

/// Summary card at the top of home: identity + current status + whether a
/// unit/deployment is assigned yet. Deliberately shows presence only (no
/// unit name / deployment title) since no unit/deployment fetch exists at
/// this layer yet — full details live on their own screens.
class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.officer});

  final Officer officer;

  Color _statusColor(OfficerStatus status) {
    switch (status) {
      case OfficerStatus.available:
        return AppColors.statusApproved;
      case OfficerStatus.deployed:
        return AppColors.primary;
      case OfficerStatus.emergency:
        return AppColors.statusEmergency;
      case OfficerStatus.offline:
        return AppColors.statusOffDuty;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${AppStrings.homeGreeting}, ${officer.rank} ${officer.name}',
                        style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.xs),
                    Text('${officer.station} · ${officer.district}',
                        style: AppTextStyles.bodyMuted),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: _statusColor(officer.status),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text(
                  officer.status.name.toUpperCase(),
                  style: AppTextStyles.badge.copyWith(color: AppColors.onStatus),
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.divider),
          Row(
            children: [
              Expanded(
                child: _InfoLine(
                  label: 'Unit',
                  value: officer.currentUnitId != null
                      ? 'Assigned'
                      : AppStrings.homeNoUnit,
                ),
              ),
              Expanded(
                child: _InfoLine(
                  label: 'Deployment',
                  value: officer.assignedDeploymentId != null
                      ? 'Assigned'
                      : AppStrings.homeNoDeployment,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.xs),
        Text(value, style: AppTextStyles.body),
      ],
    );
  }
}