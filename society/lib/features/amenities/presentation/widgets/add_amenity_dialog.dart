import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../data/models/amenity_model.dart';
import '../../providers/amenities_provider.dart';

class AddAmenityDialog extends ConsumerStatefulWidget {
  const AddAmenityDialog({super.key});

  @override
  ConsumerState<AddAmenityDialog> createState() => _AddAmenityDialogState();
}

class _AddAmenityDialogState extends ConsumerState<AddAmenityDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _capacityController = TextEditingController();
  final _locationController = TextEditingController();
  // bool _requiresBooking = true; // Removed as per model
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _capacityController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final amenity = AmenityModel(
        id: const Uuid().v4(),
        name: _nameController.text,
        description: _descriptionController.text,
        maxOccupancy: int.tryParse(_capacityController.text) ?? 0,
        status: AmenityStatus.available,
        location: _locationController.text,
        bookingFee: 0,
        images: const [],
        rules: null,
      );

      await ref.read(amenitiesNotifierProvider.notifier).createAmenity(amenity);

      if (mounted) {
        Navigator.pop(context);
        CustomSnackbar.show(context, message: 'Amenity added successfully', type: SnackbarType.success);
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
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add Amenity', style: AppTextStyles.h2),
              const SizedBox(height: 24),
              
              CustomTextField(
                label: 'Name',
                controller: _nameController,
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Description',
                controller: _descriptionController,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Capacity',
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      label: 'Location',
                      controller: _locationController,
                    ),
                  ),
                ],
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
                    text: 'Add Amenity',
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
