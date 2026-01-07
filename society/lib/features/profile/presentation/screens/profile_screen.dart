import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/logger_service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchProfile();
    });
  }

  Future<void> _fetchProfile() async {
    final user = ref.read(authProvider);
    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
        });
      }

      final response = await SupabaseService.executeQuery<Map<String, dynamic>>(
        context: 'fetchProfile',
        query: () async {
          return await SupabaseService.client
              .from('users')
              .select('*')
              .eq('user_id', user.userId)
              .single();
        },
      );

      if (mounted) {
        setState(() {
          _profileData = response;
          _isLoading = false;
        });
      }
    } catch (e, stackTrace) {
      LoggerService.error('Error fetching profile', e, stackTrace);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = _getErrorMessage(e);
        });
      }
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Icons.shield;
      case 'receptionist':
        return Icons.person_outline;
      case 'resident':
        return Icons.people;
      default:
        return Icons.person;
    }
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return AppColors.errorRed;
      case 'receptionist':
        return AppColors.infoBlue;
      case 'resident':
        return AppColors.successGreen;
      default:
        return AppColors.gray600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

    if (_isLoading) {
      return Container(
        color: AppColors.backgroundLight,
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
          ),
        ),
      );
    }

    if (_error != null || _profileData == null) {
      return Container(
        color: AppColors.backgroundLight,
        child: ErrorStateWidget(
          message: _error ?? 'Profile not found',
          onRetry: _fetchProfile,
        ),
      );
    }

    return Container(
      color: AppColors.backgroundLight,
      child: SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Profile', style: AppTextStyles.h1),
            const SizedBox(height: 4),
            Text(
              'View your account information',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            // Cards Grid
            isMobile
                ? Column(
                    children: [
                      _buildPersonalInfoCard(),
                      const SizedBox(height: 16),
                      _buildContactInfoCard(),
                      const SizedBox(height: 16),
                      _buildAccountInfoCard(),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildPersonalInfoCard()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildContactInfoCard()),
                    ],
                  ),
            if (!isMobile) ...[
              const SizedBox(height: 16),
              _buildAccountInfoCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    return FadeInWidget(
      delay: const Duration(milliseconds: 100),
      child: Card(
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
                  Icon(Icons.person, size: 20, color: AppColors.primaryPurple),
                  const SizedBox(width: 8),
                  Text(
                    'Personal Information',
                    style: AppTextStyles.h3,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Your basic account details',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              _buildInfoRow(
                'User ID',
                _profileData!['user_id'] as String,
                isMono: true,
              ),
              const SizedBox(height: 16),
              _buildInfoRow(
                'Name',
                _profileData!['user_name'] as String,
                isBold: true,
              ),
              const SizedBox(height: 16),
              _buildInfoRow(
                'Role',
                _profileData!['role'] as String,
                customWidget: _buildRoleBadge(_profileData!['role'] as String),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactInfoCard() {
    return FadeInWidget(
      delay: const Duration(milliseconds: 200),
      child: Card(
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
                  Icon(Icons.mail, size: 20, color: AppColors.primaryPurple),
                  const SizedBox(width: 8),
                  Text(
                    'Contact Information',
                    style: AppTextStyles.h3,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Your contact details',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              _buildContactRow(
                Icons.mail,
                'Email',
                _profileData!['email'] as String,
              ),
              const SizedBox(height: 16),
              _buildContactRow(
                Icons.phone,
                'Mobile Number',
                _profileData!['mobile_number'] as String? ?? 'Not provided',
              ),
              if (_profileData!['flat_no'] != null) ...[
                const SizedBox(height: 16),
                _buildContactRow(
                  Icons.home,
                  'Flat Number',
                  _profileData!['flat_no'] as String,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountInfoCard() {
    return FadeInWidget(
      delay: const Duration(milliseconds: 300),
      child: Card(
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
              Text(
                'Account Information',
                style: AppTextStyles.h3,
              ),
              const SizedBox(height: 8),
              Text(
                'Account creation and status details',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account Created',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppFormatters.date(
                            DateTime.parse(_profileData!['created_at'] as String),
                          ),
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account Status',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.successGreen),
                          ),
                          child: Text(
                            'Active',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.successGreen,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false, bool isMono = false, Widget? customWidget}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: customWidget ??
                Text(
                  value,
                  style: isMono
                      ? AppTextStyles.bodySmall.copyWith(
                          fontFamily: 'monospace',
                        )
                      : AppTextStyles.bodyMedium.copyWith(
                          fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
                        ),
                  textAlign: TextAlign.right,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRoleBadge(String role) {
    final roleColor = _getRoleColor(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: roleColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: roleColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getRoleIcon(role),
            size: 14,
            color: roleColor,
          ),
          const SizedBox(width: 6),
          Text(
            role.toUpperCase(),
            style: AppTextStyles.bodySmall.copyWith(
              color: roleColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  
  String _getErrorMessage(Object error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('authentication') || errorStr.contains('login')) {
      return 'Authentication error. Please check your login status.';
    } else if (errorStr.contains('network') || errorStr.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorStr.contains('not found')) {
      return 'Profile not found. Please contact administrator.';
    } else if (errorStr.length > 100) {
      return '${errorStr.substring(0, 100)}...';
    }
    return error.toString();
  }
}

