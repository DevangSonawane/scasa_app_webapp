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
import '../../../../core/utils/permissions.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../providers/helpers_provider.dart';
import '../../data/models/helper_model.dart';
import 'add_helper_screen.dart';
import 'edit_helper_screen.dart';
import 'view_helper_screen.dart';

class HelpersScreen extends ConsumerStatefulWidget {
  const HelpersScreen({super.key});

  @override
  ConsumerState<HelpersScreen> createState() => _HelpersScreenState();
}

class _HelpersScreenState extends ConsumerState<HelpersScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final helpersAsync = ref.watch(helpersNotifierProvider);
    final user = ref.watch(authProvider);
    final userRole = Permissions.getUserRole(user);
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

    return helpersAsync.when(
      data: (allHelpers) {
        // Filter helpers for residents (only those assigned to their flat)
        final helpers = userRole == UserRole.resident && user?.flatNo != null
            ? allHelpers.where((h) => h.assignedFlats.contains(user!.flatNo)).toList()
            : allHelpers;
        
        final totalMen = helpers.where((h) => h.gender == 'Male').length;
        final totalWomen = helpers.where((h) => h.gender == 'Female').length;
        
        // Filter helpers based on search query
        final filteredHelpers = _searchQuery.isEmpty
            ? helpers
            : helpers.where((h) {
                final query = _searchQuery.toLowerCase();
                return h.name.toLowerCase().contains(query) ||
                    (h.phone?.toLowerCase().contains(query) ?? false) ||
                    (h.helperType?.toLowerCase().contains(query) ?? false) ||
                    (h.notes?.toLowerCase().contains(query) ?? false) ||
                    h.assignedFlats.any((flat) => flat.toLowerCase().contains(query));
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
                          Text('Helper Management', style: AppTextStyles.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Manage helpers and link them to the flats/rooms they work in',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              text: 'Add Helper',
                              icon: Icons.add,
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AddHelperScreen(),
                                  ),
                                );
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
                              Text('Helper Management', style: AppTextStyles.h1),
                              const SizedBox(height: 4),
                              Text(
                                'Manage helpers and link them to the flats/rooms they work in',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          CustomButton(
                            text: 'Add Helper',
                            icon: Icons.add,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddHelperScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                const SizedBox(height: 24),
                
                // Statistics Cards
                ResponsiveStatisticsGrid(
                  children: [
                    StatisticsCard(
                      title: 'Total Helpers',
                      value: '${helpers.length}',
                      subtitle: 'Registered helpers',
                      borderColor: AppColors.primaryPurple,
                      valueColor: AppColors.primaryPurple,
                      icon: Icons.build,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Total Men',
                      value: '$totalMen',
                      subtitle: 'Male helpers',
                      borderColor: AppColors.infoBlue,
                      valueColor: AppColors.infoBlue,
                      icon: Icons.person,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Total Women',
                      value: '$totalWomen',
                      subtitle: 'Female helpers',
                      borderColor: AppColors.warningYellow,
                      valueColor: AppColors.warningYellow,
                      icon: Icons.person_outline,
                      showTrend: true,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Search
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search helpers by name, phone, type, or notes...',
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
                
                // Helpers Table/Cards
                filteredHelpers.isEmpty
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'No helpers found',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      )
                    : ClickableTableWidget<HelperModel>(
                        columns: const [
                          'Name',
                          'Phone',
                          'Type',
                          'Gender',
                          'Assigned Flats',
                          'Notes',
                        ],
                        data: filteredHelpers,
                        buildTableCells: (context, helper, index) {
                          return [
                            DataCell(
                              Text(
                                AppFormatters.name(helper.name),
                                style: AppTextStyles.bodyMedium,
                              ),
                            ),
                            DataCell(
                              Text(
                                helper.phone ?? 'N/A',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ),
                            DataCell(
                              Text(
                                helper.helperType ?? 'N/A',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ),
                            DataCell(
                              Text(
                                helper.gender ?? 'N/A',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ),
                            DataCell(
                              Text(
                                helper.assignedFlats.join(', '),
                                style: AppTextStyles.bodyMedium,
                              ),
                            ),
                            DataCell(
                              Text(
                                helper.notes ?? '-',
                                style: AppTextStyles.bodyMedium,
                              ),
                            ),
                          ];
                        },
                        buildCardContent: (context, helper, index) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppFormatters.name(helper.name),
                                style: AppTextStyles.h4,
                              ),
                              const SizedBox(height: 16),
                              _buildCardInfoRow('Phone', helper.phone ?? 'N/A', context),
                              _buildCardInfoRow('Type', helper.helperType ?? 'N/A', context),
                              _buildCardInfoRow('Gender', helper.gender ?? 'N/A', context),
                              if (helper.assignedFlats.isNotEmpty)
                                _buildCardInfoRow('Assigned Flats', helper.assignedFlats.join(', '), context),
                              if (helper.notes != null && helper.notes!.isNotEmpty)
                                _buildCardInfoRow('Notes', helper.notes!, context),
                            ],
                          );
                        },
                        onItemTap: (helper, index) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViewHelperScreen(helper: helper),
                            ),
                          );
                        },
                        trailingBuilder: (index) {
                          final helper = filteredHelpers[index];
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 20),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditHelperScreen(helper: helper),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 20, color: AppColors.errorRed),
                                onPressed: () {
                                  ref.read(helpersNotifierProvider.notifier).deleteHelper(helper.id);
                                },
                              ),
                            ],
                          );
                        },
                        emptyMessage: 'No helpers found',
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
                        ShimmerLoading(width: 200, height: 32),
                        const SizedBox(height: 8),
                        ShimmerLoading(width: 280, height: 16),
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
                            ShimmerLoading(width: 200, height: 32),
                            const SizedBox(height: 8),
                            ShimmerLoading(width: 280, height: 16),
                          ],
                        ),
                        ShimmerLoading(width: 130, height: 56),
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
        onRetry: () => ref.invalidate(helpersNotifierProvider),
      ),
    );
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
