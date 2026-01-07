import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/statistics_card.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/responsive_statistics_grid.dart';
import '../../../../shared/widgets/clickable_table_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../core/routes/page_transitions.dart';
import '../../data/models/resident_model.dart';
import '../../providers/residents_provider.dart';
import 'create_resident_screen.dart';

class ResidentsListScreen extends ConsumerStatefulWidget {
  const ResidentsListScreen({super.key});

  @override
  ConsumerState<ResidentsListScreen> createState() => _ResidentsListScreenState();
}

class _ResidentsListScreenState extends ConsumerState<ResidentsListScreen> {
  String _searchQuery = '';
  String _selectedStatus = 'All Status';
  String _selectedType = 'All Type';

  @override
  Widget build(BuildContext context) {
    final residentsAsync = ref.watch(residentsNotifierProvider);
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

    return Container(
      color: AppColors.backgroundLight,
      child: residentsAsync.when(
        data: (residents) {
          final activeResidents = residents.where((r) => r.status == 'active').length;
          final ownerOccupied = residents.where((r) => r.residencyType == ResidentType.ownerLiving).length;
          
          // Filter residents with enhanced search
          var filteredResidents = residents;
          if (_searchQuery.isNotEmpty) {
            final query = _searchQuery.toLowerCase();
            filteredResidents = residents.where((r) {
              return r.ownerName.toLowerCase().contains(query) ||
                  r.flatNumber.toLowerCase().contains(query) ||
                  (r.email?.toLowerCase().contains(query) ?? false) ||
                  r.phoneNumber.toLowerCase().contains(query) ||
                  r.members.any((m) => 
                    m.name.toLowerCase().contains(query) ||
                    m.phoneNumber.toLowerCase().contains(query)
                  );
            }).toList();
          }
          if (_selectedStatus != 'All Status') {
            filteredResidents = filteredResidents.where((r) => r.status == _selectedStatus.toLowerCase()).toList();
          }
          if (_selectedType != 'All Type') {
            filteredResidents = filteredResidents.where((r) {
              if (_selectedType == 'Owner-Living') {
                return r.residencyType == ResidentType.ownerLiving;
              } else if (_selectedType == 'Rented') {
                return r.residencyType == ResidentType.rented;
              }
              return true;
            }).toList();
          }

          return SingleChildScrollView(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Residents', style: AppTextStyles.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Manage society residents and their information',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              text: 'Add Resident',
                              icon: Icons.add,
                              onPressed: () {
                                Navigator.pushNamed(context, AppConstants.createResidentRoute);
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
                              Text('Residents', style: AppTextStyles.h1),
                              const SizedBox(height: 4),
                              Text(
                                'Manage society residents and their information',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          CustomButton(
                            text: 'Add Resident',
                            icon: Icons.add,
                            onPressed: () {
                              Navigator.pushNamed(context, AppConstants.createResidentRoute);
                            },
                          ),
                        ],
                      ),
                const SizedBox(height: 24),
                
                // Statistics Cards - Responsive
                ResponsiveStatisticsGrid(
                  children: [
                    StatisticsCard(
                      title: 'Total Residents',
                      value: '${residents.length}',
                      subtitle: 'Registered residents',
                      borderColor: AppColors.primaryPurple,
                      valueColor: AppColors.primaryPurple,
                      icon: Icons.people,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Active',
                      value: '$activeResidents',
                      subtitle: 'Currently active',
                      borderColor: AppColors.successGreen,
                      valueColor: AppColors.successGreen,
                      icon: Icons.check_circle,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Owner Occupied',
                      value: '$ownerOccupied',
                      subtitle: 'Owner occupied',
                      borderColor: AppColors.infoBlue,
                      valueColor: AppColors.infoBlue,
                      icon: Icons.home,
                      showTrend: true,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Search and Filters - Responsive
                isMobile
                    ? Column(
                        children: [
                          TextField(
                            decoration: InputDecoration(
                              hintText: 'Search residents or flat number...',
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
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _selectedStatus,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    filled: true,
                                    fillColor: AppColors.white,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  items: ['All Status', 'Active', 'Inactive']
                                      .map((status) => DropdownMenuItem(
                                            value: status,
                                            child: Text(status),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedStatus = value!;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _selectedType,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    filled: true,
                                    fillColor: AppColors.white,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  ),
                                  items: ['All Type', 'Owner-Living', 'Rented']
                                      .map((type) => DropdownMenuItem(
                                            value: type,
                                            child: Text(type),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedType = value!;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: 'Search residents or flat number...',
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
                          ),
                          const SizedBox(width: 16),
                          DropdownButton<String>(
                            value: _selectedStatus,
                            items: ['All Status', 'Active', 'Inactive']
                                .map((status) => DropdownMenuItem(
                                      value: status,
                                      child: Text(status),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedStatus = value!;
                              });
                            },
                          ),
                          const SizedBox(width: 16),
                          DropdownButton<String>(
                            value: _selectedType,
                            items: ['All Type', 'Owner-Living', 'Rented']
                                .map((type) => DropdownMenuItem(
                                      value: type,
                                      child: Text(type),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value!;
                              });
                            },
                          ),
                        ],
                      ),
                const SizedBox(height: 24),
                
                // Residents Table/Cards - Responsive
                ClickableTableWidget<ResidentModel>(
                  columns: const [
                    'Name',
                    'Flat Number',
                    'Type',
                    'Phone',
                    'Status',
                    'Created Date',
                    'Residents',
                  ],
                  data: filteredResidents,
                  buildTableCells: (context, resident, index) {
                    return [
                      DataCell(
                        Text(
                          resident.ownerName,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          resident.flatNumber,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          resident.typeString,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          resident.phoneNumber,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: resident.status == 'active'
                                ? AppColors.successGreenLight
                                : AppColors.gray200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            resident.status,
                            style: TextStyle(
                              color: resident.status == 'active'
                                  ? AppColors.successGreen
                                  : AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          AppFormatters.dateShort(resident.createdAt),
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          '${resident.members.length} residents',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                    ];
                  },
                  buildCardContent: (context, resident, index) {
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
                                    resident.ownerName,
                                    style: AppTextStyles.h4,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Flat: ${resident.flatNumber}',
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
                                color: resident.status == 'active'
                                    ? AppColors.successGreenLight
                                    : AppColors.gray200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                resident.status,
                                style: TextStyle(
                                  color: resident.status == 'active'
                                      ? AppColors.successGreen
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildCardInfoRow('Type', resident.typeString, context),
                        _buildCardInfoRow('Phone', resident.phoneNumber, context),
                        _buildCardInfoRow('Residents', '${resident.members.length} residents', context),
                        _buildCardInfoRow('Created', AppFormatters.dateShort(resident.createdAt), context),
                      ],
                    );
                  },
                  onItemTap: (resident, index) {
                    Navigator.pushNamed(
                      context,
                      '${AppConstants.residentsRoute}/${resident.id}',
                      arguments: resident.id,
                    );
                  },
                  trailingBuilder: (index) {
                    final resident = filteredResidents[index];
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '${AppConstants.residentsRoute}/${resident.id}/edit',
                              arguments: resident.id,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: AppColors.errorRed),
                          onPressed: () {
                            _deleteResident(resident.id);
                          },
                        ),
                      ],
                    );
                  },
                  emptyMessage: 'No residents found',
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => ErrorStateWidget(
          message: _getErrorMessage(error),
          onRetry: () => ref.invalidate(residentsNotifierProvider),
        ),
      ),
    );
  }

  void _deleteResident(String id) {
    AnimatedAlertDialog.show(
      context: context,
      title: 'Delete Resident',
      content: const Text('Are you sure you want to delete this resident?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            ref.read(residentsNotifierProvider.notifier).deleteResident(id);
            Navigator.pop(context);
          },
          child: const Text('Delete', style: TextStyle(color: AppColors.errorRed)),
        ),
      ],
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
