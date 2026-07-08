import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../debug/demo_mode_button.dart';
import '../debug/demo_session.dart';
import '../../models/officer.dart';
import '../../providers/auth_provider.dart';
import '../../providers/officer_provider.dart';
import '../../features/auth/login_screen.dart';
import '../../features/registration/registration_screen.dart';
import '../../features/pending_approval/pending_approval_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/deployment/deployment_screen.dart';
import '../../features/tracking/tracking_screen.dart';
import '../../features/attendance/attendance_screen.dart';
import '../../features/alerts/alert_history_screen.dart';
import '../../features/video_request/video_request_screen.dart';
import '../../features/profile/profile_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const registration = '/registration';
  static const pendingApproval = '/pending-approval';
  static const home = '/home';
  static const deployment = '/deployment';
  static const tracking = '/tracking';
  static const attendance = '/attendance';
  static const alertHistory = '/alerts';
  static const videoRequest = '/video-request';
  static const profile = '/profile';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();

  ref.listen(currentAuthUserIdProvider, (_, _) => refreshNotifier.refresh());
  ref.listen(currentOfficerProvider, (_, _) => refreshNotifier.refresh());
  // Demo-mode: DELETE this listener along with core/debug/ once real
  // Supabase access is back.
  ref.listen(isDemoModeProvider, (_, _) => refreshNotifier.refresh());

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const _Placeholder(title: 'Splash'),
      ),
      GoRoute(
        path: AppRoutes.login,
        // DemoModeWrapper overlay is pitch-only — DELETE and revert to
        // `const LoginScreen()` once real Supabase access is back.
        builder: (context, state) => const DemoModeWrapper(child: LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.registration,
        builder: (context, state) => const RegistrationScreen(),
      ),
      GoRoute(
        path: AppRoutes.pendingApproval,
        builder: (context, state) => const PendingApprovalScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.deployment,
        builder: (context, state) => const DeploymentScreen(),
      ),
      GoRoute(
        path: AppRoutes.tracking,
        builder: (context, state) => const TrackingScreen(),
      ),
      GoRoute(
        path: AppRoutes.attendance,
        builder: (context, state) => const AttendanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.alertHistory,
        builder: (context, state) => const AlertHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.videoRequest,
        builder: (context, state) => const VideoRequestScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

String? _redirect(Ref ref, GoRouterState state) {
  final demoMode = ref.read(isDemoModeProvider);

  final authUserId = ref.read(currentAuthUserIdProvider);
  final officerAsync = ref.read(currentOfficerProvider);

  final loggingIn = state.matchedLocation == AppRoutes.login;
  final registering = state.matchedLocation == AppRoutes.registration;
  final onSplash = state.matchedLocation == AppRoutes.splash;
  final onPendingApproval = state.matchedLocation == AppRoutes.pendingApproval;

  if (!demoMode && authUserId == null) {
    return (loggingIn || registering) ? null : AppRoutes.login;
  }

  if (officerAsync.isLoading) {
    return onSplash ? null : AppRoutes.splash;
  }

  final officer = officerAsync.valueOrNull;

  if (officer == null) {
    return onPendingApproval ? null : AppRoutes.pendingApproval;
  }

  final approved = officer.registrationStatus == RegistrationStatus.approved;

  if (!approved) {
    return onPendingApproval ? null : AppRoutes.pendingApproval;
  }

  if (loggingIn || registering || onSplash || onPendingApproval) {
    return AppRoutes.home;
  }

  return null;
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '$title screen — under construction.\n${AppStrings.appName}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.charcoalMuted),
          ),
        ),
      ),
    );
  }
}