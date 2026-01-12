import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../core/utils/responsive.dart';
import '../../data/models/visitor_model.dart';
import '../../providers/visitors_provider.dart';

class VisitorFormScreen extends ConsumerStatefulWidget {
  final VisitorModel? visitor; // If provided, we are editing

  const VisitorFormScreen({super.key, this.visitor});

  @override
  ConsumerState<VisitorFormScreen> createState() => _VisitorFormScreenState();
}

class _VisitorFormScreenState extends ConsumerState<VisitorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _flatController;
  late TextEditingController _purposeController;
  late TextEditingController _parkingSlotController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.visitor?.name ?? '');
    _phoneController = TextEditingController(text: widget.visitor?.phoneNumber ?? '');
    _flatController = TextEditingController(text: widget.visitor?.visitingFlat ?? '');
    _purposeController = TextEditingController(text: widget.visitor?.purpose ?? '');
    _parkingSlotController = TextEditingController(text: widget.visitor?.parkingSlot ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _flatController.dispose();
    _purposeController.dispose();
    _parkingSlotController.dispose();
    super.dispose();
  }

  Future<void> _saveVisitor() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newVisitor = VisitorModel(
        id: widget.visitor?.id ?? const Uuid().v4(),
        name: _nameController.text,
        phoneNumber: _phoneController.text,
        visitingFlat: _flatController.text,
        purpose: _purposeController.text,
        entryTime: widget.visitor?.entryTime ?? DateTime.now(),
        status: widget.visitor?.status ?? VisitorStatus.checkedIn,
        approvedBy: 'Admin', // TODO: Get logged in user
        parkingSlot: _parkingSlotController.text.isNotEmpty ? _parkingSlotController.text : null,
      );

      if (widget.visitor != null) {
        await ref.read(visitorsNotifierProvider.notifier).updateVisitor(newVisitor);
        if (mounted) CustomSnackbar.show(context, message: 'Visitor updated successfully', type: SnackbarType.success);
      } else {
        await ref.read(visitorsNotifierProvider.notifier).createVisitor(newVisitor);
        if (mounted) CustomSnackbar.show(context, message: 'Visitor created successfully', type: SnackbarType.success);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) CustomSnackbar.show(context, message: 'Failed to save visitor: $e', type: SnackbarType.error);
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
    final padding = Responsive.getScreenPadding(context);
    final isEditing = widget.visitor != null;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Visitor' : 'Add Visitor', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: padding,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: 'Visitor Name',
                controller: _nameController,
                validator: (value) => value?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Phone Number',
                controller: _phoneController,
                validator: (value) => value?.isEmpty == true ? 'Required' : null,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Visiting Flat',
                controller: _flatController,
                validator: (value) => value?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Purpose',
                controller: _purposeController,
                validator: (value) => value?.isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Parking Slot (Optional)',
                controller: _parkingSlotController,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: isEditing ? 'Update Visitor' : 'Check In Visitor',
                  onPressed: _isLoading ? null : _saveVisitor,
                  isLoading: _isLoading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
