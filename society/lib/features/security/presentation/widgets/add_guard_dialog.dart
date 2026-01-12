import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../data/models/security_guard_model.dart';
import '../../providers/security_provider.dart';

class AddGuardDialog extends ConsumerStatefulWidget {
  const AddGuardDialog({super.key});

  @override
  ConsumerState<AddGuardDialog> createState() => _AddGuardDialogState();
}

class _AddGuardDialogState extends ConsumerState<AddGuardDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  GuardShift _selectedShift = GuardShift.morning;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final guard = SecurityGuardModel(
        id: const Uuid().v4(),
        name: _nameController.text,
        phoneNumber: _phoneController.text,
        shift: _selectedShift,
        status: GuardStatus.active,
        joinedDate: DateTime.now(),
      );

      await ref.read(securityGuardsProvider.notifier).addGuard(guard);

      if (mounted) {
        Navigator.pop(context);
        CustomSnackbar.show(context, message: 'Guard added successfully', type: SnackbarType.success);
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
              Text('Add Security Guard', style: AppTextStyles.h2),
              const SizedBox(height: 24),
              
              CustomTextField(
                label: 'Name',
                controller: _nameController,
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Phone Number',
                controller: _phoneController,
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<GuardShift>(
                value: _selectedShift,
                decoration: const InputDecoration(
                  labelText: 'Shift',
                  border: OutlineInputBorder(),
                ),
                items: GuardShift.values.map((s) => DropdownMenuItem(
                  value: s,
                  child: Text(s.toString().split('.').last.toUpperCase()),
                )).toList(),
                onChanged: (v) => setState(() => _selectedShift = v!),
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
                    text: 'Add Guard',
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
