import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/debug/demo_session.dart';
import '../models/officer.dart';
import '../services/officer_service.dart';
import 'auth_provider.dart';

/// The signed-in officer's own row, kept live via Realtime. Null means
/// either not signed in, or signed in but no officer row yet.
///
/// Demo-mode short-circuit added at the top — DELETE that block along with
/// core/debug/ once real Supabase access is back.
final currentOfficerProvider = StreamProvider<Officer?>((ref) {
  if (ref.watch(isDemoModeProvider)) {
    return Stream.value(demoOfficer);
  }

  final authUserId = ref.watch(currentAuthUserIdProvider);
  if (authUserId == null) return Stream.value(null);
  return OfficerService.watchByAuthUserId(authUserId);
});

final registrationStatusProvider = Provider<RegistrationStatus?>((ref) {
  return ref.watch(currentOfficerProvider).valueOrNull?.registrationStatus;
});

final isApprovedProvider = Provider<bool>((ref) {
  return ref.watch(registrationStatusProvider) == RegistrationStatus.approved;
});