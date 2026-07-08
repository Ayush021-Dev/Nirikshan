import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/debug/demo_session.dart';
import '../../core/router/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/officer_provider.dart';
import 'widgets/quick_action_tile.dart';
import 'widgets/status_card.dart';

/// Landing screen post-approval. Quick-actions grid covers every
/// route that exists so far; SOS is deliberately its own prominent button
/// rather than a grid tile (PRD: "prominent, but requires confirmation") —
/// it currently opens Alert History since sos_confirm_sheet isn't built
/// yet. That routing gets replaced once alerts/ lands.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final officerAsync = ref.watch(currentOfficerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
      body: SafeArea(
        child: officerAsync.when(
          data: (officer) {
            if (officer == null) {
              return const Center(child: Text(AppStrings.genericErrorBody));
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StatusCard(officer: officer),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () => context.push(AppRoutes.alertHistory),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.statusEmergency,
                        foregroundColor: AppColors.onStatus,
                      ),
                      icon: const Icon(Icons.warning_amber_rounded),
                      label: Text(AppStrings.sosButtonLabel),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 1.3,
                    children: [
                      QuickActionTile(
                        icon: Icons.assignment_outlined,
                        label: AppStrings.quickActionDeployment,
                        onTap: () => context.push(AppRoutes.deployment),
                      ),
                      QuickActionTile(
                        icon: Icons.my_location,
                        label: AppStrings.quickActionTracking,
                        onTap: () => context.push(AppRoutes.tracking),
                      ),
                      QuickActionTile(
                        icon: Icons.access_time,
                        label: AppStrings.quickActionAttendance,
                        onTap: () => context.push(AppRoutes.attendance),
                      ),
                      QuickActionTile(
                        icon: Icons.notifications_none,
                        label: AppStrings.quickActionAlerts,
                        onTap: () => context.push(AppRoutes.alertHistory),
                      ),
                      QuickActionTile(
                        icon: Icons.videocam_outlined,
                        label: AppStrings.quickActionVideoRequest,
                        onTap: () => context.push(AppRoutes.videoRequest),
                      ),
                      QuickActionTile(
                        icon: Icons.person_outline,
                        label: AppStrings.quickActionProfile,
                        onTap: () => context.push(AppRoutes.profile),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  TextButton(
                    onPressed: () async {
                      // Demo-mode: DELETE this line along with core/debug/
                      // once real Supabase access is back.
                      ref.read(isDemoModeProvider.notifier).state = false;
                      await ref.read(authControllerProvider.notifier).signOut();
                    },
                    child: Text(AppStrings.signOut),
                  ),
                ],
              ),
            );
          },
          loading: () =>
              const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          error: (err, _) => Center(child: Text(AppStrings.genericErrorBody)),
        ),
      ),
    );
  }
}