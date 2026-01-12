import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../data/models/parking_slot_model.dart';
import '../../providers/parking_provider.dart';

class AddParkingSlotDialog extends ConsumerStatefulWidget {
  const AddParkingSlotDialog({super.key});

  @override
  ConsumerState<AddParkingSlotDialog> createState() => _AddParkingSlotDialogState();
}

class _AddParkingSlotDialogState extends ConsumerState<AddParkingSlotDialog> {
  final _formKey = GlobalKey<FormState>();
  final _slotNumberController = TextEditingController();
  final _floorController = TextEditingController();
  ParkingType _selectedType = ParkingType.car;
  bool _isLoading = false;

  @override
  void dispose() {
    _slotNumberController.dispose();
    _floorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final slot = ParkingSlotModel(
        id: const Uuid().v4(),
        slotNumber: _slotNumberController.text,
        floor: _floorController.text,
        type: _selectedType,
        status: ParkingStatus.available,
      );

      await ref.read(parkingNotifierProvider.notifier).createParkingSlot(slot);

      if (mounted) {
        Navigator.pop(context);
        CustomSnackbar.show(context, message: 'Parking slot added successfully', type: SnackbarType.success);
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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Parking Slot', style: AppTextStyles.h2),
              const SizedBox(height: 24),
              
              CustomTextField(
                label: 'Slot Number',
                controller: _slotNumberController,
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Floor',
                controller: _floorController,
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<ParkingType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),
                items: ParkingType.values.map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(t.toString().split('.').last.toUpperCase()),
                )).toList(),
                onChanged: (v) => setState(() => _selectedType = v!),
              ),
              const SizedBox(height: 32),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16),
                  CustomButton(
                    text: 'Add Slot',
                    onPressed: _isLoading ? null : _submit,
                    isLoading: _isLoading,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
