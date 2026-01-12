import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../core/utils/responsive.dart';
import '../../../residents/providers/residents_provider.dart';
import '../../providers/maintenance_payments_provider.dart';
import '../../data/models/maintenance_payment_model.dart';
import 'package:uuid/uuid.dart';

class GeneratePaymentScreen extends ConsumerStatefulWidget {
  const GeneratePaymentScreen({super.key});

  @override
  ConsumerState<GeneratePaymentScreen> createState() => _GeneratePaymentScreenState();
}

class _GeneratePaymentScreenState extends ConsumerState<GeneratePaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String? _selectedResidentId;
  String? _selectedResidentName;
  String? _selectedFlatNumber;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedResidentId == null) {
      CustomSnackbar.show(context, message: 'Please select a resident', type: SnackbarType.error);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final payment = MaintenancePaymentModel(
        id: const Uuid().v4(),
        residentId: _selectedResidentId!,
        residentName: _selectedResidentName!,
        flatNumber: _selectedFlatNumber!,
        amount: double.parse(_amountController.text),
        month: _selectedMonth,
        year: _selectedYear,
        status: PaymentStatus.unpaid,
        dueDate: DateTime(_selectedYear, _selectedMonth + 1, 5), // Due on 5th of next month
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        notes: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      );

      await ref.read(maintenancePaymentsNotifierProvider.notifier).createPayment(payment);

      if (mounted) {
        CustomSnackbar.show(context, message: 'Payment request generated successfully', type: SnackbarType.success);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        CustomSnackbar.show(context, message: e.toString(), type: SnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final residentsAsync = ref.watch(residentsProvider);
    final padding = Responsive.getScreenPadding(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Generate Payment Request', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: padding,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resident Dropdown
              residentsAsync.when(
                data: (residents) {
                  return DropdownButtonFormField<String>(
                    value: _selectedResidentId,
                    decoration: const InputDecoration(
                      labelText: 'Select Resident',
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Choose a resident'),
                    items: residents.map((r) => DropdownMenuItem<String>(
                      value: r.id,
                      child: Text('${r.flatNumber} - ${r.ownerName}'),
                    )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedResidentId = value;
                        if (value != null) {
                          final resident = residents.firstWhere((r) => r.id == value);
                          _selectedResidentName = resident.ownerName;
                          _selectedFlatNumber = resident.flatNumber;
                        }
                      });
                    },
                    validator: (value) => value == null ? 'Required' : null,
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text('Error loading residents: $error'),
              ),
              const SizedBox(height: 24),

              // Month & Year
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedMonth,
                      decoration: const InputDecoration(
                        labelText: 'Month',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(12, (index) => index + 1).map((m) => DropdownMenuItem<int>(
                        value: m,
                        child: Text(_getMonthName(m)),
                      )).toList(),
                      onChanged: (value) => setState(() => _selectedMonth = value!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedYear,
                      decoration: const InputDecoration(
                        labelText: 'Year',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(5, (index) => DateTime.now().year - 1 + index).map((y) => DropdownMenuItem<int>(
                        value: y,
                        child: Text(y.toString()),
                      )).toList(),
                      onChanged: (value) => setState(() => _selectedYear = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Amount
              CustomTextField(
                label: 'Amount',
                controller: _amountController,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  if (double.tryParse(value) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Description
              CustomTextField(
                label: 'Description (Optional)',
                controller: _descriptionController,
                hint: 'Maintenance charges for ${_getMonthName(_selectedMonth)}',
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              CustomButton(
                text: 'Generate Request',
                onPressed: _isLoading ? null : _submit,
                isLoading: _isLoading,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}
