import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/officer_alert.dart';
import '../../providers/alert_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import 'sos_confirm_sheet.dart';

class AlertHistoryScreen extends ConsumerWidget {
  const AlertHistoryScreen({super.key});

  Color _typeColor(AlertType type) {
    switch (type) {
      case AlertType.sos:
        return AppColors.statusEmergency;
      case AlertType.geofenceBreach:
        return AppColors.complianceOutside;
      case AlertType.lowBattery:
        return AppColors.statusPending;
      case AlertType.videoResponse:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertHistoryProvider);

    return AppScaffold(
      title: AppStrings.alertHistoryTitle,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.statusEmergency,
        foregroundColor: AppColors.onStatus,
        icon: const Icon(Icons.warning_amber_rounded),
        label: Text(AppStrings.sosButtonLabel),
        onPressed: () => showSosConfirmSheet(context),
      ),
      body: alertsAsync.when(
        data: (alerts) {
          if (alerts.isEmpty) {
            return const EmptyState(
              message: AppStrings.alertHistoryEmpty,
              icon: Icons.notifications_none,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            itemCount: alerts.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) {
              final a = alerts[i];
              return Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title, style: AppTextStyles.h3),
                          const SizedBox(height: AppSpacing.xs),
                          Text(a.message, style: AppTextStyles.bodyMuted),
                          const SizedBox(height: AppSpacing.xs),
                          Text(Formatters.dateTime(a.createdAt), style: AppTextStyles.label),
                        ],
                      ),
                    ),
                    StatusBadge(label: a.type.name, color: _typeColor(a.type)),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) =>
            Center(child: Text(AppStrings.genericErrorBody, style: AppTextStyles.bodyMuted)),
      ),
    );
  }
}