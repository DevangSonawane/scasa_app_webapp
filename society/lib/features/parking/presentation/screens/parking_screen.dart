import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../../providers/parking_provider.dart';
import '../../data/models/parking_slot_model.dart';
import '../widgets/add_parking_slot_dialog.dart';
import 'assign_parking_screen.dart';

class ParkingScreen extends ConsumerWidget {
  const ParkingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parkingSlotsAsync = ref.watch(parkingNotifierProvider);
    final padding = Responsive.getScreenPadding(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Parking Management', style: AppTextStyles.h1),
                    const SizedBox(height: 4),
                    Text(
                      'Manage parking slots and vehicle assignments',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                CustomButton(
                  text: 'Add Slot',
                  icon: Icons.add,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const AddParkingSlotDialog(),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Slots Grid
            parkingSlotsAsync.when(
              data: (slots) {
                if (slots.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(48.0),
                      child: Column(
                        children: [
                          Icon(Icons.local_parking, size: 64, color: AppColors.textSecondary),
                          const SizedBox(height: 16),
                          Text(
                            'No parking slots found',
                            style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.isDesktop(context) ? 6 : (Responsive.isTablet(context) ? 4 : 2),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: slots.length,
                  itemBuilder: (context, index) {
                    final slot = slots[index];
                    return FadeInWidget(
                      delay: Duration(milliseconds: index * 50),
                      child: _buildParkingSlotCard(context, ref, slot),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => ErrorStateWidget(
                message: error.toString(),
                onRetry: () => ref.refresh(parkingNotifierProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParkingSlotCard(BuildContext context, WidgetRef ref, ParkingSlotModel slot) {
    Color statusColor;
    IconData statusIcon;

    switch (slot.status) {
      case ParkingStatus.available:
        statusColor = AppColors.successGreen;
        statusIcon = Icons.check_circle_outline;
        break;
      case ParkingStatus.occupied:
        statusColor = AppColors.errorRed;
        statusIcon = Icons.directions_car;
        break;
      case ParkingStatus.reserved:
        statusColor = AppColors.warningYellow;
        statusIcon = Icons.lock_outline;
        break;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withOpacity(0.5), width: 1),
      ),
      child: InkWell(
        onTap: () {
          if (slot.status == ParkingStatus.available) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AssignParkingScreen(slot: slot),
              ),
            );
          } else {
            _showSlotDetails(context, ref, slot);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                slot.slotNumber,
                style: AppTextStyles.h2.copyWith(color: statusColor),
              ),
              const SizedBox(height: 4),
              Text(
                slot.floor,
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 8),
              Icon(
                slot.type == ParkingType.car ? Icons.directions_car : Icons.two_wheeler,
                color: AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  slot.status.toString().split('.').last.toUpperCase(),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSlotDetails(BuildContext context, WidgetRef ref, ParkingSlotModel slot) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Slot ${slot.slotNumber}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Floor', slot.floor),
            _buildDetailRow('Type', slot.type.toString().split('.').last.toUpperCase()),
            _buildDetailRow('Status', slot.status.toString().split('.').last.toUpperCase()),
            if (slot.residentName != null) _buildDetailRow('Resident', slot.residentName!),
            if (slot.vehicleNumber != null) _buildDetailRow('Vehicle', slot.vehicleNumber!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (slot.status == ParkingStatus.occupied)
            TextButton(
              onPressed: () async {
                await ref.read(parkingNotifierProvider.notifier).unassignParkingSlot(slot.id);
                if (context.mounted) Navigator.pop(context);
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.errorRed),
              child: const Text('Unassign'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
