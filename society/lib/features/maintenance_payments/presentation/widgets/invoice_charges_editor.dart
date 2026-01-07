import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/society_constants.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../data/models/invoice_charge_model.dart';

class InvoiceChargesEditor extends StatefulWidget {
  final List<InvoiceCharge> initialCharges;
  final Function(List<InvoiceCharge>) onChargesChanged;
  final Function(double) onTotalChanged;
  final double? customTotal;

  const InvoiceChargesEditor({
    super.key,
    required this.initialCharges,
    required this.onChargesChanged,
    required this.onTotalChanged,
    this.customTotal,
  });

  @override
  State<InvoiceChargesEditor> createState() => _InvoiceChargesEditorState();
}

class _InvoiceChargesEditorState extends State<InvoiceChargesEditor> {
  late List<InvoiceCharge> _charges;
  final Map<String, TextEditingController> _labelControllers = {};
  final Map<String, TextEditingController> _amountControllers = {};
  final TextEditingController _customTotalController = TextEditingController();
  bool _useCustomTotal = false;

  @override
  void initState() {
    super.initState();
    _charges = widget.initialCharges.map((c) => InvoiceCharge(
      id: c.id,
      label: c.label,
      amount: c.amount,
    )).toList();
    
    // Initialize controllers
    for (var charge in _charges) {
      _labelControllers[charge.id] = TextEditingController(text: charge.label);
      _amountControllers[charge.id] = TextEditingController(text: charge.amount.toString());
    }
    
    if (widget.customTotal != null) {
      _customTotalController.text = widget.customTotal.toString();
      _useCustomTotal = true;
    }
    
    _updateTotal();
  }

  @override
  void dispose() {
    for (var controller in _labelControllers.values) {
      controller.dispose();
    }
    for (var controller in _amountControllers.values) {
      controller.dispose();
    }
    _customTotalController.dispose();
    super.dispose();
  }

  void _addCharge() {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    final newCharge = InvoiceCharge(id: newId, label: '', amount: 0.0);
    
    setState(() {
      _charges.add(newCharge);
      _labelControllers[newId] = TextEditingController();
      _amountControllers[newId] = TextEditingController(text: '0');
    });
    
    _updateTotal();
  }

  void _removeCharge(String id) {
    if (_charges.length > 1) {
      setState(() {
        _charges.removeWhere((c) => c.id == id);
        _labelControllers[id]?.dispose();
        _amountControllers[id]?.dispose();
        _labelControllers.remove(id);
        _amountControllers.remove(id);
      });
      _updateTotal();
    }
  }

  void _updateCharge(String id, String? label, String? amount) {
    final chargeIndex = _charges.indexWhere((c) => c.id == id);
    if (chargeIndex != -1) {
      setState(() {
        if (label != null) {
          _charges[chargeIndex].label = label;
        }
        if (amount != null) {
          _charges[chargeIndex].amount = double.tryParse(amount) ?? 0.0;
        }
      });
      _updateTotal();
    }
  }

  double _calculateTotal() {
    return _charges.fold(0.0, (sum, charge) => sum + charge.amount);
  }

