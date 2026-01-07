import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/detail_page_template.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/data/models/user_model.dart';

class ViewUserScreen extends StatelessWidget {
  final UserModel user;

  const ViewUserScreen({
    super.key,
    required this.user,
  });

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return AppColors.primaryPurple;
      case 'receptionist':
        return AppColors.infoBlue;
      case 'resident':
        return AppColors.successGreen;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailPageTemplate(
      title: 'User Details',
      actions: [
        IconButton(
          icon: const Icon(Icons.edit, color: AppColors.textPrimary),
          onPressed: () {
            Navigator.pushNamed(
              context,
              '${AppConstants.usersRoute}/${user.id}/edit',
              arguments: user.id,
            );
          },
          tooltip: 'Edit',
        ),
      ],
      bottomActionBar: CustomButton(
        text: 'Edit User',
        icon: Icons.edit,
        onPressed: () {
          Navigator.pushNamed(
            context,
            '${AppConstants.usersRoute}/${user.id}/edit',
            arguments: user.id,
          );
        },
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Role Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getRoleColor(user.role).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _getRoleColor(user.role).withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  user.role.toLowerCase() == 'admin'
                      ? Icons.shield
                      : user.role.toLowerCase() == 'receptionist'
                          ? Icons.person
                          : Icons.home,
                  size: 16,
                  color: _getRoleColor(user.role),
                ),
                const SizedBox(width: 8),
                Text(
                  user.role.toUpperCase(),
                  style: TextStyle(
                    color: _getRoleColor(user.role),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // User Information
          DetailSection(
            title: 'User Information',
            icon: Icons.person,
            children: [
              DetailInfoRow(
                label: 'User Name',
                value: Text(user.userName),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Email',
                value: Text(user.email),
              ),
              if (user.mobileNumber != null)
                DetailInfoRow(
                  label: 'Mobile Number',
                  value: Text(user.mobileNumber!),
                ),
              DetailInfoRow(
                label: 'Role',
                value: Text(user.role),
              ),
              if (user.flatNo != null)
                DetailInfoRow(
                  label: 'Flat Number',
                  value: Text(user.flatNo!),
                ),
              DetailInfoRow(
                label: 'Created Date',
                value: Text(AppFormatters.dateShort(user.createdAt)),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

