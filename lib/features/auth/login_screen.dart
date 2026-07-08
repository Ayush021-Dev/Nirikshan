import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import 'widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xxl),
              Text(AppStrings.appName, style: AppTextStyles.h1),
              const SizedBox(height: AppSpacing.xs),
              Text(AppStrings.loginTitle, style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.xs),
              Text(AppStrings.loginSubtitle, style: AppTextStyles.bodyMuted),
              const SizedBox(height: AppSpacing.xl),
              const LoginForm(),
            ],
          ),
        ),
      ),
    );
  }
}