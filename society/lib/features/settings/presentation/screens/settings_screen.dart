import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../core/services/supabase_service.dart';

enum SettingsStep { identify, reset }

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  SettingsStep _step = SettingsStep.identify;
  bool _isLoading = false;
  String _error = '';
  String _success = '';

  // Step 1: Identify user
  final _identifierController = TextEditingController();
  Map<String, dynamic>? _userData;

  // Step 2: Reset password
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> _handleIdentifyUser() async {
    if (_identifierController.text.trim().isEmpty) {
      setState(() {
        _error = 'Please enter your username, email, or mobile number';
        _success = '';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
      _success = '';
    });

    try {
      final identifier = _identifierController.text.trim();
      
      // Find user by email, mobile number, or user name
      final response = await SupabaseService.executeQuery<Map<String, dynamic>?>(
        context: 'identifyUser',
        query: () async {
          return await SupabaseService.client
              .from('users')
              .select('user_id, mobile_number, user_name, email')
              .or('email.eq.$identifier,mobile_number.eq.$identifier,user_name.ilike.%$identifier%')
              .maybeSingle();
        },
      );

      if (response == null) {
        if (mounted) {
          setState(() {
            _error = 'User not found. Please check your username, email, or mobile number.';
            _isLoading = false;
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _userData = {
            'user_id': response['user_id'] as String,
            'mobile_number': response['mobile_number'] as String?,
            'user_name': response['user_name'] as String,
            'email': response['email'] as String,
          };
          _step = SettingsStep.reset;
          _success = 'User verified. Please enter your new password.';
          _isLoading = false;
        });
      }

      CustomSnackbar.show(
        context,
        message: 'User verified successfully',
        type: SnackbarType.success,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to verify user. Please try again.';
          _isLoading = false;
        });
        CustomSnackbar.show(
          context,
          message: 'Failed to verify user',
          type: SnackbarType.error,
        );
      }
    }
  }

  Future<void> _handleResetPassword() async {
    if (_newPasswordController.text.isEmpty) {
      setState(() {
        _error = 'Please enter a new password';
        _success = '';
      });
      return;
    }

    if (_newPasswordController.text.length < 6) {
      setState(() {
        _error = 'Password must be at least 6 characters long';
        _success = '';
      });
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() {
        _error = 'Passwords do not match';
        _success = '';
      });
      return;
    }

    if (_userData == null) {
      setState(() {
        _error = 'User data not found. Please start over.';
        _success = '';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
      _success = '';
    });

    try {
      // Hash new password
      final passwordHash = _hashPassword(_newPasswordController.text);

      // Update password in users table
      await SupabaseService.executeQuery<void>(
        context: 'updatePassword',
        query: () async {
          await SupabaseService.client
              .from('users')
              .update({'password_hash': passwordHash})
              .eq('user_id', _userData!['user_id'] as String);
        },
      );

      if (mounted) {
        CustomSnackbar.show(
          context,
          message: 'Password changed successfully!',
          type: SnackbarType.success,
        );

        setState(() {
          _success = 'Password changed successfully! You can now login with your new password.';
          _isLoading = false;
        });

        // Reset form after 2 seconds
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _resetForm();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to change password. Please try again.';
          _isLoading = false;
        });
        CustomSnackbar.show(
          context,
          message: 'Failed to change password',
          type: SnackbarType.error,
        );
      }
    }
  }

  void _resetForm() {
    setState(() {
      _step = SettingsStep.identify;
      _identifierController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      _userData = null;
      _error = '';
      _success = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.getScreenPadding(context);

    return Container(
      color: AppColors.backgroundLight,
      child: SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settings', style: AppTextStyles.h1),
            const SizedBox(height: 4),
            Text(
              'Manage your account settings',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.borderLight),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lock, size: 20, color: AppColors.primaryPurple),
                        const SizedBox(width: 8),
                        Text(
                          'Change Password',
                          style: AppTextStyles.h3,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Reset your password by verifying your account details',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_step == SettingsStep.identify) _buildIdentifyStep(),
                    if (_step == SettingsStep.reset) _buildResetStep(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdentifyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: 'Username, Email, or Mobile Number',
          controller: _identifierController,
          hint: 'Enter your username, email, or mobile number',
          enabled: !_isLoading,
        ),
        const SizedBox(height: 8),
        Text(
          "We'll verify your account and allow you to change your password",
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.errorRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.errorRed),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 20, color: AppColors.errorRed),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.errorRed,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_success.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.successGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.successGreen),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: 20, color: AppColors.successGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _success,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.successGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: CustomButton(
            text: 'Verify User',
            icon: Icons.verified_user,
            isLoading: _isLoading,
            onPressed: _isLoading ? null : _handleIdentifyUser,
          ),
        ),
      ],
    );
  }

  Widget _buildResetStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_userData != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verified User:',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Name: ${_userData!['user_name']}',
                  style: AppTextStyles.bodySmall,
                ),
                Text(
                  'Email: ${_userData!['email']}',
                  style: AppTextStyles.bodySmall,
                ),
                if (_userData!['mobile_number'] != null)
                  Text(
                    'Mobile: ${_userData!['mobile_number']}',
                    style: AppTextStyles.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        CustomTextField(
          label: 'New Password',
          controller: _newPasswordController,
          hint: 'Enter new password (min 6 characters)',
          obscureText: !_showPassword,
          enabled: !_isLoading,
          suffixIcon: IconButton(
            icon: Icon(
              _showPassword ? Icons.visibility_off : Icons.visibility,
              color: AppColors.textTertiary,
            ),
            onPressed: () {
              setState(() {
                _showPassword = !_showPassword;
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: 'Confirm Password',
          controller: _confirmPasswordController,
          hint: 'Confirm new password',
          obscureText: !_showConfirmPassword,
          enabled: !_isLoading,
          suffixIcon: IconButton(
            icon: Icon(
              _showConfirmPassword ? Icons.visibility_off : Icons.visibility,
              color: AppColors.textTertiary,
            ),
            onPressed: () {
              setState(() {
                _showConfirmPassword = !_showConfirmPassword;
              });
            },
          ),
        ),
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.errorRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.errorRed),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 20, color: AppColors.errorRed),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.errorRed,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_success.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.successGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.successGreen),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: 20, color: AppColors.successGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _success,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.successGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Back',
                icon: Icons.arrow_back,
                type: ButtonType.secondary,
                onPressed: _isLoading ? null : _resetForm,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                text: 'Change Password',
                icon: Icons.lock_reset,
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _handleResetPassword,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

