import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/attendance_record.dart';
import '../../providers/attendance_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import 'widgets/duty_timer.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  Color _statusColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.onDuty:
        return AppColors.statusOnDuty;
      case AttendanceStatus.offDuty:
        return AppColors.statusOffDuty;
      case AttendanceStatus.missed:
        return AppColors.statusRejected;
      case AttendanceStatus.late:
        return AppColors.statusPending;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayAsync = ref.watch(todayAttendanceProvider);
    final historyAsync = ref.watch(attendanceHistoryProvider);
    final controllerState = ref.watch(attendanceControllerProvider);

    return AppScaffold(
      title: AppStrings.attendanceTitle,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(todayAttendanceProvider);
          ref.invalidate(attendanceHistoryProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            Text(AppStrings.attendanceTodayLabel, style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.sm),
            todayAsync.when(
              data: (record) {
                final onDuty = record?.shiftStart != null && record?.shiftEnd == null;
                return Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Column(
                        children: [
                          DutyTimer(shiftStart: onDuty ? record!.shiftStart : null),
                          const SizedBox(height: AppSpacing.md),
                          if (record != null)
                            StatusBadge(label: record.status.name, color: _statusColor(record.status))
                          else
                            Text(AppStrings.attendanceNoRecord, style: AppTextStyles.bodyMuted),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: onDuty ? AppStrings.attendanceEndDuty : AppStrings.attendanceStartDuty,
                      isLoading: controllerState.isLoading,
                      onPressed: () {
                        final notifier = ref.read(attendanceControllerProvider.notifier);
                        onDuty ? notifier.endDuty() : notifier.startDuty();
                      },
                    ),
                    if (controllerState.hasError) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        onDuty ? AppStrings.attendanceEndFailed : AppStrings.attendanceStartFailed,
                        style: AppTextStyles.bodyMuted.copyWith(color: AppColors.statusRejected),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              error: (err, _) => Text(AppStrings.genericErrorBody, style: AppTextStyles.bodyMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(title: AppStrings.attendanceHistoryLabel),
            historyAsync.when(
              data: (records) {
                if (records.isEmpty) {
                  return const EmptyState(message: AppStrings.emptyGeneric);
                }
                return Column(
                  children: records.map((r) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(Formatters.date(r.dutyDate), style: AppTextStyles.body),
                              if (r.dutyHours != null)
                                Text(Formatters.dutyHours(r.dutyHours!), style: AppTextStyles.bodyMuted),
                            ],
                          ),
                          StatusBadge(label: r.status.name, color: _statusColor(r.status)),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              error: (err, _) => Text(AppStrings.genericErrorBody, style: AppTextStyles.bodyMuted),
            ),
          ],
        ),
      ),
    );
  }
}