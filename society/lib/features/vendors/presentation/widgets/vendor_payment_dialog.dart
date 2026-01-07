import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/vendor_model.dart';
import '../../providers/vendors_provider.dart';
import '../../../finance/data/repositories/billing_history_repository.dart';
import '../../../finance/data/models/billing_history_model.dart';
import '../../data/repositories/vendor_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class VendorPaymentDialog extends ConsumerStatefulWidget {
  final VendorModel vendor;

  const VendorPaymentDialog({
    super.key,
    required this.vendor,
  });

  @override
  ConsumerState<VendorPaymentDialog> createState() => _VendorPaymentDialogState();
}

class _VendorPaymentDialogState extends ConsumerState<VendorPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _paymentMethodController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _paymentDate = DateTime.now();
  bool _isLoading = false;
  final _uuid = const Uuid();
  final VendorRepository _vendorRepository = VendorRepository();
  final BillingHistoryRepository _billingHistoryRepository = BillingHistoryRepository();

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.vendor.outstandingBill.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _paymentMethodController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectPaymentDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _paymentDate) {
      setState(() {
        _paymentDate = picked;
      });
    }
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amountPaid = double.tryParse(_amountController.text.trim());
    if (amountPaid == null || amountPaid <= 0) {
      CustomSnackbar.show(
        context,
        message: 'Please enter a valid amount',
        type: SnackbarType.error,
      );
      return;
    }

    if (amountPaid > widget.vendor.outstandingBill) {
      CustomSnackbar.show(
        context,
        message: 'Amount cannot exceed outstanding bill',
        type: SnackbarType.error,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Update vendor totals
      final newPaidBill = widget.vendor.paidBill + amountPaid;
      final newOutstandingBill = widget.vendor.outstandingBill - amountPaid;
      
      final updatedVendor = widget.vendor.copyWith(
        paidBill: newPaidBill,
        outstandingBill: newOutstandingBill,
      );

      await _vendorRepository.updateVendor(updatedVendor);

      // Create billing history entry
      final billingHistory = BillingHistoryModel(
        id: _uuid.v4(),
        vendorId: widget.vendor.id,
        amountPaid: amountPaid,
        paymentDate: _paymentDate,
        paymentMode: _paymentMethodController.text.trim().isNotEmpty
            ? _paymentMethodController.text.trim()
            : 'Cash',
        paymentDetails: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        paymentTimestamp: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await _billingHistoryRepository.recordPayment(billingHistory);

      // Refresh vendors list
      ref.invalidate(vendorsNotifierProvider);

      if (!mounted) return;

      Navigator.pop(context);
      CustomSnackbar.show(
        context,
        message: 'Payment recorded successfully',
        type: SnackbarType.success,
      );
    } catch (e) {
      if (!mounted) return;

      CustomSnackbar.show(
        context,
        message: 'Failed to record payment: ${e.toString()}',
        type: SnackbarType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8), // Match web app
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Record Payment',
                  style: AppTextStyles.h2,
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the payment details for the vendor',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Vendor Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vendor Name',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.vendor.name,
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Outstanding Bill',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.currency(widget.vendor.outstandingBill),
                                style: AppTextStyles.h3.copyWith(
                                  color: AppColors.errorRed,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Total Bill',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.currency(widget.vendor.totalBill),
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Amount Paid
                CustomTextField(
                  label: 'Amount Paid (₹) *',
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Amount is required';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null || amount <= 0) {
                      return 'Please enter a valid amount';
                    }
                    if (amount > widget.vendor.outstandingBill) {
                      return 'Amount cannot exceed outstanding bill';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Payment Date
                GestureDetector(
                  onTap: () => _selectPaymentDate(context),
                  child: CustomTextField(
                    label: 'Payment Date *',
                    controller: TextEditingController(
                      text: DateFormat('dd/MM/yyyy').format(_paymentDate),
                    ),
                    enabled: false,
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Payment Method
                CustomTextField(
                  label: 'Payment Method',
                  controller: _paymentMethodController,
                  hint: 'Cash, Cheque, Bank Transfer, etc.',
                ),
                const SizedBox(height: 16),
                
                // Notes
                CustomTextField(
                  label: 'Notes (Optional)',
                  controller: _notesController,
                  hint: 'Additional payment notes',
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                
                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CustomButton(
                      text: 'Cancel',
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      type: ButtonType.secondary,
                      fullWidth: false,
                    ),
                    const SizedBox(width: 12),
                    CustomButton(
                      text: 'Record Payment',
                      icon: Icons.check,
                      onPressed: _isLoading ? null : _submitPayment,
                      isLoading: _isLoading,
                      fullWidth: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

