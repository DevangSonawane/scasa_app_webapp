import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../data/models/parking_slot_model.dart';
import '../../providers/parking_provider.dart';
import '../../../residents/providers/residents_provider.dart';

class AssignParkingScreen extends ConsumerStatefulWidget {
  final ParkingSlotModel slot;

  const AssignParkingScreen({
    super.key,
    required this.slot,
  });

  @override
  ConsumerState<AssignParkingScreen> createState() => _AssignParkingScreenState();
}

class _AssignParkingScreenState extends ConsumerState<AssignParkingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleController = TextEditingController();
  String? _selectedResidentId;
  String? _selectedResidentName;
  bool _isLoading = false;

  @override
  void dispose() {
    _vehicleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedResidentId == null) {
      CustomSnackbar.show(
        context,
        message: 'Please select a resident',
        type: SnackbarType.error,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(parkingNotifierProvider.notifier).assignParkingSlot(
        widget.slot.id,
        _selectedResidentId!,
        _selectedResidentName!,
        _vehicleController.text,
      );
      
      if (mounted) {
        CustomSnackbar.show(
          context,
          message: 'Parking slot assigned successfully',
          type: SnackbarType.success,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        CustomSnackbar.show(
          context,
          message: e.toString(),
          type: SnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final residentsAsync = ref.watch(residentsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Assign Slot ${widget.slot.slotNumber}'),
        backgroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Assign Parking Slot',
                style: AppTextStyles.h2,
              ),
              const SizedBox(height: 8),
              Text(
                'Assign this parking slot to a resident.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),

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

              // Vehicle Number
              CustomTextField(
                label: 'Vehicle Number',
                controller: _vehicleController,
                hint: 'Enter vehicle number',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter vehicle number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Submit Button
              CustomButton(
                text: 'Assign Slot',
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
}
