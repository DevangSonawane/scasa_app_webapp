import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/statistics_card.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/responsive_statistics_grid.dart';
import '../../../../shared/widgets/clickable_table_widget.dart';
import '../../../../shared/widgets/animations/shimmer_loading.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../core/utils/formatters.dart';
import '../../providers/users_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/data/models/user_model.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(usersNotifierProvider);
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

    return usersAsync.when(
      data: (users) {
        final admins = users.where((u) => u.role == 'Admin').length;
        final receptionists = users.where((u) => u.role == 'Receptionist').length;
        final residents = users.where((u) => u.role == 'Resident').length;
        
        // Filter users based on search query
        final List<UserModel> filteredUsers = _searchQuery.isEmpty
            ? users
            : users.where((u) {
                final query = _searchQuery.toLowerCase();
                return u.name.toLowerCase().contains(query) ||
                    u.email.toLowerCase().contains(query) ||
                    (u.phone?.toLowerCase().contains(query) ?? false) ||
                    u.role.toLowerCase().contains(query) ||
                    (u.flatNumber?.toLowerCase().contains(query) ?? false);
              }).toList();
        
        return Container(
          color: AppColors.backgroundLight,
          child: SingleChildScrollView(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('User Management', style: AppTextStyles.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Manage all system users',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              text: 'Create User',
                              icon: Icons.add,
                              onPressed: () {
                                Navigator.pushNamed(context, AppConstants.createUserRoute);
                              },
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('User Management', style: AppTextStyles.h1),
                              const SizedBox(height: 4),
                              Text(
                                'Manage all system users',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          CustomButton(
                            text: 'Create User',
                            icon: Icons.add,
                            onPressed: () {
                              Navigator.pushNamed(context, AppConstants.createUserRoute);
                            },
                          ),
                        ],
                      ),
                const SizedBox(height: 24),
                
                // Statistics Cards
                ResponsiveStatisticsGrid(
                  children: [
                    StatisticsCard(
                      title: 'Total Users',
                      value: '${users.length}',
                      subtitle: 'All system users',
                      borderColor: AppColors.primaryPurple,
                      valueColor: AppColors.primaryPurple,
                      icon: Icons.people,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Admins',
                      value: '$admins',
                      subtitle: 'Administrators',
                      borderColor: AppColors.primaryPurple,
                      valueColor: AppColors.primaryPurple,
                      icon: Icons.shield,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Receptionists',
                      value: '$receptionists',
                      subtitle: 'Staff members',
                      borderColor: AppColors.infoBlue,
                      valueColor: AppColors.infoBlue,
                      icon: Icons.person,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Residents',
                      value: '$residents',
                      subtitle: 'Resident users',
                      borderColor: AppColors.successGreen,
                      valueColor: AppColors.successGreen,
                      icon: Icons.home,
                      showTrend: true,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Search
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search users...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 24),
                
                // Users Table/Cards
                ClickableTableWidget<UserModel>(
                  columns: const [
                    'Name',
                    'Email',
                    'Phone',
                    'Role',
                    'Flat Number',
                    'Created Date',
                  ],
                  data: filteredUsers,
                  buildTableCells: (context, UserModel user, int index) {
                    return [
                      DataCell(
                        Text(
                          user.name,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          user.email,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          user.phone ?? '-',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getRoleColor(user.role).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            user.role,
                            style: TextStyle(
                              color: _getRoleColor(user.role),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          user.flatNumber ?? '-',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          AppFormatters.dateShort(user.createdAt),
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                    ];
                  },
                  buildCardContent: (context, UserModel user, int index) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.name,
                                    style: AppTextStyles.h4,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    user.email,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getRoleColor(user.role).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                user.role,
                                style: TextStyle(
                                  color: _getRoleColor(user.role),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (user.phone != null)
                          _buildCardInfoRow('Phone', user.phone!, context),
                        if (user.flatNumber != null)
                          _buildCardInfoRow('Flat Number', user.flatNumber!, context),
                        _buildCardInfoRow('Created', AppFormatters.dateShort(user.createdAt), context),
                      ],
                    );
                  },
                  onItemTap: (UserModel user, int index) {
                    Navigator.pushNamed(
                      context,
                      '${AppConstants.usersRoute}/${user.id}',
                      arguments: user.id,
                    );
                  },
                  trailingBuilder: (int index) {
                    final UserModel user = filteredUsers[index];
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '${AppConstants.usersRoute}/${user.id}/edit',
                              arguments: user.id,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: AppColors.errorRed),
                          onPressed: () {
                            ref.read(usersNotifierProvider.notifier).deleteUser(user.id);
                          },
                        ),
                      ],
                    );
                  },
                  emptyMessage: 'No users found',
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Container(
        color: AppColors.backgroundLight,
        child: SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header shimmer
              isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerLoading(width: 180, height: 32),
                        const SizedBox(height: 8),
                        ShimmerLoading(width: 200, height: 16),
                        const SizedBox(height: 16),
                        ShimmerLoading(width: double.infinity, height: 56),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerLoading(width: 180, height: 32),
                            const SizedBox(height: 8),
                            ShimmerLoading(width: 200, height: 16),
                          ],
                        ),
                        ShimmerLoading(width: 140, height: 56),
                      ],
                    ),
              const SizedBox(height: 24),
              
              // Statistics cards shimmer
              ResponsiveStatisticsGrid(
                children: [
                  const CardShimmer(),
                  const CardShimmer(),
                  const CardShimmer(),
                ],
              ),
              const SizedBox(height: 24),
              
              // Search shimmer
              ShimmerLoading(width: double.infinity, height: 56),
              const SizedBox(height: 24),
              
              // Table rows shimmer
              ...List.generate(3, (index) => const TableRowShimmer()),
            ],
          ),
        ),
      ),
      error: (error, stack) => ErrorStateWidget(
        message: _getErrorMessage(error),
        onRetry: () => ref.invalidate(usersNotifierProvider),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return AppColors.primaryPurple;
      case 'receptionist':
        return AppColors.infoBlue;
      case 'resident':
        return AppColors.successGreen;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getErrorMessage(Object error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('authentication') || errorStr.contains('login')) {
      return 'Authentication error. Please check your login status.';
    } else if (errorStr.contains('network') || errorStr.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorStr.length > 100) {
      return '${errorStr.substring(0, 100)}...';
    }
    return error.toString();
  }

  Widget _buildCardInfoRow(String label, String value, BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 8.0 : 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: isMobile ? 100 : 120,
            child: Text(
              '$label:',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
