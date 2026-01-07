import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../providers/maintenance_requests_provider.dart';
import '../../data/models/maintenance_request_model.dart';

class UpdateStatusDialog extends ConsumerStatefulWidget {
  final MaintenanceRequestModel request;
  final VoidCallback onUpdated;

  const UpdateStatusDialog({
    super.key,
    required this.request,
    required this.onUpdated,
  });

  @override
  ConsumerState<UpdateStatusDialog> createState() => _UpdateStatusDialogState();
}

class _UpdateStatusDialogState extends ConsumerState<UpdateStatusDialog> {
  late MaintenanceStatus _selectedStatus;
  final _assignedToController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.request.status;
    _assignedToController.text = widget.request.assignedTo ?? '';
  }

  @override
  void dispose() {
    _assignedToController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final updatedRequest = widget.request.copyWith(
        status: _selectedStatus,
        assignedTo: _assignedToController.text.trim().isEmpty
            ? null
            : _assignedToController.text.trim(),
        updatedAt: DateTime.now(),
      );

      await ref.read(maintenanceRequestsNotifierProvider.notifier).updateRequest(updatedRequest);
      
      if (!mounted) return;
      
      Navigator.pop(context);
      widget.onUpdated();
    } catch (e) {
      if (!mounted) return;
      
      CustomSnackbar.show(
        context,
        message: 'Failed to update request status: ${e.toString()}',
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
        borderRadius: BorderRadius.circular(8), // Match web app rounded-lg (8px)
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Update Request Status',
                style: AppTextStyles.h2,
              ),
              const SizedBox(height: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status *',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<MaintenanceStatus>(
                    value: _selectedStatus,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.borderLight),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    items: MaintenanceStatus.values.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedStatus = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Assigned To (Optional)',
                controller: _assignedToController,
                hint: 'Enter staff name or leave empty',
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  CustomButton(
                    text: 'Update Status',
                    icon: Icons.update,
                    isLoading: _isLoading,
                    onPressed: _isLoading ? null : _submit,
                    fullWidth: false,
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

