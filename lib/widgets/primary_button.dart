import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Full-width primary action button with a built-in loading spinner
/// state — every form submit button in the app should use this rather
/// than a raw ElevatedButton, so the disabled/loading treatment is
/// consistent everywhere (login, registration, start/end duty, SOS
/// confirm, etc).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.onPrimary,
                ),
              )
            : Text(label),
      ),
    );
  }
}