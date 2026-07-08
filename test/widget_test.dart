// Basic smoke test: confirms the app boots into NirikshanApp without
// throwing, and that MaterialApp.router is wired up (a real render test).
//
// NOTE: this test currently can't run against a real Supabase connection —
// AppSupabase.init() reads `.env` and calls Supabase.initialize(), both of
// which need a real environment. Once services/providers exist, prefer
// testing those in isolation (e.g. mocking SupabaseClient) rather than
// booting the whole app through main(). This file is a placeholder to keep
// `flutter test` from failing on stale template code — expand it once
// there's real app logic worth testing.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nirikshan/main.dart';

void main() {
  testWidgets('NirikshanApp renders without throwing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: NirikshanApp()),
    );

    // Confirms MaterialApp.router mounted successfully (i.e. appRouterProvider
    // resolved and the initial route — splash — rendered something).
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}