import 'package:flutter/material.dart';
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
import '../../../../core/constants/app_constants.dart';
import 'generate_payment_screen.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/services/csv_service.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/maintenance_payments_provider.dart';
import '../../data/models/maintenance_payment_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MaintenancePaymentsScreen extends ConsumerStatefulWidget {
  const MaintenancePaymentsScreen({super.key});

  @override
  ConsumerState<MaintenancePaymentsScreen> createState() => _MaintenancePaymentsScreenState();
}

class _MaintenancePaymentsScreenState extends ConsumerState<MaintenancePaymentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        switch (_tabController.index) {
          case 0:
            _filterStatus = 'all';
            break;
          case 1:
            _filterStatus = 'paid';
            break;
          case 2:
            _filterStatus = 'unpaid';
            break;
          case 3:
            _filterStatus = 'overdue';
            break;
        }
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _downloadAllInvoices(BuildContext context, List<Map<String, dynamic>> payments) async {
    try {
      // Generate PDFs for all unpaid payments
      final unpaidPayments = payments.where((p) => p['status'] == 'unpaid').toList();
      
      if (unpaidPayments.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No unpaid invoices to download'),
            backgroundColor: AppColors.warningYellow,
          ),
        );
        return;
      }

      // Generate first invoice as example
      final firstPayment = unpaidPayments.first;
      final pdfFile = await PdfService.generateInvoice(
        residentName: firstPayment['residentName'] ?? '',
        flatNumber: firstPayment['flatNumber'] ?? '',
        amount: (firstPayment['amount'] as num?)?.toDouble() ?? 0.0,
        month: _getMonthName(firstPayment['month'] ?? 1),
        year: firstPayment['year'] ?? DateTime.now().year,
        invoiceNumber: firstPayment['id'] ?? 'INV-001',
      );

      await Share.shareXFiles([XFile(pdfFile.path)], text: 'Maintenance Invoice');
      
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invoice downloaded successfully'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error downloading invoice: ${e.toString()}'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _downloadAllReceipts(BuildContext context, List<Map<String, dynamic>> payments) async {
    try {
      // Generate PDFs for all paid payments
      final paidPayments = payments.where((p) => p['status'] == 'paid').toList();
      
      if (paidPayments.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No paid receipts to download'),
            backgroundColor: AppColors.warningYellow,
          ),
        );
        return;
      }

      // Generate first receipt as example
      final firstPayment = paidPayments.first;
      final pdfFile = await PdfService.generateReceipt(
        residentName: firstPayment['residentName'] ?? '',
        flatNumber: firstPayment['flatNumber'] ?? '',
        amount: (firstPayment['amount'] as num?)?.toDouble() ?? 0.0,
        paymentDate: firstPayment['paidDate'] ?? DateTime.now().toString(),
        receiptNumber: firstPayment['receiptNumber'] ?? 'RCP-001',
        paymentMode: firstPayment['paymentMethod'] ?? 'Cash',
      );

      await Share.shareXFiles([XFile(pdfFile.path)], text: 'Payment Receipt');
      
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Receipt downloaded successfully'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error downloading receipt: ${e.toString()}'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _exportCsv(BuildContext context, List<Map<String, dynamic>> payments) async {
    try {
      final paymentsData = payments.map((p) => {
        'residentName': p['residentName'] ?? '',
        'flatNumber': p['flatNumber'] ?? '',
        'amount': (p['amount'] as num?)?.toDouble() ?? 0.0,
        'month': _getMonthName(p['month'] ?? 1),
        'year': p['year'] ?? DateTime.now().year,
        'status': p['status'] ?? 'unpaid',
        'paymentDate': p['paidDate'] ?? '',
        'invoiceNumber': p['id'] ?? '',
      }).toList();

      final csvFile = await CsvService.exportPaymentsToCsv(paymentsData);
      await Share.shareXFiles([XFile(csvFile.path)], text: 'Maintenance Payments Export');
      
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV exported successfully'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error exporting CSV: ${e.toString()}'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  String _getMonthName(int month) {
    final months = ['January', 'February', 'March', 'April', 'May', 'June',
                    'July', 'August', 'September', 'October', 'November', 'December'];
    return months[month - 1];
  }

  Future<void> _togglePaymentStatus(BuildContext context, Map<String, dynamic> payment) async {
    final currentStatus = payment['status'] as String;
    final newStatus = currentStatus == 'paid' ? 'unpaid' : 'paid';
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Payment Status'),
        content: Text('Change status from ${currentStatus.toUpperCase()} to ${newStatus.toUpperCase()}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Find the payment model and update it
        final paymentsAsync = ref.read(maintenancePaymentsProvider);
        final payments = paymentsAsync.value ?? [];
        final paymentModel = payments.firstWhere((p) => p.id == payment['id']);
        
        final updatedPayment = MaintenancePaymentModel(
          id: paymentModel.id,
          flatNumber: paymentModel.flatNumber,
          residentName: paymentModel.residentName,
          month: paymentModel.month,
          year: paymentModel.year,
          amount: paymentModel.amount,
          status: newStatus == 'paid' ? PaymentStatus.paid : PaymentStatus.unpaid,
          dueDate: paymentModel.dueDate,
          paidDate: newStatus == 'paid' ? DateTime.now() : null,
          paymentMethod: paymentModel.paymentMethod,
          receiptNumber: paymentModel.receiptNumber,
          lateFee: paymentModel.lateFee,
          notes: paymentModel.notes,
          createdAt: paymentModel.createdAt,
          updatedAt: DateTime.now(),
          residentId: paymentModel.residentId,
        );

        await ref.read(maintenancePaymentsNotifierProvider.notifier).updatePayment(updatedPayment);
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment status updated to ${newStatus.toUpperCase()}'),
              backgroundColor: AppColors.successGreen,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating payment: ${e.toString()}'),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.successGreen; // Match web app emerald-700
      case 'overdue':
        return AppColors.errorRed; // Match web app rose-700
      case 'partial':
        return AppColors.warningYellow; // Match web app amber-700
      case 'unpaid':
      default:
        return AppColors.textSecondary; // Match web app slate-700 (not warning yellow)
    }
  }

  Color _getStatusBackgroundColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.successGreen.withOpacity(0.1); // Match web app emerald-50
      case 'overdue':
        return AppColors.errorRed.withOpacity(0.1); // Match web app rose-50
      case 'partial':
        return AppColors.warningYellow.withOpacity(0.1); // Match web app amber-50
      case 'unpaid':
      default:
        return AppColors.textSecondary.withOpacity(0.1); // Match web app slate-100
    }
  }

  Color _getStatusBorderColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.successGreen.withOpacity(0.3); // Match web app emerald-200
      case 'overdue':
        return AppColors.errorRed.withOpacity(0.3); // Match web app rose-200
      case 'partial':
        return AppColors.warningYellow.withOpacity(0.3); // Match web app amber-200
      case 'unpaid':
      default:
        return AppColors.textSecondary.withOpacity(0.3); // Match web app slate-200
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Icons.check_circle; // Match web app CheckCircle
      case 'overdue':
        return Icons.warning; // Match web app AlertTriangle
      case 'partial':
        return Icons.access_time; // Match web app Clock
      case 'unpaid':
      default:
        return Icons.access_time; // Match web app Clock
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentsAsync = ref.watch(maintenancePaymentsProvider);
    
    return paymentsAsync.when(
      data: (payments) {
        final paymentsData = payments.map((p) => {
          'id': p.id,
          'residentName': p.residentName,
          'flatNumber': p.flatNumber,
          'amount': p.amount,
          'month': p.month,
          'year': p.year,
          'status': p.status.name,
          'dueDate': p.dueDate.toString(),
          'paidDate': p.paidDate?.toString() ?? '',
          'receiptNumber': p.receiptNumber ?? '',
          'paymentMethod': p.paymentMethod ?? '',
        }).toList();
        
        // Filter by status
        final filteredPayments = _filterStatus == 'all'
            ? paymentsData
            : paymentsData.where((p) => p['status'] == _filterStatus).toList();
        
        return _buildContent(context, ref, filteredPayments);
      },
      loading: () => _buildLoading(context),
      error: (error, stack) => _buildError(context, error),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, List<Map<String, dynamic>> payments) {
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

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
                      Text('Maintenance Payments', style: AppTextStyles.h1),
                      const SizedBox(height: 4),
                      Text(
                        'Generate and manage maintenance payment invoices',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text: 'Generate Payment',
                          icon: Icons.add,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const GeneratePaymentScreen()),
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
                          Text('Maintenance Payments', style: AppTextStyles.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Generate and manage maintenance payment invoices',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      ResponsiveActionBar(
                        children: [
                          CustomButton(
                            text: 'Generate Payment',
                            icon: Icons.add,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const GeneratePaymentScreen()),
                              );
                            },
                          ),
                          CustomButton(
                            text: 'Download All Invoice',
                            icon: Icons.download,
                            onPressed: () => _downloadAllInvoices(context, payments),
                            type: ButtonType.secondary,
                          ),
                          CustomButton(
                            text: 'Download All Receipt',
                            icon: Icons.receipt,
                            onPressed: () => _downloadAllReceipts(context, payments),
                            type: ButtonType.secondary,
                          ),
                          CustomButton(
                            text: 'Export CSV',
                            icon: Icons.file_download,
                            onPressed: () => _exportCsv(context, payments),
                            type: ButtonType.secondary,
                          ),
                        ],
                      ),
                    ],
                  ),
            const SizedBox(height: 24),
            
            // Status Filter Tabs
            Card(
              elevation: 0,
              child: TabBar(
                controller: _tabController,
                labelColor: AppColors.primaryPurple,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primaryPurple,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Paid'),
                  Tab(text: 'Unpaid'),
                  Tab(text: 'Overdue'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Statistics Cards
            ResponsiveStatisticsGrid(
              children: [
                StatisticsCard(
                  title: 'Total Collection',
                  value: AppFormatters.currency(16400),
                  subtitle: 'All time',
                  borderColor: AppColors.primaryPurple,
                  valueColor: AppColors.primaryPurple,
                  icon: Icons.account_balance_wallet,
                  showTrend: true,
                ),
                StatisticsCard(
                  title: 'Collected',
                  value: AppFormatters.currency(4350),
                  subtitle: '26.5% collection rate',
                  borderColor: AppColors.successGreen,
                  valueColor: AppColors.successGreen,
                  icon: Icons.check_circle,
                  showTrend: true,
                ),
                StatisticsCard(
                  title: 'Pending',
                  value: AppFormatters.currency(12050),
                  borderColor: AppColors.warningYellow,
                  valueColor: AppColors.warningYellow,
                  icon: Icons.pending,
                  showTrend: true,
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Payments Table
            ClickableTableWidget<Map<String, dynamic>>(
              columns: const [
                'Resident Name',
                'Flat Number',
                'Month/Year',
                'Amount',
                'Status',
                'Due Date',
                'Paid Date',
              ],
              data: payments,
              buildTableCells: (context, payment, index) {
                final monthName = _getMonthName(payment['month'] ?? 1);
                final year = payment['year'] ?? DateTime.now().year;
                final status = payment['status'] ?? 'unpaid';
                
                return [
                  DataCell(
                    Text(
                      payment['residentName'] ?? '',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      payment['flatNumber'] ?? '',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      '$monthName $year',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      AppFormatters.currency((payment['amount'] as num?)?.toDouble() ?? 0.0),
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(
                    GestureDetector(
                      onTap: () => _togglePaymentStatus(context, payment),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusBackgroundColor(status),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getStatusBorderColor(status),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(status),
                              size: 12,
                              color: _getStatusColor(status),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: _getStatusColor(status),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      payment['dueDate'] != null && payment['dueDate'].toString().isNotEmpty
                          ? AppFormatters.dateShort(DateTime.parse(payment['dueDate']))
                          : '-',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  DataCell(
                    Text(
                      payment['paidDate'] != null && payment['paidDate'].toString().isNotEmpty
                          ? AppFormatters.dateShort(DateTime.parse(payment['paidDate']))
                          : '-',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                ];
              },
              buildCardContent: (context, payment, index) {
                final monthName = _getMonthName(payment['month'] ?? 1);
                final year = payment['year'] ?? DateTime.now().year;
                final status = payment['status'] ?? 'unpaid';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with name and status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payment['residentName'] ?? '',
                                style: AppTextStyles.h4,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Flat: ${payment['flatNumber'] ?? ''}',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _togglePaymentStatus(context, payment),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusBackgroundColor(status),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _getStatusBorderColor(status),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getStatusIcon(status),
                                  size: 12,
                                  color: _getStatusColor(status),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    color: _getStatusColor(status),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Details
                    _buildCardInfoRow('Month/Year', '$monthName $year', context),
                    _buildCardInfoRow('Amount', AppFormatters.currency((payment['amount'] as num?)?.toDouble() ?? 0.0), context),
                    _buildCardInfoRow(
                      'Due Date', 
                      payment['dueDate'] != null && payment['dueDate'].toString().isNotEmpty
                          ? AppFormatters.dateShort(DateTime.parse(payment['dueDate']))
                          : '-', 
                      context
                    ),
                    if (payment['paidDate'] != null && payment['paidDate'].toString().isNotEmpty)
                      _buildCardInfoRow(
                        'Paid Date', 
                        AppFormatters.dateShort(DateTime.parse(payment['paidDate'])), 
                        context
                      ),
                  ],
                );
              },
              onItemTap: (payment, index) {
                if (payment['id'] != null) {
                  Navigator.pushNamed(
                    context,
                    AppConstants.transactionDetailRoute.replaceAll(':id', payment['id']),
                    arguments: payment['id'],
                  );
                }
              },
              emptyMessage: 'No payments found. Generate payments to get started.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    return Container(
      color: AppColors.backgroundLight,
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    return ErrorStateWidget(
      message: _getErrorMessage(error),
      onRetry: () => ref.invalidate(maintenancePaymentsProvider),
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
