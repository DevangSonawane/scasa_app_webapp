import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/animation_constants.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../../../../shared/widgets/animations/scale_animation_widget.dart';
import '../../../../shared/widgets/animations/fade_slide_widget.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../providers/auth_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _flatNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _selectedRole;
  
  late AnimationController _buttonScaleController;

  @override
  void initState() {
    super.initState();
    _buttonScaleController = AnimationController(
      duration: AnimationConstants.fast,
      vsync: this,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _flatNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _buttonScaleController.dispose();
    super.dispose();
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Additional validation
    if (_selectedRole == null || _selectedRole!.isEmpty) {
      CustomSnackbar.show(
        context,
        message: 'Please select a role',
        type: SnackbarType.error,
      );
      return;
    }

    if (_selectedRole == 'resident' && 
        (_flatNumberController.text.isEmpty || _flatNumberController.text.trim().isEmpty)) {
      CustomSnackbar.show(
        context,
        message: 'Flat number is required for residents',
        type: SnackbarType.error,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authNotifier = ref.read(authProvider.notifier);
    final error = await authNotifier.signup(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      role: _selectedRole!,
      mobileNumber: _phoneController.text.trim().isNotEmpty 
          ? _phoneController.text.trim() 
          : null,
      flatNumber: _flatNumberController.text.trim().isNotEmpty
          ? _flatNumberController.text.trim()
          : null,
    );

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    if (error == null) {
      // Success - auto-login after signup
      Navigator.of(context)
          .pushReplacementNamed(AppConstants.dashboardRoute);
    } else {
      CustomSnackbar.show(
        context,
        message: error,
        type: SnackbarType.error,
        duration: const Duration(seconds: 4),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF2F0F7), // Match website background
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Back Button and Logo
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.of(context).pop(),
                            color: AppColors.textPrimary,
                          ),
                          const Spacer(),
                        ],
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Animated Logo
                      ScaleAnimationWidget(
                        duration: AnimationConstants.slow,
                        beginScale: 0.8,
                        curve: AnimationConstants.bounceCurve,
                        child: FadeInWidget(
                          duration: AnimationConstants.medium,
                          child: _buildLogo(),
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Subtitle
                      FadeInWidget(
                        duration: AnimationConstants.medium,
                        child: Text(
                          'Create your account',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Signup Card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: AppColors.primaryPurple.withValues(alpha: 0.1),
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Create Account',
                                style: AppTextStyles.h1.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Fill in the details to create your account',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 24),
                              
                              // Name Field
                              FadeSlideWidget(
                                delay: const Duration(milliseconds: 200),
                                child: CustomTextField(
                                  label: 'Full Name *',
                                  hint: 'Enter your full name',
                                  controller: _nameController,
                                  validator: (value) => Validators.required(value, fieldName: 'Full name'),
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Email Field
                              FadeSlideWidget(
                                delay: const Duration(milliseconds: 250),
                                child: CustomTextField(
                                  label: 'Email *',
                                  hint: 'Enter your email',
                                  controller: _emailController,
                                  validator: Validators.email,
                                  keyboardType: TextInputType.emailAddress,
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Role Field
                              FadeSlideWidget(
                                delay: const Duration(milliseconds: 300),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Role *',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      value: _selectedRole,
                                      decoration: InputDecoration(
                                        hintText: 'Select your role',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                            color: AppColors.borderMedium,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                            color: AppColors.borderMedium,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(6),
                                          borderSide: BorderSide(
                                            color: AppColors.primaryPurple,
                                            width: 2,
                                          ),
                                        ),
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 16,
                                        ),
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'admin',
                                          child: Text('Admin'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'receptionist',
                                          child: Text('Receptionist'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'resident',
                                          child: Text('Resident'),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedRole = value;
                                          if (value != 'resident') {
                                            _flatNumberController.clear();
                                          }
                                        });
                                        HapticHelper.selection();
                                      },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please select a role';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Flat Number Field (conditional)
                              if (_selectedRole == 'resident')
                                FadeSlideWidget(
                                  delay: const Duration(milliseconds: 350),
                                  child: CustomTextField(
                                    label: 'Flat Number *',
                                    hint: 'e.g., A-101',
                                    controller: _flatNumberController,
                                    validator: (value) => Validators.required(value, fieldName: 'Flat number'),
                                  ),
                                ),
                              
                              if (_selectedRole == 'resident')
                                const SizedBox(height: 20),
                              
                              // Phone Number Field
                              FadeSlideWidget(
                                delay: Duration(milliseconds: _selectedRole == 'resident' ? 400 : 350),
                                child: CustomTextField(
                                  label: 'Phone Number',
                                  hint: 'Enter your phone number (optional)',
                                  controller: _phoneController,
                                  validator: (value) {
                                    if (value != null && value.isNotEmpty) {
                                      return Validators.phone(value);
                                    }
                                    return null;
                                  },
                                  keyboardType: TextInputType.phone,
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Password Field
                              FadeSlideWidget(
                                delay: Duration(milliseconds: _selectedRole == 'resident' ? 450 : 400),
                                child: CustomTextField(
                                  label: 'Password *',
                                  hint: 'Create a password',
                                  controller: _passwordController,
                                  validator: Validators.password,
                                  obscureText: _obscurePassword,
                                  suffixIcon: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                      HapticHelper.selection();
                                    },
                                    child: AnimatedRotation(
                                      turns: _obscurePassword ? 0 : 0.5,
                                      duration: AnimationConstants.normal,
                                      child: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Confirm Password Field
                              FadeSlideWidget(
                                delay: Duration(milliseconds: _selectedRole == 'resident' ? 500 : 450),
                                child: CustomTextField(
                                  label: 'Confirm Password *',
                                  hint: 'Confirm your password',
                                  controller: _confirmPasswordController,
                                  validator: _validateConfirmPassword,
                                  obscureText: _obscureConfirmPassword,
                                  suffixIcon: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _obscureConfirmPassword = !_obscureConfirmPassword;
                                      });
                                      HapticHelper.selection();
                                    },
                                    child: AnimatedRotation(
                                      turns: _obscureConfirmPassword ? 0 : 0.5,
                                      duration: AnimationConstants.normal,
                                      child: Icon(
                                        _obscureConfirmPassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: 24),
                              
                              // Sign Up Button
                              FadeSlideWidget(
                                delay: Duration(milliseconds: _selectedRole == 'resident' ? 550 : 500),
                                child: CustomButton(
                                  text: 'Create Account',
                                  onPressed: _handleSignup,
                                  isLoading: _isLoading,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Sign In Link
                      FadeSlideWidget(
                        delay: Duration(milliseconds: _selectedRole == 'resident' ? 600 : 550),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).pop();
                              },
                              child: Text(
                                'Sign in',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.primaryPurple,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Note
                      FadeSlideWidget(
                        delay: Duration(milliseconds: _selectedRole == 'resident' ? 650 : 600),
                        child: Text(
                          '* Required fields\nNote: Admin accounts require approval from existing administrators',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'SC',
          style: AppTextStyles.h1.copyWith(
            color: AppColors.black,
            fontSize: 48,
          ),
        ),
        Text(
          'ASA',
          style: AppTextStyles.h1.copyWith(
            color: AppColors.primaryPurple,
            fontSize: 48,
          ),
        ),
      ],
    );
  }
}

