import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper around Supabase initialization and access.
///
/// - URL and anon/publishable key are loaded from `.env` (never hardcoded,
///   never the service_role key — see `.env.example`).
/// - Call `AppSupabase.init()` once in `main()` before `runApp`.
/// - Elsewhere in the app, use `AppSupabase.client` to get the
///   `SupabaseClient`, or the `supabase` top-level getter for brevity.
class AppSupabase {
  AppSupabase._();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    await dotenv.load(fileName: '.env');

    final url = dotenv.env['SUPABASE_URL'];
    final anonKey = dotenv.env['SUPABASE_ANON_KEY'];

    if (url == null || url.isEmpty || anonKey == null || anonKey.isEmpty) {
      throw StateError(
        'SUPABASE_URL / SUPABASE_ANON_KEY are missing from .env. '
        'Copy .env.example to .env and fill in the values before running.',
      );
    }

    await Supabase.initialize(
      url: url,
      publishableKey: anonKey,
      // Reasonable defaults for a mobile field app: keep sessions alive
      // across restarts, and don't be too aggressive about realtime
      // reconnect backoff.
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );

    _initialized = true;
  }

  static SupabaseClient get client => Supabase.instance.client;
}

/// Convenience top-level accessor, mirroring the common `supabase_flutter`
/// pattern (`final supabase = Supabase.instance.client;`) used throughout
/// services/ and providers/.
SupabaseClient get supabase => AppSupabase.client;