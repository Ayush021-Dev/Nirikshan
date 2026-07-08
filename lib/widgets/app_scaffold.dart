import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Shared scaffold shell for feature screens needing a plain AppBar +
/// background, so that combination isn't repeated everywhere. Screens
/// with custom AppBar actions (home_screen) build their own Scaffold.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title), actions: actions),
      floatingActionButton: floatingActionButton,
      body: SafeArea(child: body),
    );
  }
}