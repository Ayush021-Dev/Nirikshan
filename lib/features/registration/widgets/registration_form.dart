import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/primary_button.dart';

class RegistrationForm extends ConsumerStatefulWidget {
  const RegistrationForm({super.key});

  @override
  ConsumerState<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends ConsumerState<RegistrationForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _rankController = TextEditingController();
  final _badgeNumberController = TextEditingController();
  final _phoneController = TextEditingController();
  final _districtController = TextEditingController();
  final _stationController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _rankController.dispose();
    _badgeNumberController.dispose();
    _phoneController.dispose();
    _districtController.dispose();
    _stationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String message) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    await ref.read(authControllerProvider.notifier).signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      officerFields: {
        'name': _nameController.text.trim(),
        'rank': _rankController.text.trim(),
        'badge_number': _badgeNumberController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'district': _districtController.text.trim(),
        'station': _stationController.text.trim(),
      },
    );
    // No manual navigation on success — once the officers row lands
    // (registration_status = 'pending'), appRouterProvider's redirect
    // picks it up via currentOfficerProvider and routes to
    // pendingApproval on its own.
  }

  String _errorMessage(Object error) {
    if (error is PostgrestException && error.code == '23505') {
      return AppStrings.registrationDuplicate;
    }
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('already registered') || msg.contains('already exists')) {
        return AppStrings.registrationDuplicate;
      }
    }
    return AppStrings.registrationFailed;
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    ref.listen<AsyncValue<void>>(authControllerProvider, (previous, next) {
      next.whenOrNull(
        error: (error, stackTrace) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_errorMessage(error))),
          );
        },
        data: (_) {
          // Fires on the transition into a successful, non-loading
          // state — including the initial state, so guard on previous
          // having actually been loading (i.e. this was the result of
          // an in-flight signUp() call, not just first build).
          if (previous?.isLoading == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(AppStrings.registrationSubmitted)),
            );
          }
        },
      );
    });

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: AppStrings.fullNameLabel),
            validator: (v) => _requiredValidator(v, AppStrings.fullNameLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _rankController,
            decoration: const InputDecoration(labelText: AppStrings.rankLabel),
            validator: (v) => _requiredValidator(v, AppStrings.rankLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _badgeNumberController,
            decoration: const InputDecoration(labelText: AppStrings.badgeNumberLabel),
            validator: (v) => _requiredValidator(v, AppStrings.badgeNumberLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: AppStrings.phoneLabel),
            validator: (v) => _requiredValidator(v, AppStrings.phoneLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _districtController,
            decoration: const InputDecoration(labelText: AppStrings.districtLabel),
            validator: (v) => _requiredValidator(v, AppStrings.districtLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _stationController,
            decoration: const InputDecoration(labelText: AppStrings.stationLabel),
            validator: (v) => _requiredValidator(v, AppStrings.stationLabel),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: AppStrings.emailLabel),
            validator: (v) => _requiredValidator(v, AppStrings.emailRequired),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: AppStrings.passwordLabel,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) => _requiredValidator(v, AppStrings.passwordRequired),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: AppStrings.submitRegistration,
            isLoading: authState.isLoading,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: () => context.pop(),
            child: const Text(AppStrings.registrationGoToLogin),
          ),
        ],
      ),
    );
  }
}