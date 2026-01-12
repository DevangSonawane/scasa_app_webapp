import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/detail_page_template.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/visitor_model.dart';

class ViewVisitorScreen extends StatelessWidget {
  final VisitorModel visitor;

  const ViewVisitorScreen({
    super.key,
    required this.visitor,
  });

  @override
  Widget build(BuildContext context) {
    return DetailPageTemplate(
      title: 'Visitor Details',
      actions: [
        IconButton(
          icon: const Icon(Icons.edit, color: AppColors.textPrimary),
          onPressed: () {
            Navigator.pushNamed(
              context,
              '${AppConstants.visitorsRoute}/${visitor.id}/edit',
              arguments: visitor,
            );
          },
          tooltip: 'Edit',
        ),
      ],
      bottomActionBar: CustomButton(
        text: 'Edit Visitor',
        icon: Icons.edit,
        onPressed: () {
          Navigator.pushNamed(
            context,
            '${AppConstants.visitorsRoute}/${visitor.id}/edit',
            arguments: visitor,
          );
        },
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: visitor.status == VisitorStatus.checkedIn
                  ? AppColors.successGreen.withOpacity(0.1)
                  : (visitor.status == VisitorStatus.pending
                      ? AppColors.warningYellow.withOpacity(0.1)
                      : AppColors.gray200),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: visitor.status == VisitorStatus.checkedIn
                    ? AppColors.successGreen.withOpacity(0.3)
                    : (visitor.status == VisitorStatus.pending
                        ? AppColors.warningYellow.withOpacity(0.3)
                        : AppColors.borderLight),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  visitor.status == VisitorStatus.checkedIn ? Icons.check_circle : Icons.info,
                  size: 16,
                  color: visitor.status == VisitorStatus.checkedIn
                      ? AppColors.successGreen
                      : (visitor.status == VisitorStatus.pending
                          ? AppColors.warningYellow
                          : AppColors.textSecondary),
                ),
                const SizedBox(width: 8),
                Text(
                  visitor.status.toString().split('.').last.toUpperCase(),
                  style: TextStyle(
                    color: visitor.status == VisitorStatus.checkedIn
                        ? AppColors.successGreen
                        : (visitor.status == VisitorStatus.pending
                            ? AppColors.warningYellow
                            : AppColors.textSecondary),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Basic Information
          DetailSection(
            title: 'Basic Information',
            icon: Icons.person,
            children: [
              DetailInfoRow(
                label: 'Name',
                value: Text(visitor.name),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Visiting Flat',
                value: Text(visitor.visitingFlat),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Phone Number',
                value: Text(visitor.phoneNumber),
              ),
              DetailInfoRow(
                label: 'Purpose',
                value: Text(visitor.purpose),
              ),
              if (visitor.parkingSlot != null)
                DetailInfoRow(
                  label: 'Parking Slot',
                  value: Text(visitor.parkingSlot!),
                ),
              DetailInfoRow(
                label: 'Entry Time',
                value: Text(AppFormatters.dateTime(visitor.entryTime)),
              ),
              if (visitor.exitTime != null)
                DetailInfoRow(
                  label: 'Exit Time',
                  value: Text(AppFormatters.dateTime(visitor.exitTime!)),
                ),
              DetailInfoRow(
                label: 'Approved By',
                value: Text(visitor.approvedBy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
