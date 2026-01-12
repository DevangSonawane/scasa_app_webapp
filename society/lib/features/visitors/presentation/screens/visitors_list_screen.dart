import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/clickable_table_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/visitor_model.dart';
import '../../providers/visitors_provider.dart';

class VisitorsListScreen extends ConsumerStatefulWidget {
  const VisitorsListScreen({super.key});

  @override
  ConsumerState<VisitorsListScreen> createState() => _VisitorsListScreenState();
}

class _VisitorsListScreenState extends ConsumerState<VisitorsListScreen> {
  String _searchQuery = '';
  String _selectedStatus = 'All Status';

  @override
  Widget build(BuildContext context) {
    final visitorsAsync = ref.watch(visitorsNotifierProvider);
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

    return Container(
      color: AppColors.backgroundLight,
      child: visitorsAsync.when(
        data: (visitors) {
          var filteredVisitors = visitors;
          if (_searchQuery.isNotEmpty) {
            final query = _searchQuery.toLowerCase();
            filteredVisitors = visitors.where((v) {
              return v.name.toLowerCase().contains(query) ||
                  v.visitingFlat.toLowerCase().contains(query) ||
                  v.phoneNumber.toLowerCase().contains(query);
            }).toList();
          }
          if (_selectedStatus != 'All Status') {
             filteredVisitors = filteredVisitors.where((v) => 
               v.status.toString().split('.').last == _selectedStatus.toLowerCase()
             ).toList();
          }

          return SingleChildScrollView(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Visitors', style: AppTextStyles.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Manage society visitors',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              text: 'Add Visitor',
                              icon: Icons.add,
                              onPressed: () {
                                Navigator.pushNamed(context, AppConstants.createVisitorRoute);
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
                              Text('Visitors', style: AppTextStyles.h1),
                              const SizedBox(height: 4),
                              Text(
                                'Manage society visitors',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          CustomButton(
                            text: 'Add Visitor',
                            icon: Icons.add,
                            onPressed: () {
                              Navigator.pushNamed(context, AppConstants.createVisitorRoute);
                            },
                          ),
                        ],
                      ),
                const SizedBox(height: 24),
                
                // Search and Filter
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search visitors...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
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
                    // Dropdown for Status
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedStatus,
                          items: ['All Status', 'checkedIn', 'checkedOut', 'pending']
                              .map((status) => DropdownMenuItem(
                                    value: status,
                                    child: Text(status == 'All Status' ? status : status.split('.').last),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Table
                ClickableTableWidget<VisitorModel>(
                  columns: const ['Name', 'Flat', 'Phone', 'Purpose', 'Status', 'Entry Time'],
                  data: filteredVisitors,
                  buildTableCells: (context, visitor, index) {
                    return [
                      DataCell(Text(visitor.name, style: AppTextStyles.bodyMedium)),
                      DataCell(Text(visitor.visitingFlat, style: AppTextStyles.bodyMedium)),
                      DataCell(Text(visitor.phoneNumber, style: AppTextStyles.bodyMedium)),
                      DataCell(Text(visitor.purpose, style: AppTextStyles.bodyMedium)),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: visitor.status == VisitorStatus.checkedIn
                              ? AppColors.successGreen.withOpacity(0.1)
                              : AppColors.gray200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          visitor.status.toString().split('.').last,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: visitor.status == VisitorStatus.checkedIn
                                ? AppColors.successGreen
                                : AppColors.textSecondary,
                          ),
                        ),
                      )),
                      DataCell(Text(AppFormatters.dateShort(visitor.entryTime), style: AppTextStyles.bodyMedium)),
                    ];
                  },
                  buildCardContent: (context, visitor, index) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(visitor.name, style: AppTextStyles.h3),
                        const SizedBox(height: 8),
                        Text('Flat: ${visitor.visitingFlat}', style: AppTextStyles.bodyMedium),
                        Text('Phone: ${visitor.phoneNumber}', style: AppTextStyles.bodyMedium),
                        Text('Purpose: ${visitor.purpose}', style: AppTextStyles.bodyMedium),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: visitor.status == VisitorStatus.checkedIn
                                ? AppColors.successGreen.withOpacity(0.1)
                                : AppColors.gray200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            visitor.status.toString().split('.').last,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: visitor.status == VisitorStatus.checkedIn
                                  ? AppColors.successGreen
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  onItemTap: (visitor, index) {
                    Navigator.pushNamed(
                      context,
                      '${AppConstants.visitorsRoute}/${visitor.id}/edit',
                      arguments: visitor,
                    );
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => ErrorStateWidget(
          message: error.toString(),
          onRetry: () => ref.refresh(visitorsNotifierProvider),
        ),
      ),
    );
  }
}
