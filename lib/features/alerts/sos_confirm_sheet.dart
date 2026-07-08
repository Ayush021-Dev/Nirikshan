import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/alert_provider.dart';
import '../../widgets/primary_button.dart';

/// Confirmation step before an SOS alert is sent — required per the PRD
/// ("prominent, but requires confirmation ... avoid accidental
/// triggers"). Call via showSosConfirmSheet(context).
class SosConfirmSheet extends ConsumerWidget {
  const SosConfirmSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sosState = ref.watch(sosControllerProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.statusEmergency, size: 40),
          const SizedBox(height: AppSpacing.md),
          Text(AppStrings.sosConfirmTitle, style: AppTextStyles.h2, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(AppStrings.sosConfirmBody, style: AppTextStyles.bodyMuted, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: AppStrings.sosConfirmSend,
            isLoading: sosState.isLoading,
            onPressed: () async {
              await ref.read(sosControllerProvider.notifier).send();
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(AppStrings.sosSentConfirmation)));
              }
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppStrings.cancel),
          ),
        ],
      ),
    );
  }
}

Future<void> showSosConfirmSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
    ),
    builder: (_) => const SosConfirmSheet(),
  );
}