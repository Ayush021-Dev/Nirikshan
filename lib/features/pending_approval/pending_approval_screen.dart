import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/debug/demo_session.dart';
import '../../models/officer.dart';
import '../../providers/auth_provider.dart';
import '../../providers/officer_provider.dart';
import '../../widgets/primary_button.dart';

/// Realtime-driven: `currentOfficerProvider` is a StreamProvider, so the
/// moment the dashboard flips registration_status, this rebuilds and the
/// router redirect (which also watches that provider) sends the officer
/// on to /home automatically — no manual refresh needed here.
class PendingApprovalScreen extends ConsumerWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final officerAsync = ref.watch(currentOfficerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            child: officerAsync.when(
              data: (officer) => _StatusView(officer: officer),
              loading: () =>
                  const CircularProgressIndicator(color: AppColors.primary),
              error: (err, _) => const _ErrorView(),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusView extends ConsumerWidget {
  const _StatusView({required this.officer});
  final Officer? officer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = officer?.registrationStatus;
    final isRejected = status == RegistrationStatus.rejected;
    final reviewNote = officer?.reviewNote;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isRejected ? Icons.error_outline : Icons.hourglass_top,
          size: 56,
          color: isRejected ? AppColors.statusRejected : AppColors.statusPending,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          isRejected ? AppStrings.rejectedTitle : AppStrings.pendingTitle,
          style: AppTextStyles.h2,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          isRejected ? AppStrings.rejectedBody : AppStrings.pendingBody,
          style: AppTextStyles.bodyMuted,
          textAlign: TextAlign.center,
        ),
        if (isRejected && reviewNote != null && reviewNote.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.rejectedReviewNoteLabel, style: AppTextStyles.label),
                const SizedBox(height: AppSpacing.xs),
                Text(reviewNote, style: AppTextStyles.body),
              ],
            ),
          ),
        ],
        if (!isRejected) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.pendingWaitHint,
            style: AppTextStyles.bodyMuted,
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(
          label: AppStrings.signOut,
          onPressed: () async {
            // Demo-mode: also clears the bypass so sign-out doesn't get
            // immediately re-redirected past login. DELETE this line
            // along with core/debug/ once real Supabase access is back.
            ref.read(isDemoModeProvider.notifier).state = false;
            await ref.read(authControllerProvider.notifier).signOut();
          },
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.info_outline, size: 48, color: AppColors.charcoalMuted),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppStrings.genericErrorBody,
          style: AppTextStyles.bodyMuted,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}