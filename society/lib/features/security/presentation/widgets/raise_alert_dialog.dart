import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../data/models/emergency_alert_model.dart';
import '../../providers/security_provider.dart';
import '../../../../features/auth/providers/auth_provider.dart';

class RaiseAlertDialog extends ConsumerStatefulWidget {
  const RaiseAlertDialog({super.key});

  @override
  ConsumerState<RaiseAlertDialog> createState() => _RaiseAlertDialogState();
}

class _RaiseAlertDialogState extends ConsumerState<RaiseAlertDialog> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  final _locationController = TextEditingController();
  AlertType _selectedType = AlertType.other;
  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authProvider);
      
      final alert = EmergencyAlertModel(
        id: const Uuid().v4(),
        type: _selectedType,
        message: _messageController.text,
        senderId: user?.id ?? 'unknown_user',
        senderName: user?.name ?? 'Unknown User',
        location: _locationController.text,
        timestamp: DateTime.now(),
        status: AlertStatus.active,
      );

      await ref.read(emergencyAlertsNotifierProvider.notifier).createAlert(alert);

      if (mounted) {
        Navigator.pop(context);
        CustomSnackbar.show(context, message: 'Alert raised successfully', type: SnackbarType.success);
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
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.errorRed, size: 32),
                  const SizedBox(width: 12),
                  Text('Raise Emergency Alert', style: AppTextStyles.h2),
                ],
              ),
              const SizedBox(height: 24),
              
              DropdownButtonFormField<AlertType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Alert Type',
                  border: OutlineInputBorder(),
                ),
                items: AlertType.values.map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(t.toString().split('.').last.toUpperCase()),
                )).toList(),
                onChanged: (v) => setState(() => _selectedType = v!),
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Location',
                controller: _locationController,
                hint: 'e.g. Block A - 101',
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                label: 'Message',
                controller: _messageController,
                hint: 'Describe the emergency...',
                maxLines: 3,
                validator: (v) => v?.isEmpty == true ? 'Required' : null,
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
                    text: 'RAISE ALERT',
                    backgroundColor: AppColors.errorRed,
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
