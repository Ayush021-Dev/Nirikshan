import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase/supabase_client.dart';
import 'officer_service.dart';

/// Email/password auth (confirmed choice — no phone/OTP for this pitch).
///
/// Signup is a two-step write on top of Supabase Auth itself:
///   1. auth.signUp() creates the auth user
///   2. insert into `profiles` (role='officer') and `officers`
///      (registration_status='pending') using the new auth user's id
/// Both inserts use auth_user_id = the id just returned by signUp, per
/// the RLS policy (`auth_user_id = auth.uid()`) that scopes every other
/// table in this app.
class AuthService {
  AuthService._();

  static User? get currentUser => supabase.auth.currentUser;
  static bool get isSignedIn => currentUser != null;
  static Stream<AuthState> get onAuthStateChange =>
      supabase.auth.onAuthStateChange;

  static Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await supabase.auth.signInWithPassword(email: email, password: password);
  }

  /// Registers the auth user, then writes the `profiles` row and the
  /// `officers` row (registration_status defaults to 'pending' inside
  /// OfficerService.insertRegistration). `officerFields` should contain
  /// name/rank/badge_number/phone/email/district/station — collected
  /// by the registration form.
  static Future<void> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> officerFields,
  }) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    final authUserId = response.user?.id;
    if (authUserId == null) {
      throw StateError(
        'Sign up did not return a user id — cannot create officer profile.',
      );
    }

    await supabase.from('profiles').insert({
      'id': authUserId,
      'role': 'officer',
      'display_name': officerFields['name'],
      'phone': officerFields['phone'],
    });

    await OfficerService.insertRegistration({
      ...officerFields,
      'auth_user_id': authUserId,
    });
  }

  static Future<void> signOut() async {
    await supabase.auth.signOut();
  }
}