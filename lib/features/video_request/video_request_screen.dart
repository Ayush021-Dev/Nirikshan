import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/video_request.dart';
import '../../providers/video_request_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';

/// Actual video call is stubbed per the PRD — this screen only reflects
/// real request/response state; the "active" state shows a stand-in call
/// surface rather than a real video feed.
class VideoRequestScreen extends ConsumerWidget {
  const VideoRequestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestAsync = ref.watch(latestVideoRequestProvider);
    final controllerState = ref.watch(videoRequestControllerProvider);

    return AppScaffold(
      title: AppStrings.videoRequestTitle,
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: requestAsync.when(
          data: (request) {
            if (request == null) {
              return const EmptyState(
                message: AppStrings.videoRequestNone,
                icon: Icons.videocam_outlined,
              );
            }
            switch (request.status) {
              case VideoRequestStatus.pending:
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.videocam_outlined, size: 48, color: AppColors.primary),
                      const SizedBox(height: AppSpacing.md),
                      Text(AppStrings.videoRequestPending,
                          style: AppTextStyles.body, textAlign: TextAlign.center),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        label: AppStrings.videoRequestAccept,
                        isLoading: controllerState.isLoading,
                        onPressed: () => ref
                            .read(videoRequestControllerProvider.notifier)
                            .respond(requestId: request.id, accept: true),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () => ref
                            .read(videoRequestControllerProvider.notifier)
                            .respond(requestId: request.id, accept: false),
                        child: Text(AppStrings.videoRequestDecline),
                      ),
                    ],
                  ),
                );
              case VideoRequestStatus.active:
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 220,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.charcoal,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          AppStrings.videoRequestActive,
                          style: AppTextStyles.body.copyWith(color: AppColors.onPrimary),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        label: AppStrings.videoRequestEndSession,
                        isLoading: controllerState.isLoading,
                        onPressed: () =>
                            ref.read(videoRequestControllerProvider.notifier).end(request.id),
                      ),
                    ],
                  ),
                );
              case VideoRequestStatus.declined:
              case VideoRequestStatus.ended:
                return Center(
                  child: Text(
                    AppStrings.videoRequestEnded,
                    style: AppTextStyles.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                );
            }
          },
          loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          error: (err, _) =>
              Center(child: Text(AppStrings.genericErrorBody, style: AppTextStyles.bodyMuted)),
        ),
      ),
    );
  }
}