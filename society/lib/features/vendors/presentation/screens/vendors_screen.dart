import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/statistics_card.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/responsive_statistics_grid.dart';
import '../../../../shared/widgets/responsive_action_bar.dart';
import '../../../../shared/widgets/clickable_table_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../core/utils/formatters.dart';
import '../../providers/vendors_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../widgets/vendor_payment_dialog.dart';
import '../../data/models/vendor_model.dart';

class VendorsScreen extends ConsumerStatefulWidget {
  const VendorsScreen({super.key});

  @override
  ConsumerState<VendorsScreen> createState() => _VendorsScreenState();
}

class _VendorsScreenState extends ConsumerState<VendorsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final vendorsAsync = ref.watch(vendorsNotifierProvider);
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

    return vendorsAsync.when(
      data: (vendors) {
        final totalBill = vendors.fold<double>(0, (sum, v) => sum + v.totalBill);
        final totalPaid = vendors.fold<double>(0, (sum, v) => sum + v.paidAmount);
        
        // Filter vendors based on search query
        final filteredVendors = _searchQuery.isEmpty
            ? vendors
            : vendors.where((v) {
                final query = _searchQuery.toLowerCase();
                return v.name.toLowerCase().contains(query) ||
                    v.email.toLowerCase().contains(query) ||
                    (v.phone?.toLowerCase().contains(query) ?? false) ||
                    (v.workType?.toLowerCase().contains(query) ?? false);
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
                          Text('Vendor Management', style: AppTextStyles.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Manage vendors, invoices, and track payments',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: CustomButton(
                                  text: 'Add Vendor',
                                  icon: Icons.add,
                                  onPressed: () {
                                    Navigator.pushNamed(context, AppConstants.createVendorRoute);
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: CustomButton(
                                  text: 'Create Invoice',
                                  icon: Icons.receipt,
                                  onPressed: () {
                                    if (vendors.isNotEmpty) {
                                      Navigator.pushNamed(
                                        context,
                                        '${AppConstants.vendorsRoute}/${vendors.first.id}/create-invoice',
                                        arguments: vendors.first.id,
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('No vendors available'),
                                          backgroundColor: AppColors.warningYellow,
                                        ),
                                      );
                                    }
                                  },
                                  type: ButtonType.secondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Vendor Management', style: AppTextStyles.h1),
                              const SizedBox(height: 4),
                              Text(
                                'Manage vendors, invoices, and track payments',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          ResponsiveActionBar(
                            children: [
                              CustomButton(
                                text: 'Create Invoice',
                                icon: Icons.receipt,
                                onPressed: () {
                                  // Show vendor selection dialog or use first vendor
                                  if (vendors.isNotEmpty) {
                                    Navigator.pushNamed(
                                      context,
                                      '${AppConstants.vendorsRoute}/${vendors.first.id}/create-invoice',
                                      arguments: vendors.first.id,
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('No vendors available'),
                                        backgroundColor: AppColors.warningYellow,
                                      ),
                                    );
                                  }
                                },
                                type: ButtonType.secondary,
                              ),
                              CustomButton(
                                text: 'Add Vendor',
                                icon: Icons.add,
                                onPressed: () {
                                  Navigator.pushNamed(context, AppConstants.createVendorRoute);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                const SizedBox(height: 24),
                
                // Statistics Cards
                ResponsiveStatisticsGrid(
                  children: [
                    StatisticsCard(
                      title: 'Total Vendors',
                      value: '${vendors.length}',
                      subtitle: 'Registered vendors',
                      borderColor: AppColors.primaryPurple,
                      valueColor: AppColors.primaryPurple,
                      icon: Icons.business,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Total Bill',
                      value: AppFormatters.currency(totalBill),
                      subtitle: 'All time',
                      borderColor: AppColors.infoBlue,
                      valueColor: AppColors.infoBlue,
                      icon: Icons.attach_money,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'Paid',
                      value: AppFormatters.currency(totalPaid),
                      subtitle: 'Amount paid',
                      borderColor: AppColors.successGreen,
                      valueColor: AppColors.successGreen,
                      icon: Icons.check_circle,
                      showTrend: true,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Search
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search vendors by name, email, phone, or work details...',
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
                
                // Vendors Table/Cards
                ClickableTableWidget<VendorModel>(
                  columns: const [
                    'Name',
                    'Email',
                    'Phone',
                    'Work Type',
                    'Total Bill',
                    'Paid',
                    'Pending',
                    'Status',
                  ],
                  data: filteredVendors,
                  buildTableCells: (context, vendor, index) {
                    return [
                      DataCell(
                        Text(
                          vendor.name,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          vendor.email,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          vendor.phone ?? 'N/A',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          vendor.workType ?? 'N/A',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          AppFormatters.currency(vendor.totalBill),
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          AppFormatters.currency(vendor.paidAmount),
                          style: AppTextStyles.bodyMedium,
                        ),
                      ),
                      DataCell(
                        Text(
                          AppFormatters.currency(vendor.outstandingBill),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: vendor.outstandingBill > 0
                                ? AppColors.errorRed
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: vendor.status == 'Paid'
                                ? AppColors.successGreenLight
                                : AppColors.warningYellowLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            vendor.status,
                            style: TextStyle(
                              color: vendor.status == 'Paid'
                                  ? AppColors.successGreen
                                  : AppColors.warningYellow,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ];
                  },
                  buildCardContent: (context, vendor, index) {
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
                                    vendor.name,
                                    style: AppTextStyles.h4,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    vendor.email,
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
                                color: vendor.status == 'Paid'
                                    ? AppColors.successGreenLight
                                    : AppColors.warningYellowLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                vendor.status,
                                style: TextStyle(
                                  color: vendor.status == 'Paid'
                                      ? AppColors.successGreen
                                      : AppColors.warningYellow,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Bill',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppFormatters.currency(vendor.totalBill),
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Paid',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppFormatters.currency(vendor.paidAmount),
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
                                    'Pending',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    AppFormatters.currency(vendor.outstandingBill),
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: vendor.outstandingBill > 0
                                          ? AppColors.errorRed
                                          : AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (vendor.phone != null) ...[
                          const SizedBox(height: 12),
                          _buildCardInfoRow('Phone', vendor.phone!, context),
                        ],
                        if (vendor.workType != null) ...[
                          const SizedBox(height: 8),
                          _buildCardInfoRow('Work Type', vendor.workType!, context),
                        ],
                      ],
                    );
                  },
                  onItemTap: (vendor, index) {
                    Navigator.pushNamed(
                      context,
                      '${AppConstants.vendorsRoute}/${vendor.id}',
                      arguments: vendor.id,
                    );
                  },
                  trailingBuilder: (index) {
                    final vendor = filteredVendors[index];
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (vendor.outstandingBill > 0)
                          Tooltip(
                            message: 'Record Payment',
                            child: IconButton(
                              icon: const Icon(Icons.payment, size: 20, color: AppColors.successGreen),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => VendorPaymentDialog(vendor: vendor),
                                );
                              },
                            ),
                          ),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '${AppConstants.vendorsRoute}/${vendor.id}/edit',
                              arguments: vendor.id,
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: AppColors.errorRed),
                          onPressed: () {
                            ref.read(vendorsNotifierProvider.notifier).deleteVendor(vendor.id);
                          },
                        ),
                      ],
                    );
                  },
                  emptyMessage: 'No vendors found',
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Container(
        color: AppColors.backgroundLight,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => ErrorStateWidget(
        message: _getErrorMessage(error),
        onRetry: () => ref.invalidate(vendorsNotifierProvider),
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
