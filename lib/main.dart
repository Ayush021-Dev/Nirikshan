import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/supabase/supabase_client.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';

// NOTE: this file imports `core/router/app_router.dart`, which is the next
// file going into the project (batch 4) — it doesn't exist yet, so this
// won't compile until that lands. Wiring it in now so main.dart doesn't
// need to change again once the router skeleton is in place.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppSupabase.init();

  runApp(const ProviderScope(child: NirikshanApp()));
}

class NirikshanApp extends ConsumerWidget {
  const NirikshanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}