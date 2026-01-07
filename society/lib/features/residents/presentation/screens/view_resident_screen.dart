import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/detail_page_template.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/resident_model.dart';

class ViewResidentScreen extends StatelessWidget {
  final ResidentModel resident;

  const ViewResidentScreen({
    super.key,
    required this.resident,
  });

  @override
  Widget build(BuildContext context) {
    return DetailPageTemplate(
      title: 'Resident Details',
      actions: [
        IconButton(
          icon: const Icon(Icons.edit, color: AppColors.textPrimary),
          onPressed: () {
            Navigator.pushNamed(
              context,
              '${AppConstants.residentsRoute}/${resident.id}/edit',
              arguments: resident.id,
            );
          },
          tooltip: 'Edit',
        ),
      ],
      bottomActionBar: CustomButton(
        text: 'Edit Resident',
        icon: Icons.edit,
        onPressed: () {
          Navigator.pushNamed(
            context,
            '${AppConstants.residentsRoute}/${resident.id}/edit',
            arguments: resident.id,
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
              color: resident.status == 'active'
                  ? AppColors.successGreen.withOpacity(0.1)
                  : AppColors.gray200,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: resident.status == 'active'
                    ? AppColors.successGreen.withOpacity(0.3)
                    : AppColors.borderLight,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  resident.status == 'active' ? Icons.check_circle : Icons.cancel,
                  size: 16,
                  color: resident.status == 'active'
                      ? AppColors.successGreen
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  resident.status.toUpperCase(),
                  style: TextStyle(
                    color: resident.status == 'active'
                        ? AppColors.successGreen
                        : AppColors.textSecondary,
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
                label: 'Owner Name',
                value: Text(resident.ownerName),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Flat Number',
                value: Text(resident.flatNumber),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Residency Type',
                value: Text(resident.typeString),
              ),
              DetailInfoRow(
                label: 'Phone Number',
                value: Text(resident.phoneNumber),
              ),
              if (resident.email != null)
                DetailInfoRow(
                  label: 'Email',
                  value: Text(resident.email!),
                ),
              DetailInfoRow(
                label: 'Status',
                value: Text(resident.status),
              ),
              DetailInfoRow(
                label: 'Created Date',
                value: Text(AppFormatters.dateShort(resident.createdAt)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Residents Living
          if (resident.residentsLiving.isNotEmpty)
            DetailSection(
              title: 'Residents Living',
              icon: Icons.people,
              children: [
                ...resident.residentsLiving.map((member) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          member.phoneNumber,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (member.dateJoined != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Joined: ${member.dateJoined!}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          if (resident.residentsLiving.isNotEmpty) const SizedBox(height: 16),
          
          // Vehicles
          if (resident.vehicleDetail.isNotEmpty)
            DetailSection(
              title: 'Vehicles',
              icon: Icons.directions_car,
              children: [
                ...resident.vehicleDetail.map((vehicle) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            vehicle.vehicleNumber,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryPurple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            vehicle.vehicleType,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primaryPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          if (resident.vehicleDetail.isNotEmpty) const SizedBox(height: 16),
          
          // Documents (if available)
          if (resident.documents != null && resident.documents!.isNotEmpty)
            DetailSection(
              title: 'Documents',
              icon: Icons.description,
              children: [
                Text(
                  '${resident.documents!.length} document(s) attached',
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

