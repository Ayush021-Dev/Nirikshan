import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/debug/demo_session.dart';
import '../../providers/auth_provider.dart';
import '../../providers/officer_provider.dart';
import '../../providers/unit_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/section_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final officerAsync = ref.watch(currentOfficerProvider);
    final unitAsync = ref.watch(currentUnitProvider);

    return AppScaffold(
      title: AppStrings.profileTitle,
      body: officerAsync.when(
        data: (officer) {
          if (officer == null) {
            return Center(child: Text(AppStrings.genericErrorBody, style: AppTextStyles.bodyMuted));
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    officer.name.isNotEmpty ? officer.name[0].toUpperCase() : '?',
                    style: AppTextStyles.h1.copyWith(color: AppColors.onPrimary),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(child: Text('${officer.rank} ${officer.name}', style: AppTextStyles.h2)),
              Center(child: Text(officer.badgeNumber, style: AppTextStyles.bodyMuted)),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(title: 'Details'),
              _Row(label: AppStrings.profileStationLabel, value: officer.station),
              _Row(label: AppStrings.districtLabel, value: officer.district),
              _Row(label: AppStrings.profileStatusLabel, value: officer.status.name),
              _Row(label: AppStrings.phoneLabel, value: officer.phone),
              _Row(label: AppStrings.emailLabel, value: officer.email),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: AppStrings.profileUnitLabel),
              unitAsync.when(
                data: (unit) => unit == null
                    ? Text(AppStrings.homeNoUnit, style: AppTextStyles.bodyMuted)
                    : Column(
                        children: [
                          _Row(label: 'Name', value: unit.name),
                          _Row(label: 'Type', value: unit.type.name),
                          _Row(label: 'Status', value: unit.status),
                        ],
                      ),
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                error: (err, _) => Text(AppStrings.genericErrorBody, style: AppTextStyles.bodyMuted),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: AppStrings.signOut,
                onPressed: () async {
                  ref.read(isDemoModeProvider.notifier).state = false;
                  await ref.read(authControllerProvider.notifier).signOut();
                },
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, _) => Center(child: Text(AppStrings.genericErrorBody, style: AppTextStyles.bodyMuted)),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMuted),
          Text(value, style: AppTextStyles.body),
        ],
      ),
    );
  }
}