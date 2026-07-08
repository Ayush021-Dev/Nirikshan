import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';

/// Raw Supabase auth state stream — emits on sign-in, sign-out, and
/// token refresh. Kept separate from the derived id/officer providers
/// below so anything that only cares about "is there a session at
/// all" doesn't need to watch the officer row too.
final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  return AuthService.onAuthStateChange;
});

/// Current auth user id, derived from the stream above. Falls back to
/// the synchronous AuthService.currentUser on the very first build,
/// so the app doesn't flash a "signed out" state for one frame before
/// the stream's first event arrives (onAuthStateChange doesn't replay
/// the existing session on subscribe).
final currentAuthUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  return authState.maybeWhen(
    data: (state) => state.session?.user.id,
    orElse: () => AuthService.currentUser?.id,
  );
});

/// Sign-in/sign-up/sign-out actions with loading/error state. Kept as
/// its own controller (rather than folded into the stream providers
/// above) so a failed login attempt surfaces as an AsyncError here
/// without disturbing currentAuthUserIdProvider — the UI shows the
/// error from this provider, not from the session stream.
class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController() : super(const AsyncValue.data(null));

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => AuthService.signIn(email: email, password: password),
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> officerFields,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => AuthService.signUp(
        email: email,
        password: password,
        officerFields: officerFields,
      ),
    );
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => AuthService.signOut());
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController();
});