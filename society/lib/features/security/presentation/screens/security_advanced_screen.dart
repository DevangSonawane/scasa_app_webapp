import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../../data/security_mock_data.dart';

class SecurityAdvancedScreen extends ConsumerStatefulWidget {
  const SecurityAdvancedScreen({super.key});

  @override
  ConsumerState<SecurityAdvancedScreen> createState() => _SecurityAdvancedScreenState();
}

class _SecurityAdvancedScreenState extends ConsumerState<SecurityAdvancedScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCameraId = 'cam-01';
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.getScreenPadding(context);
    final cameras = SecurityMockData.cameras;
    final activeAlerts = 3; // Mock
    final onlineCameras = cameras.where((c) => c.status == 'online').length;
    final aiEnabled = cameras.where((c) => c.aiEnabled).length;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Advanced Security Center', style: AppTextStyles.h2),
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Grid
            GridView.count(
              crossAxisCount: Responsive.isDesktop(context) ? 4 : 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.5,
              children: [
                _buildStatCard('Active Alerts', '$activeAlerts', 'Requires attention', AppColors.errorRed, Icons.warning),
                _buildStatCard('Cameras Online', '$onlineCameras/${cameras.length}', 'Live monitoring', AppColors.successGreen, Icons.videocam),
                _buildStatCard('AI Analysis', '$aiEnabled', 'AI-enabled cameras', AppColors.infoBlue, Icons.psychology),
                _buildStatCard('System Status', '98%', 'System uptime', AppColors.successGreen, Icons.check_circle),
              ],
            ),
            const SizedBox(height: 24),

            // Tabs
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: AppColors.primaryPurple,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primaryPurple,
                tabs: const [
                  Tab(text: 'Live Feeds', icon: Icon(Icons.videocam)),
                  Tab(text: 'Alerts', icon: Icon(Icons.notifications_active)),
                  Tab(text: 'AI Analysis', icon: Icon(Icons.psychology)),
                  Tab(text: 'Chat', icon: Icon(Icons.chat)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tab Content
            SizedBox(
              height: 600, // Fixed height for tab content
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLiveFeedsTab(cameras),
                  _buildAlertsTab(),
                  _buildAiAnalysisTab(),
                  _buildChatTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle, Color color, IconData icon) {
    return Card(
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
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: AppTextStyles.h2.copyWith(color: color)),
            Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveFeedsTab(List<CameraFeedMock> cameras) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main Feed
        Expanded(
          flex: 2,
          child: Card(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Live Security Camera Feeds', style: AppTextStyles.h3),
                      IconButton(
                        icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                        onPressed: () => setState(() => _isPlaying = !_isPlaying),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    color: Colors.black,
                    width: double.infinity,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.videocam_off, color: Colors.grey, size: 48),
                          const SizedBox(height: 16),
                          Text(
                            'Camera Feed: ${_selectedCameraId}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          if (_isPlaying)
                             const Padding(
                               padding: EdgeInsets.only(top: 8.0),
                               child: Text('LIVE', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                             ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Camera List
        Expanded(
          flex: 1,
          child: Card(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: cameras.length,
              itemBuilder: (context, index) {
                final camera = cameras[index];
                final isSelected = camera.id == _selectedCameraId;
                return ListTile(
                  selected: isSelected,
                  selectedTileColor: AppColors.primaryPurple.withOpacity(0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  title: Text(camera.name, style: AppTextStyles.bodyMedium),
                  subtitle: Text(camera.location, style: AppTextStyles.bodySmall),
                  trailing: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: camera.status == 'online' ? AppColors.successGreen : AppColors.errorRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                  onTap: () => setState(() => _selectedCameraId = camera.id),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAlertsTab() {
    final alerts = SecurityMockData.securityAlerts; // Use mock alerts but maybe expand list for "advanced" view
    return ListView.builder(
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(
              alert.type == 'warning' ? Icons.warning : Icons.info,
              color: alert.type == 'warning' ? AppColors.errorRed : AppColors.infoBlue,
            ),
            title: Text(alert.message, style: AppTextStyles.bodyMedium),
            subtitle: Text(alert.time, style: AppTextStyles.bodySmall),
            trailing: CustomButton(
              text: 'Resolve',
              type: ButtonType.secondary,
              onPressed: () {},
            ),
          ),
        );
      },
    );
  }

  Widget _buildAiAnalysisTab() {
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 3,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildAiCard('Facial Recognition', 'Active on 4 cameras', Colors.blue),
        _buildAiCard('Motion Detection', 'Advanced AI algorithms', Colors.green),
        _buildAiCard('Behavior Analysis', 'Suspicious activity detection', Colors.orange),
        _buildAiCard('Object Detection', 'Vehicles, packages, weapons', Colors.purple),
      ],
    );
  }

  Widget _buildAiCard(String title, String subtitle, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(Icons.psychology, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: AppTextStyles.h3),
                  Text(subtitle, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTab() {
    return Column(
      children: [
        Expanded(
          child: Card(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                ListTile(
                  leading: CircleAvatar(child: Text('SG')),
                  title: Text('Security Guard', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('All clear on night patrol.'),
                  trailing: Text('10:00 PM'),
                ),
                ListTile(
                  leading: CircleAvatar(child: Text('AI')),
                  title: Text('AI System', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Motion detected at main entrance.'),
                  trailing: Text('10:15 PM'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Type your message...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: AppColors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.send, color: AppColors.primaryPurple),
            ),
          ],
        ),
      ],
    );
  }
}
