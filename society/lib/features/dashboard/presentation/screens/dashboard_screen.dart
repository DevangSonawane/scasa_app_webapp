import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/animation_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/animations/fade_slide_widget.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../../../../shared/widgets/statistics_card.dart';
import '../../../../shared/widgets/responsive_statistics_grid.dart';
import '../../../../shared/widgets/animations/shimmer_loading.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../providers/dashboard_stats_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static String _getErrorMessage(Object error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('authentication') || errorStr.contains('login')) {
      return 'Authentication error. Please check your login status.';
    } else if (errorStr.contains('network') || errorStr.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorStr.contains('residents are still loading')) {
      return 'Residents data is still loading. Please try again in a moment.';
    } else if (errorStr.contains('no residents found')) {
      return 'No residents found. Please add residents first.';
    } else if (errorStr.length > 100) {
      return '${errorStr.substring(0, 100)}...';
    }
    return error.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    
    return SingleChildScrollView(
      padding: Responsive.getScreenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card with Animation
          FadeSlideWidget(
            duration: AnimationConstants.medium,
            child: _buildWelcomeCard(context),
          ),
          
          const SizedBox(height: 24),
          
          // Statistics Cards
          statsAsync.when(
            data: (stats) => FadeSlideWidget(
              delay: const Duration(milliseconds: 200),
              child: ResponsiveStatisticsGrid(
                children: [
                  StatisticsCard(
                    title: 'Total Residents',
                    value: '${stats.totalResidents}',
                    subtitle: 'Registered residents',
                    borderColor: AppColors.primaryPurple,
                    valueColor: AppColors.primaryPurple,
                    icon: Icons.people,
                    animationDelay: const Duration(milliseconds: 0),
                  ),
                  StatisticsCard(
                    title: 'Maintenance Collection',
                    value: AppFormatters.currency(stats.totalMaintenanceCollection),
                    subtitle: 'Total collected',
                    borderColor: AppColors.successGreen,
                    valueColor: AppColors.successGreen,
                    icon: Icons.attach_money,
                    animationDelay: const Duration(milliseconds: 100),
                  ),
                  StatisticsCard(
                    title: 'Pending Complaints',
                    value: '${stats.pendingComplaints}',
                    subtitle: 'Requires attention',
                    borderColor: AppColors.warningYellow,
                    valueColor: AppColors.warningYellow,
                    icon: Icons.report_problem,
                    isPulse: stats.pendingComplaints > 0,
                    animationDelay: const Duration(milliseconds: 200),
                  ),
                  StatisticsCard(
                    title: 'Active Permissions',
                    value: '${stats.activePermissions}',
                    subtitle: 'Approved or pending',
                    borderColor: AppColors.infoBlue,
                    valueColor: AppColors.infoBlue,
                    icon: Icons.description,
                    animationDelay: const Duration(milliseconds: 300),
                  ),
                  StatisticsCard(
                    title: 'Total Vendors',
                    value: '${stats.totalVendors}',
                    subtitle: 'Registered vendors',
                    borderColor: AppColors.primaryPurple,
                    valueColor: AppColors.primaryPurple,
                    icon: Icons.business,
                    animationDelay: const Duration(milliseconds: 400),
                  ),
                  StatisticsCard(
                    title: 'Active Helpers',
                    value: '${stats.totalHelpers}',
                    subtitle: 'Registered helpers',
                    borderColor: AppColors.successGreen,
                    valueColor: AppColors.successGreen,
                    icon: Icons.build,
                    animationDelay: const Duration(milliseconds: 500),
                  ),
                ],
              ),
            ),
            loading: () => ResponsiveStatisticsGrid(
              children: List.generate(6, (index) => CardShimmer()),
            ),
            error: (error, stack) => ErrorStateWidget(
              message: DashboardScreen._getErrorMessage(error),
              onRetry: () => ref.invalidate(dashboardStatsProvider),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // SCASA Description Card
          FadeSlideWidget(
            delay: const Duration(milliseconds: 600),
            child: _buildDescriptionCard(),
          ),
          
          const SizedBox(height: 24),
          
          // Key Features Grid
          FadeSlideWidget(
            delay: const Duration(milliseconds: 700),
            child: _buildKeyFeatures(context),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInWidget(
            delay: const Duration(milliseconds: 400),
            child: Text(
              'Welcome back, Happy Valley!',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          FadeInWidget(
            delay: const Duration(milliseconds: 600),
            child: Text(
              "Here's what's happening in your society today.",
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SCASA',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'SCASA is a comprehensive digital solution designed to streamline and modernize the management of housing societies. Our platform empowers administrators, receptionists, and residents with powerful tools to manage daily operations, track finances, handle maintenance, and maintain transparent communication.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyFeatures(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Responsive cross axis count
    final crossAxisCount = isMobile ? 2 : (isTablet ? 3 : 4);
    
    // Responsive aspect ratio - adjust based on screen size and content
    // Mobile: taller cards to accommodate content
    // Tablet/Desktop: wider cards
    final childAspectRatio = isMobile 
        ? (screenWidth < 400 ? 0.85 : 0.9)  // Smaller phones need taller cards
        : (isTablet ? 1.0 : 1.1);
    
    // Responsive spacing
    final spacing = isMobile ? 12.0 : 16.0;
    
    final features = [
      {
        'icon': Icons.people,
        'title': 'Residents',
        'description': 'Manage residents & families',
        'color': AppColors.primaryPurple,
        'route': AppConstants.residentsRoute,
      },
      {
        'icon': Icons.pool,
        'title': 'Amenities',
        'description': 'Bookings & management',
        'color': AppColors.successGreen,
        'route': AppConstants.amenitiesRoute,
      },
      {
        'icon': Icons.security,
        'title': 'Security',
        'description': 'Guards & alerts',
        'color': AppColors.errorRed,
        'route': AppConstants.securityRoute,
      },
      {
        'icon': Icons.attach_money,
        'title': 'Finance',
        'description': 'Payments & tracking',
        'color': AppColors.successGreen,
        'route': AppConstants.financeRoute,
      },
      {
        'icon': Icons.report_problem,
        'title': 'Complaints',
        'description': 'Resolve issues',
        'color': AppColors.warningYellow,
        'route': AppConstants.complaintsRoute,
      },
      {
        'icon': Icons.description,
        'title': 'Permissions',
        'description': 'Renovations & moves',
        'color': AppColors.infoBlue,
        'route': AppConstants.permissionsRoute,
      },
      {
        'icon': Icons.business,
        'title': 'Vendors',
        'description': 'Manage service providers',
        'color': AppColors.primaryPurple,
        'route': AppConstants.vendorsRoute,
      },
      {
        'icon': Icons.build,
        'title': 'Helpers',
        'description': 'Daily help staff',
        'color': AppColors.successGreen,
        'route': AppConstants.helpersRoute,
      },
      {
        'icon': Icons.campaign,
        'title': 'Notices',
        'description': 'Announcements',
        'color': AppColors.infoBlue,
        'route': AppConstants.noticeBoardRoute,
      },
      {
        'icon': Icons.person,
        'title': 'Users',
        'description': 'System users',
        'color': AppColors.primaryPurple,
        'route': AppConstants.usersRoute,
      },
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryPurpleSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.grid_view_rounded,
                  color: AppColors.primaryPurple,
                  size: isMobile ? 18 : 20,
                ),
              ),
              SizedBox(width: isMobile ? 12 : 16),
              Text(
                'Key Features',
                style: AppTextStyles.h3.copyWith(
                  fontSize: isMobile ? 18 : 24,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 24 : 32),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: childAspectRatio,
            ),
            itemCount: features.length,
            itemBuilder: (context, index) {
              final feature = features[index];
              return FadeSlideWidget(
                delay: AnimationConstants.cardStaggerDelay * (index + 1),
                direction: SlideDirection.up,
                child: _buildFeatureCard(
                  context,
                  icon: feature['icon'] as IconData,
                  title: feature['title'] as String,
                  description: feature['description'] as String,
                  color: feature['color'] as Color,
                  onTap: () => Navigator.of(context).pushNamed(feature['route'] as String),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isMobile = Responsive.isMobile(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    
    return _FeatureCard(
      icon: icon,
      title: title,
      description: description,
      color: color,
      isMobile: isMobile,
      isSmallScreen: isSmallScreen,
      onTap: onTap,
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final bool isMobile;
  final bool isSmallScreen;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.isMobile,
    required this.isSmallScreen,
    required this.onTap,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        if (!widget.isMobile) {
          setState(() => _isHovered = true);
        }
      },
      onExit: (_) {
        if (!widget.isMobile) {
          setState(() => _isHovered = false);
        }
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.identity()..translate(0.0, _isHovered ? -4.0 : 0.0),
          decoration: BoxDecoration(
            color: _isHovered ? AppColors.white : AppColors.backgroundLight.withOpacity(0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHovered
                  ? widget.color.withOpacity(0.3)
                  : Colors.transparent,
              width: 1,
            ),
            boxShadow: [
              if (_isHovered)
                BoxShadow(
                  color: widget.color.withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              else
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  size: widget.isMobile ? 24 : 32,
                  color: widget.color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.title,
                style: AppTextStyles.h4.copyWith(
                  fontSize: widget.isMobile ? 14 : 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (!widget.isSmallScreen) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    widget.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: widget.isMobile ? 11 : 12,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