  void _updateTotal() {
    final total = _useCustomTotal 
        ? (double.tryParse(_customTotalController.text) ?? _calculateTotal())
        : _calculateTotal();
    
    // Defer callbacks to avoid setState during build
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onChargesChanged(_charges);
        widget.onTotalChanged(total);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Invoice Charges',
                    style: AppTextStyles.h3.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'Add Charge',
                    icon: Icons.add,
                    onPressed: _addCharge,
                    type: ButtonType.secondary,
                    fullWidth: true,
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Invoice Charges',
                      style: AppTextStyles.h3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  CustomButton(
                    text: 'Add Charge',
                    icon: Icons.add,
                    onPressed: _addCharge,
                    type: ButtonType.secondary,
                    fullWidth: false,
                  ),
                ],
              ),
        const SizedBox(height: 16),
        
        // Charges List
        ..._charges.asMap().entries.map((entry) {
          final index = entry.key;
          final charge = entry.value;
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: AppColors.borderLight),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Responsive.isMobile(context)
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Sr. No.
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primaryPurple.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryPurple,
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Remove button
                            if (_charges.length > 1)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
                                onPressed: () => _removeCharge(charge.id),
                                tooltip: 'Remove charge',
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Label
                        CustomTextField(
                          label: 'Description',
                          controller: _labelControllers[charge.id]!,
                          hint: 'Enter charge description',
                          onChanged: (value) => _updateCharge(charge.id, value, null),
                        ),
                        const SizedBox(height: 12),
                        // Amount
                        CustomTextField(
                          label: 'Amount (₹)',
                          controller: _amountControllers[charge.id]!,
                          keyboardType: TextInputType.number,
                          hint: '0',
                          onChanged: (value) => _updateCharge(charge.id, null, value),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        // Sr. No.
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primaryPurple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        // Label
                        Expanded(
                          flex: 2,
                          child: CustomTextField(
                            label: 'Description',
                            controller: _labelControllers[charge.id]!,
                            hint: 'Enter charge description',
                            onChanged: (value) => _updateCharge(charge.id, value, null),
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        // Amount
                        Expanded(
                          child: CustomTextField(
                            label: 'Amount (₹)',
                            controller: _amountControllers[charge.id]!,
                            keyboardType: TextInputType.number,
                            hint: '0',
                            onChanged: (value) => _updateCharge(charge.id, null, value),
                          ),
                        ),
                        const SizedBox(width: 12),
                        
                        // Remove button
                        if (_charges.length > 1)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
                            onPressed: () => _removeCharge(charge.id),
                            tooltip: 'Remove charge',
                          ),
                      ],
                    ),
            ),
          );
        }),
        
        const SizedBox(height: 24),
        
        // Total Section
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: AppColors.primaryPurple, width: 2),
          ),
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Calculated Total:',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppFormatters.currency(_calculateTotal()),
                            style: AppTextStyles.h3.copyWith(
                              color: AppColors.primaryPurple,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Calculated Total:',
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              AppFormatters.currency(_calculateTotal()),
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.primaryPurple,
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: 16),
                
                // Custom Total Override
                isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: _useCustomTotal,
                                onChanged: (value) {
                                  setState(() {
                                    _useCustomTotal = value ?? false;
                                    if (!_useCustomTotal) {
                                      _customTotalController.clear();
                                    }
                                  });
                                  _updateTotal();
                                },
                                activeColor: AppColors.primaryPurple,
                              ),
                              Expanded(
                                child: Text(
                                  'Use Custom Total',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                          if (_useCustomTotal) ...[
                            const SizedBox(height: 8),
                            CustomTextField(
                              label: 'Custom Total Override (₹)',
                              controller: _customTotalController,
                              keyboardType: TextInputType.number,
                              enabled: _useCustomTotal,
                              hint: 'Enter custom total',
                              onChanged: (value) => _updateTotal(),
                            ),
                          ],
                        ],
                      )
                    : Row(
                        children: [
                          Checkbox(
                            value: _useCustomTotal,
                            onChanged: (value) {
                              setState(() {
                                _useCustomTotal = value ?? false;
                                if (!_useCustomTotal) {
                                  _customTotalController.clear();
                                }
                              });
                              _updateTotal();
                            },
                            activeColor: AppColors.primaryPurple,
                          ),
                          Expanded(
                            child: CustomTextField(
                              label: 'Custom Total Override (₹)',
                              controller: _customTotalController,
                              keyboardType: TextInputType.number,
                              enabled: _useCustomTotal,
                              hint: 'Enter custom total',
                              onChanged: (value) => _updateTotal(),
                            ),
                          ),
                        ],
                      ),
                
                if (_useCustomTotal) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Final Total: ${AppFormatters.currency(double.tryParse(_customTotalController.text) ?? _calculateTotal())}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryPurple,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

