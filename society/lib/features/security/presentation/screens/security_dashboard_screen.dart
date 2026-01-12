import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../widgets/add_guard_dialog.dart';
import '../widgets/raise_alert_dialog.dart';
import '../../providers/security_provider.dart';
import '../../data/models/security_guard_model.dart';
import '../../data/models/emergency_alert_model.dart';
import '../../data/security_mock_data.dart';
import 'security_advanced_screen.dart';

class SecurityDashboardScreen extends ConsumerWidget {
  const SecurityDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guardsAsync = ref.watch(securityGuardsProvider);
    final padding = Responsive.getScreenPadding(context);
    final isDesktop = Responsive.isDesktop(context);

    // Mock data for new cards
    final activeVisitorsCount = 12; // Should come from visitors provider
    final cctvOnlineCount = 12;
    final cctvTotalCount = 13;
    final staffOnDuty = 2;
    final staffTotal = 2;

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
                    Text('Security', style: AppTextStyles.h1),
                    const SizedBox(height: 4),
                    Text(
                      'Security overview and emergency contacts',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                CustomButton(
                  text: 'Advanced View',
                  icon: Icons.security,
                  backgroundColor: AppColors.primaryPurple,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SecurityAdvancedScreen()),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Top Stats Grid
            GridView.count(
              crossAxisCount: isDesktop ? 4 : 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.5,
              children: [
                _buildStatCard(
                  'Active Visitors',
                  '$activeVisitorsCount',
                  'Currently in premises',
                  Icons.people,
                  AppColors.textPrimary,
                ),
                _buildStatCard(
                  'CCTV Status',
                  '$cctvOnlineCount/$cctvTotalCount',
                  'Cameras online',
                  Icons.videocam,
                  AppColors.successGreen,
                ),
                _buildStatCard(
                  'Security Staff',
                  '$staffOnDuty/$staffTotal',
                  'On duty',
                  Icons.shield,
                  AppColors.successGreen,
                ),
                _buildStatCard(
                  'Last Patrol',
                  '2:30 PM',
                  'Block A completed',
                  Icons.access_time,
                  AppColors.textPrimary,
                ),
              ],
            ),
            const SizedBox(height: 32),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column: Emergency Contacts
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Emergency Contacts', style: AppTextStyles.h2),
                      const SizedBox(height: 16),
                      ...SecurityMockData.emergencyContacts.map((contact) => _buildContactCard(contact)),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // Right Column: Alerts & Quick Actions
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Security Alerts', style: AppTextStyles.h2),
                      const SizedBox(height: 16),
                      // Mock Alerts from Data
                      ...SecurityMockData.securityAlerts.map((alert) => _buildAlertTile(alert)),
                      const SizedBox(height: 24),
                      
                      Text('Quick Actions', style: AppTextStyles.h2),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildActionRow(context, 'View CCTV Feeds', Icons.videocam, () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const SecurityAdvancedScreen()),
                                );
                              }),
                              const Divider(),
                              _buildActionRow(context, 'Report Incident', Icons.warning, () {
                                showDialog(
                                  context: context,
                                  builder: (context) => const RaiseAlertDialog(),
                                );
                              }),
                              const Divider(),
                              _buildActionRow(context, 'Add Guard', Icons.person_add, () {
                                showDialog(
                                  context: context,
                                  builder: (context) => const AddGuardDialog(),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            
            // Guards Section (Existing)
            _buildSectionHeader('Security Personnel'),
            const SizedBox(height: 16),
            guardsAsync.when(
              data: (guards) {
                if (guards.isEmpty) {
                  return _buildEmptyState('No security guards assigned', Icons.security, AppColors.textSecondary);
                }
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.isDesktop(context) ? 4 : (Responsive.isTablet(context) ? 2 : 1),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5,
                  ),
                  itemCount: guards.length,
                  itemBuilder: (context, index) => _buildGuardCard(guards[index]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => ErrorStateWidget(message: error.toString()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle, IconData icon, Color valueColor, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: AppTextStyles.bodyMedium),
                  Icon(icon, color: AppColors.textSecondary, size: 18),
                ],
              ),
              const SizedBox(height: 8),
              Text(value, style: AppTextStyles.h2.copyWith(color: valueColor)),
              Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(EmergencyContact contact) {
    Color bg;
    Color text;
    switch (contact.category) {
      case 'medical': bg = Colors.red.shade50; text = Colors.red.shade800; break;
      case 'fire': bg = Colors.orange.shade50; text = Colors.orange.shade800; break;
      case 'police': bg = Colors.blue.shade50; text = Colors.blue.shade800; break;
      default: bg = Colors.grey.shade100; text = Colors.grey.shade800;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: Icon(Icons.phone, size: 16, color: text),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.name, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                    Text(contact.role, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
            CustomButton(
              text: 'Call',
              type: ButtonType.secondary,
              icon: Icons.call,
              onPressed: () {}, // TODO: Implement call
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertTile(SecurityAlertMock alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: alert.type == 'warning' ? AppColors.warningYellow.withOpacity(0.1) : AppColors.infoBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: alert.type == 'warning' ? AppColors.warningYellow.withOpacity(0.3) : AppColors.infoBlue.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            alert.type == 'warning' ? Icons.warning : Icons.info,
            size: 16,
            color: alert.type == 'warning' ? AppColors.warningYellow : AppColors.infoBlue,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.message, style: AppTextStyles.bodyMedium),
                Text(alert.time, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(title, style: AppTextStyles.bodyMedium),
            const Spacer(),
            const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.h2,
    );
  }

  Widget _buildEmptyState(String message, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: color),
          const SizedBox(height: 16),
          Text(message, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildGuardCard(SecurityGuardModel guard) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primaryPurple.withOpacity(0.1),
              backgroundImage: guard.photoUrl != null ? NetworkImage(guard.photoUrl!) : null,
              child: guard.photoUrl == null
                  ? const Icon(Icons.person, size: 30, color: AppColors.primaryPurple)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(guard.name, style: AppTextStyles.h3),
                  const SizedBox(height: 4),
                  Text(guard.phoneNumber, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: guard.status == GuardStatus.active ? AppColors.successGreenLight : AppColors.gray200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      guard.status.toString().split('.').last.toUpperCase(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: guard.status == GuardStatus.active ? AppColors.successGreen : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
