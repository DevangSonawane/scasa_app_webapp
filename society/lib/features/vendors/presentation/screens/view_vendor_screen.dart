import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/detail_page_template.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../data/models/vendor_model.dart';
import '../../../finance/data/models/vendor_invoice_model.dart';
import '../../../finance/data/repositories/vendor_invoice_repository.dart';
import '../../../finance/data/repositories/billing_history_repository.dart';
import '../../../finance/data/models/billing_history_model.dart';
import 'package:intl/intl.dart';

class ViewVendorScreen extends ConsumerStatefulWidget {
  final VendorModel vendor;

  const ViewVendorScreen({
    super.key,
    required this.vendor,
  });

  @override
  ConsumerState<ViewVendorScreen> createState() => _ViewVendorScreenState();
}

class _ViewVendorScreenState extends ConsumerState<ViewVendorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final VendorInvoiceRepository _invoiceRepository = VendorInvoiceRepository();
  final BillingHistoryRepository _billingRepository = BillingHistoryRepository();
  
  List<VendorInvoiceModel> _invoices = [];
  List<BillingHistoryModel> _billingHistory = [];
  bool _isLoadingInvoices = true;
  bool _isLoadingBilling = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadInvoiceHistory();
    _loadBillingHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String? _invoiceError;
  String? _billingError;

  Future<void> _loadInvoiceHistory() async {
    setState(() {
      _isLoadingInvoices = true;
      _invoiceError = null;
    });
    try {
      final invoices = await _invoiceRepository.getInvoicesByVendor(widget.vendor.id);
      if (mounted) {
        setState(() {
          _invoices = invoices;
          _isLoadingInvoices = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingInvoices = false;
          _invoiceError = _getErrorMessage(e);
        });
      }
    }
  }

  Future<void> _loadBillingHistory() async {
    setState(() {
      _isLoadingBilling = true;
      _billingError = null;
    });
    try {
      final billing = await _billingRepository.getPaymentsByVendor(widget.vendor.id);
      if (mounted) {
        setState(() {
          _billingHistory = billing;
          _isLoadingBilling = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingBilling = false;
          _billingError = _getErrorMessage(e);
        });
      }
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

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Vendor Details',
            style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit, color: AppColors.primaryPurple),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '${AppConstants.vendorsRoute}/${widget.vendor.id}/edit',
                  arguments: widget.vendor.id,
                );
              },
              tooltip: 'Edit',
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.primaryPurple,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primaryPurple,
            tabs: const [
              Tab(text: 'Information'),
              Tab(text: 'Invoices'),
              Tab(text: 'Billing History'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildInformationTab(),
            _buildInvoicesTab(),
            _buildBillingHistoryTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildInformationTab() {
    final isMobile = Responsive.isMobile(context);
    
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: widget.vendor.status == 'Paid'
                  ? AppColors.successGreen.withOpacity(0.1)
                  : AppColors.warningYellow.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.vendor.status == 'Paid'
                    ? AppColors.successGreen.withOpacity(0.3)
                    : AppColors.warningYellow.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.vendor.status == 'Paid' ? Icons.check_circle : Icons.warning,
                  size: 16,
                  color: widget.vendor.status == 'Paid'
                      ? AppColors.successGreen
                      : AppColors.warningYellow,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.vendor.status.toUpperCase(),
                  style: TextStyle(
                    color: widget.vendor.status == 'Paid'
                        ? AppColors.successGreen
                        : AppColors.warningYellow,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Vendor Information
          DetailSection(
            title: 'Vendor Information',
            icon: Icons.business,
            children: [
              DetailInfoRow(
                label: 'Vendor Name',
                value: Text(widget.vendor.name),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Email',
                value: Text(widget.vendor.email),
              ),
              DetailInfoRow(
                label: 'Phone Number',
                value: Text(widget.vendor.phone ?? 'N/A'),
              ),
              if (widget.vendor.workType != null)
                DetailInfoRow(
                  label: 'Work Type',
                  value: Text(widget.vendor.workType!),
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Financial Summary
          DetailSection(
            title: 'Financial Summary',
            icon: Icons.account_balance_wallet,
            children: [
              DetailInfoRow(
                label: 'Total Bill',
                value: Text(
                  AppFormatters.currency(widget.vendor.totalBill),
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.primaryPurple,
                  ),
                ),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Paid Amount',
                value: Text(
                  AppFormatters.currency(widget.vendor.paidAmount),
                  style: const TextStyle(color: AppColors.successGreen),
                ),
              ),
              DetailInfoRow(
                label: 'Outstanding',
                value: Text(
                  AppFormatters.currency(widget.vendor.outstandingBill),
                  style: TextStyle(
                    color: widget.vendor.outstandingBill > 0
                        ? AppColors.errorRed
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                isHighlighted: widget.vendor.outstandingBill > 0,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInvoicesTab() {
    final isMobile = Responsive.isMobile(context);
    final padding = EdgeInsets.all(isMobile ? 16 : 24);
    
    if (_isLoadingInvoices) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_invoiceError != null) {
      return ErrorStateWidget(
        message: _invoiceError!,
        onRetry: _loadInvoiceHistory,
      );
    }

    if (_invoices.isEmpty) {
      return Center(
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long, size: 64, color: AppColors.textTertiary),
              const SizedBox(height: 16),
              Text(
                'No invoices found',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: padding,
      itemCount: _invoices.length,
      itemBuilder: (context, index) {
        final invoice = _invoices[index];
        final dateFormat = DateFormat('dd/MM/yyyy');
        
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.borderLight),
          ),
          child: InkWell(
            onTap: () {
              // Navigate to invoice detail if needed
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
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
                              invoice.invoiceNumber,
                              style: AppTextStyles.h4,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(invoice.invoiceDate),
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
                          color: invoice.status.name == 'paid'
                              ? AppColors.successGreen.withOpacity(0.1)
                              : invoice.status.name == 'overdue'
                                  ? AppColors.errorRed.withOpacity(0.1)
                                  : AppColors.warningYellow.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          invoice.status.name.toUpperCase(),
                          style: TextStyle(
                            color: invoice.status.name == 'paid'
                                ? AppColors.successGreen
                                : invoice.status.name == 'overdue'
                                    ? AppColors.errorRed
                                    : AppColors.warningYellow,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Due Date',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dateFormat.format(invoice.dueDate),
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
                              'Amount',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppFormatters.currency(invoice.total),
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryPurple,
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
      },
    );
  }

  Widget _buildBillingHistoryTab() {
    final isMobile = Responsive.isMobile(context);
    final padding = EdgeInsets.all(isMobile ? 16 : 24);
    final dateFormat = DateFormat('dd/MM/yyyy');
    
    if (_isLoadingBilling) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_billingError != null) {
      return ErrorStateWidget(
        message: _billingError!,
        onRetry: _loadBillingHistory,
      );
    }

    if (_billingHistory.isEmpty) {
      return Center(
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.payment, size: 64, color: AppColors.textTertiary),
              const SizedBox(height: 16),
              Text(
                'No billing history found',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: padding,
      itemCount: _billingHistory.length,
      itemBuilder: (context, index) {
        final payment = _billingHistory[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.borderLight),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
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
                            'Payment #${payment.id.substring(0, 8)}',
                            style: AppTextStyles.h4,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateFormat.format(payment.paymentDate),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppFormatters.currency(payment.amountPaid),
                      style: AppTextStyles.h4.copyWith(
                        color: AppColors.successGreen,
                      ),
                    ),
                  ],
                ),
                if (payment.paymentDetails != null && payment.paymentDetails!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.note, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            payment.paymentDetails!,
                            style: AppTextStyles.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

