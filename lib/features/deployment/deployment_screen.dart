import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/deployment.dart';
import '../../providers/deployment_provider.dart';
import '../../providers/officer_provider.dart';
import 'widgets/zone_map_preview.dart';

class DeploymentScreen extends ConsumerWidget {
  const DeploymentScreen({super.key});

  Color _priorityColor(DeploymentPriority p) {
    switch (p) {
      case DeploymentPriority.low:
        return AppColors.charcoalMuted;
      case DeploymentPriority.medium:
        return AppColors.statusPending;
      case DeploymentPriority.high:
        return AppColors.primary;
      case DeploymentPriority.emergency:
        return AppColors.statusEmergency;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deploymentAsync = ref.watch(currentDeploymentProvider);
    final officer = ref.watch(currentOfficerProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(AppStrings.deploymentTitle)),
      body: SafeArea(
        child: deploymentAsync.when(
          data: (deployment) {
            if (deployment == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    AppStrings.deploymentNoneAssigned,
                    style: AppTextStyles.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            final dateFmt = DateFormat('d MMM, h:mm a');
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(deployment.title, style: AppTextStyles.h2),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: _priorityColor(deployment.priority),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        child: Text(
                          deployment.priority.name.toUpperCase(),
                          style: AppTextStyles.badge.copyWith(color: AppColors.onStatus),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(deployment.locationName, style: AppTextStyles.bodyMuted),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 220,
                    child: ZoneMapPreview(
                      deployment: deployment,
                      officerLat: officer?.latitude,
                      officerLng: officer?.longitude,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (deployment.startsAt != null || deployment.endsAt != null)
                    Row(
                      children: [
                        if (deployment.startsAt != null)
                          Expanded(
                            child: _InfoBlock(
                              label: 'Starts',
                              value: dateFmt.format(deployment.startsAt!),
                            ),
                          ),
                        if (deployment.endsAt != null)
                          Expanded(
                            child: _InfoBlock(
                              label: 'Ends',
                              value: dateFmt.format(deployment.endsAt!),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  if (deployment.instructions != null &&
                      deployment.instructions!.isNotEmpty) ...[
                    Text(AppStrings.deploymentInstructionsLabel, style: AppTextStyles.label),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Text(deployment.instructions!, style: AppTextStyles.body),
                    ),
                  ],
                ],
              ),
            );
          },
          loading: () =>
              const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                AppStrings.deploymentUnavailable,
                style: AppTextStyles.bodyMuted,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.label, required this.value});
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