import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/location_provider.dart';
import '../../providers/officer_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_badge.dart';
import 'widgets/trail_polyline.dart';

class TrackingScreen extends ConsumerWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = ref.watch(isTrackingActiveProvider);
    final position = ref.watch(currentPositionProvider);
    final compliant = ref.watch(zoneComplianceProvider);
    final trailAsync = ref.watch(recentTrailProvider);
    final officer = ref.watch(currentOfficerProvider).valueOrNull;

    final complianceLabel = compliant == null
        ? AppStrings.complianceUnknown
        : compliant
            ? AppStrings.complianceInside
            : AppStrings.complianceOutside;
    final complianceColor = compliant == null
        ? AppColors.charcoalMuted
        : compliant
            ? AppColors.complianceInside
            : AppColors.complianceOutside;

    return AppScaffold(
      title: AppStrings.trackingTitle,
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isActive)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  AppStrings.trackingStartHint,
                  style: AppTextStyles.bodyMuted,
                  textAlign: TextAlign.center,
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(label: complianceLabel, color: complianceColor),
                if (position != null)
                  Text(
                    '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}',
                    style: AppTextStyles.label,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: trailAsync.when(
                data: (trail) => TrailPolyline(
                  trail: trail,
                  currentLat: position?.latitude ?? officer?.latitude,
                  currentLng: position?.longitude ?? officer?.longitude,
                ),
                loading: () =>
                    const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                error: (err, _) =>
                    Center(child: Text(AppStrings.genericErrorBody, style: AppTextStyles.bodyMuted)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: isActive ? AppStrings.trackingStopAction : AppStrings.trackingStartAction,
              onPressed: () async {
                final controller = ref.read(locationTrackingControllerProvider);
                if (isActive) {
                  await controller.stop();
                } else {
                  await controller.start();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}