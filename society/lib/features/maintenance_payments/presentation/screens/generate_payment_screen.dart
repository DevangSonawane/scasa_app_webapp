import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/society_constants.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/animations/fade_slide_widget.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../providers/maintenance_payments_provider.dart';
import '../../../../features/residents/providers/residents_provider.dart';
import '../widgets/invoice_charges_editor.dart';
import '../widgets/preview_invoice_dialog.dart';
import '../../data/models/invoice_charge_model.dart';
import 'package:intl/intl.dart';

class GeneratePaymentScreen extends ConsumerStatefulWidget {
  const GeneratePaymentScreen({super.key});

  @override
  ConsumerState<GeneratePaymentScreen> createState() => _GeneratePaymentScreenState();
}

class _GeneratePaymentScreenState extends ConsumerState<GeneratePaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedMonth;
  int? _selectedYear;
  bool _isLoading = false;
  
  // Invoice charges
  late List<InvoiceCharge> _charges;
  double _totalAmount = 0.0;
  double? _customTotal;

  @override
  void initState() {
    super.initState();
    _charges = SocietyConstants.defaultMaintenanceCharges
        .asMap()
        .entries
        .map((entry) => InvoiceCharge(
              id: entry.key.toString(),
              label: entry.value['label'] as String,
              amount: (entry.value['amount'] as num).toDouble(),
            ))
        .toList();
    _calculateTotal();
  }

  void _calculateTotal() {
    _totalAmount = _charges.fold<double>(0.0, (sum, charge) => sum + charge.amount);
    if (_customTotal != null) {
      _totalAmount = _customTotal!;
    }
  }

  void _onChargesChanged(List<InvoiceCharge> charges) {
    if (!mounted) return;
    setState(() {
      _charges = charges;
    });
    _calculateTotal();
  }

  void _onTotalChanged(double total) {
    if (!mounted) return;
    setState(() {
      _totalAmount = total;
      _customTotal = total != _charges.fold<double>(0.0, (sum, charge) => sum + charge.amount) ? total : null;
    });
  }

  Future<void> _showPreviewDialog() async {
    if (_selectedMonth == null || _selectedYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select month and year'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final residentsAsync = ref.read(residentsProvider);
    
    // Handle error state
    if (residentsAsync.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading residents: ${residentsAsync.error}'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Retry',
            textColor: AppColors.white,
            onPressed: () {
              ref.invalidate(residentsProvider);
            },
          ),
        ),
      );
      return;
    }
    
    // Handle loading state
    if (residentsAsync.isLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Loading residents... Please wait.'),
          backgroundColor: AppColors.primaryPurple,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    final residents = residentsAsync.value ?? [];

    if (residents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No residents found. Please add residents first.'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => PreviewInvoiceDialog(
        month: _selectedMonth!,
        year: _selectedYear!,
        charges: _charges.where((c) => c.label.isNotEmpty).toList(),
        totalAmount: _totalAmount,
        residentCount: residents.length,
      ),
    );

    if (confirmed == true) {
      _generatePayments();
    }
  }

  Future<void> _generatePayments() async {
    if (_selectedMonth == null || _selectedYear == null) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final residentsAsync = ref.read(residentsProvider);
      
      // Handle error state
      if (residentsAsync.hasError) {
        throw Exception('Error loading residents: ${residentsAsync.error}');
      }
      
      // Handle loading state
      if (residentsAsync.isLoading) {
        throw Exception('Residents are still loading. Please wait.');
      }
      
      final residents = residentsAsync.value ?? [];
      
      if (residents.isEmpty) {
        throw Exception('No residents found. Please add residents first.');
      }
      
      final residentsData = residents.map((r) => {
        'id': r.id,
        'ownerName': r.ownerName,
        'flatNumber': r.flatNumber,
      }).toList();
      
      await ref.read(maintenancePaymentsNotifierProvider.notifier).generatePaymentsForMonth(
        month: _selectedMonth!,
        year: _selectedYear!,
        amount: _totalAmount,
        residents: residentsData,
      );
      
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Generated ${residents.length} payment invoices for ${DateFormat('MMMM yyyy').format(DateTime(_selectedYear!, _selectedMonth!))}'),
          backgroundColor: AppColors.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating payments: ${e.toString()}'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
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
    final now = DateTime.now();
    final currentYear = now.year;
    final residentsAsync = ref.watch(residentsProvider);
    
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Generate Payments',
          style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
        ),
      ),
      body: residentsAsync.when(
        data: (_) => _buildForm(context, currentYear),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorState(context, error),
      ),
    );
  }
  
  Widget _buildForm(BuildContext context, int currentYear) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final padding = isMobile 
        ? const EdgeInsets.all(AppConstants.paddingMedium)
        : const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingLarge,
            vertical: AppConstants.paddingMedium,
          );
    
    return SingleChildScrollView(
      padding: padding,
      child: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 800,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              FadeSlideWidget(
                delay: const Duration(milliseconds: 100),
                child: CustomButton(
                  text: 'Back to Maintenance Payments',
                  icon: Icons.arrow_back,
                  onPressed: () => Navigator.pop(context),
                  type: ButtonType.secondary,
                ),
              ),
              const SizedBox(height: 24),
              
              FadeSlideWidget(
                delay: const Duration(milliseconds: 200),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: AppColors.borderLight),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.payment,
                              color: AppColors.primaryPurple,
                              size: isMobile ? 20 : 24,
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                'Payment Generation',
                                style: AppTextStyles.h3.copyWith(
                                  fontSize: isMobile ? 18 : null,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        
                        // Month and Year Selection - Responsive
                        isMobile
                            ? Column(
                                children: [
                                  DropdownButtonFormField<int>(
                                    value: _selectedMonth,
                                    decoration: InputDecoration(
                                      labelText: 'Month *',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      filled: true,
                                      fillColor: AppColors.white,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    items: List.generate(12, (index) {
                                      final month = index + 1;
                                      return DropdownMenuItem(
                                        value: month,
                                        child: Text(
                                          DateFormat('MMMM').format(DateTime(2000, month)),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedMonth = value;
                                      });
                                      HapticHelper.selection();
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  DropdownButtonFormField<int>(
                                    value: _selectedYear,
                                    decoration: InputDecoration(
                                      labelText: 'Year *',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      filled: true,
                                      fillColor: AppColors.white,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    items: List.generate(5, (index) {
                                      final year = currentYear - 2 + index;
                                      return DropdownMenuItem(
                                        value: year,
                                        child: Text(year.toString()),
                                      );
                                    }),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedYear = value;
                                      });
                                      HapticHelper.selection();
                                    },
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    child: DropdownButtonFormField<int>(
                                      value: _selectedMonth,
                                      decoration: InputDecoration(
                                        labelText: 'Month *',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        filled: true,
                                        fillColor: AppColors.white,
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                      ),
                                      items: List.generate(12, (index) {
                                        final month = index + 1;
                                        return DropdownMenuItem(
                                          value: month,
                                          child: Text(
                                            DateFormat('MMMM').format(DateTime(2000, month)),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }),
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedMonth = value;
                                        });
                                        HapticHelper.selection();
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: DropdownButtonFormField<int>(
                                      value: _selectedYear,
                                      decoration: InputDecoration(
                                        labelText: 'Year *',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        filled: true,
                                        fillColor: AppColors.white,
                                        contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                      ),
                                      items: List.generate(5, (index) {
                                        final year = currentYear - 2 + index;
                                        return DropdownMenuItem(
                                          value: year,
                                          child: Text(year.toString()),
                                        );
                                      }),
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedYear = value;
                                        });
                                        HapticHelper.selection();
                                      },
                                    ),
                                  ),
                                ],
                              ),
                        const SizedBox(height: 24),
                        
                        // Invoice Charges Editor
                        InvoiceChargesEditor(
                          initialCharges: _charges,
                          onChargesChanged: _onChargesChanged,
                          onTotalChanged: _onTotalChanged,
                          customTotal: _customTotal,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              FadeSlideWidget(
                delay: const Duration(milliseconds: 300),
                child: isMobile
                    ? Column(
                        children: [
                          CustomButton(
                            text: 'Preview & Generate',
                            icon: Icons.preview,
                            onPressed: _showPreviewDialog,
                            isLoading: _isLoading,
                          ),
                          const SizedBox(height: 12),
                          CustomButton(
                            text: 'Cancel',
                            onPressed: () => Navigator.pop(context),
                            type: ButtonType.secondary,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: 'Cancel',
                              onPressed: () => Navigator.pop(context),
                              type: ButtonType.secondary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: CustomButton(
                              text: 'Preview & Generate',
                              icon: Icons.preview,
                              onPressed: _showPreviewDialog,
                              isLoading: _isLoading,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildErrorState(BuildContext context, Object error) {
    final errorMessage = _getErrorMessage(error);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.errorRed),
            const SizedBox(height: 16),
            Text(
              'Error loading residents',
              style: AppTextStyles.h3,
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Retry',
              icon: Icons.refresh,
              onPressed: () {
                ref.invalidate(residentsProvider);
              },
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Go Back',
              icon: Icons.arrow_back,
              onPressed: () => Navigator.pop(context),
              type: ButtonType.secondary,
            ),
          ],
        ),
      ),
    );
  }
  
  String _getErrorMessage(Object error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('authentication') || errorStr.contains('login')) {
      return 'Authentication error. Please check your login status.';
    } else if (errorStr.contains('network') || errorStr.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorStr.length > 150) {
      return '${errorStr.substring(0, 150)}...';
    }
    return error.toString();
  }
}

