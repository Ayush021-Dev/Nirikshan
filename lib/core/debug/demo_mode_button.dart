import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_colors.dart';
import 'demo_session.dart';

/// Pins a small "Continue in Demo Mode" affordance over the login screen.
/// Purely a route-level overlay — does not modify LoginScreen/LoginForm.
/// DELETE once real Supabase access is back.
class DemoModeWrapper extends ConsumerWidget {
  const DemoModeWrapper({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: TextButton(
                onPressed: () =>
                    ref.read(isDemoModeProvider.notifier).state = true,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.surfaceAlt,
                  foregroundColor: AppColors.charcoalMuted,
                ),
                child: const Text(
                  'Test Mode',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}