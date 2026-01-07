import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/detail_page_template.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/constants/society_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/maintenance_payment_model.dart';
import '../../data/repositories/maintenance_payment_repository.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:intl/intl.dart';

class PaymentDetailScreen extends ConsumerStatefulWidget {
  final String paymentId;

  const PaymentDetailScreen({
    super.key,
    required this.paymentId,
  });

  @override
  ConsumerState<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends ConsumerState<PaymentDetailScreen> {
  MaintenancePaymentModel? _payment;
  bool _isLoading = true;
  String? _error;
  final MaintenancePaymentRepository _repository = MaintenancePaymentRepository();

  @override
  void initState() {
    super.initState();
    _loadPayment();
  }

  Future<void> _loadPayment() async {
    try {
      final payment = await _repository.getPaymentById(widget.paymentId);
      if (mounted) {
        setState(() {
          _payment = payment;
          _isLoading = false;
          if (payment == null) {
            _error = 'Payment not found';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  String _getMonthName(int month) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  Color _getStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return AppColors.successGreen;
      case PaymentStatus.overdue:
        return AppColors.errorRed;
      case PaymentStatus.partial:
        return AppColors.warningYellow;
      case PaymentStatus.unpaid:
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getStatusBackgroundColor(PaymentStatus status) {
    return _getStatusColor(status).withOpacity(0.1);
  }

  Color _getStatusBorderColor(PaymentStatus status) {
    return _getStatusColor(status).withOpacity(0.3);
  }

  IconData _getStatusIcon(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return Icons.check_circle;
      case PaymentStatus.overdue:
        return Icons.warning;
      case PaymentStatus.partial:
        return Icons.access_time;
      case PaymentStatus.unpaid:
      default:
        return Icons.access_time;
    }
  }

  Future<void> _downloadInvoice() async {
    if (_payment == null) return;

    try {
      final pdfFile = await PdfService.generateInvoice(
        residentName: _payment!.residentName,
        flatNumber: _payment!.flatNumber,
        amount: _payment!.amount,
        month: _getMonthName(_payment!.month),
        year: _payment!.year,
        invoiceNumber: _payment!.id,
      );

      await Share.shareXFiles([XFile(pdfFile.path)], text: 'Maintenance Invoice');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invoice downloaded successfully'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error downloading invoice: ${e.toString()}'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _downloadReceipt() async {
    if (_payment == null || _payment!.status != PaymentStatus.paid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Receipt available only for paid payments'),
          backgroundColor: AppColors.warningYellow,
        ),
      );
      return;
    }

    try {
      final pdfFile = await PdfService.generateReceipt(
        residentName: _payment!.residentName,
        flatNumber: _payment!.flatNumber,
        amount: _payment!.amount,
        paymentDate: _payment!.paidDate?.toString() ?? DateTime.now().toString(),
        receiptNumber: _payment!.receiptNumber ?? 'RCP-001',
        paymentMode: _payment!.paymentMethod ?? 'Cash',
      );

      await Share.shareXFiles([XFile(pdfFile.path)], text: 'Payment Receipt');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Receipt downloaded successfully'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error downloading receipt: ${e.toString()}'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null || _payment == null) {
      return Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: ErrorStateWidget(
          message: _getErrorMessage(_error ?? 'Payment not found'),
          onRetry: _loadPayment,
        ),
      );
    }

    final isMobile = Responsive.isMobile(context);
    final dateFormat = DateFormat('dd/MM/yyyy');

    return DetailPageTemplate(
      title: 'Payment Details',
      actions: [
        IconButton(
          icon: const Icon(Icons.download, color: AppColors.textPrimary),
          onPressed: _downloadInvoice,
          tooltip: 'Download Invoice',
        ),
        if (_payment!.status == PaymentStatus.paid)
          IconButton(
            icon: const Icon(Icons.receipt, color: AppColors.textPrimary),
            onPressed: _downloadReceipt,
            tooltip: 'Download Receipt',
          ),
      ],
      bottomActionBar: isMobile
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: 'Download Invoice',
                    icon: Icons.download,
                    onPressed: _downloadInvoice,
                  ),
                ),
                if (_payment!.status == PaymentStatus.paid) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: 'Download Receipt',
                      icon: Icons.receipt,
                      onPressed: _downloadReceipt,
                      type: ButtonType.secondary,
                    ),
                  ),
                ],
              ],
            )
          : null,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getStatusBackgroundColor(_payment!.status),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _getStatusBorderColor(_payment!.status),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getStatusIcon(_payment!.status),
                  size: 16,
                  color: _getStatusColor(_payment!.status),
                ),
                const SizedBox(width: 8),
                Text(
                  _payment!.status.name.toUpperCase(),
                  style: TextStyle(
                    color: _getStatusColor(_payment!.status),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Payment Information
          DetailSection(
            title: 'Payment Information',
            icon: Icons.payment,
            children: [
              DetailInfoRow(
                label: 'Resident Name',
                value: Text(_payment!.residentName),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Flat Number',
                value: Text(_payment!.flatNumber),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Month/Year',
                value: Text('${_getMonthName(_payment!.month)} ${_payment!.year}'),
              ),
              DetailInfoRow(
                label: 'Amount',
                value: Text(
                  AppFormatters.currency(_payment!.amount),
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.primaryPurple,
                  ),
                ),
                isHighlighted: true,
              ),
              if (_payment!.lateFee > 0)
                DetailInfoRow(
                  label: 'Late Fee',
                  value: Text(
                    AppFormatters.currency(_payment!.lateFee),
                    style: const TextStyle(color: AppColors.errorRed),
                  ),
                ),
              if (_payment!.lateFee > 0)
                DetailInfoRow(
                  label: 'Total Amount',
                  value: Text(
                    AppFormatters.currency(_payment!.amount + _payment!.lateFee),
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.primaryPurple,
                    ),
                  ),
                  isHighlighted: true,
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Dates
          DetailSection(
            title: 'Important Dates',
            icon: Icons.calendar_today,
            children: [
              DetailInfoRow(
                label: 'Due Date',
                value: Text(dateFormat.format(_payment!.dueDate)),
              ),
              if (_payment!.paidDate != null)
                DetailInfoRow(
                  label: 'Paid Date',
                  value: Text(dateFormat.format(_payment!.paidDate!)),
                ),
              DetailInfoRow(
                label: 'Created Date',
                value: Text(dateFormat.format(_payment!.createdAt)),
              ),
            ],
          ),
          if (_payment!.status == PaymentStatus.paid) ...[
            const SizedBox(height: 16),
            // Payment Details
            DetailSection(
              title: 'Payment Details',
              icon: Icons.receipt_long,
              children: [
                if (_payment!.paymentMethod != null)
                  DetailInfoRow(
                    label: 'Payment Method',
                    value: Text(_payment!.paymentMethod!),
                  ),
                if (_payment!.receiptNumber != null)
                  DetailInfoRow(
                    label: 'Receipt Number',
                    value: Text(_payment!.receiptNumber!),
                  ),
              ],
            ),
          ],
          if (_payment!.notes != null && _payment!.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            // Notes
            DetailSection(
              title: 'Notes',
              icon: Icons.note,
              children: [
                Text(
                  _payment!.notes!,
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          // Society Information
          DetailSection(
            title: 'Society Information',
            icon: Icons.business,
            children: [
              DetailInfoRow(
                label: 'Society Name',
                value: Text(SocietyConstants.societyName),
              ),
              DetailInfoRow(
                label: 'Registration Number',
                value: Text(SocietyConstants.registrationNumber),
              ),
              DetailInfoRow(
                label: 'Address',
                value: Text(SocietyConstants.address),
              ),
              DetailInfoRow(
                label: 'Phone',
                value: Text(SocietyConstants.phoneNumber),
              ),
            ],
          ),
          const SizedBox(height: 24),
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
      return 'Payment not found. It may have been deleted.';
    } else if (errorStr.length > 100) {
      return '${errorStr.substring(0, 100)}...';
    }
    return error.toString();
  }
}

