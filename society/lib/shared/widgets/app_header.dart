import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/constants/animation_constants.dart';
import 'animations/fade_in_widget.dart';
import 'animated_dialog.dart';
import '../../features/notifications/providers/notifications_provider.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../core/constants/app_constants.dart';

class AppHeader extends ConsumerWidget {
  final VoidCallback onMenuTap;
  final String? searchHint;
  final Function(String)? onSearchChanged;

  const AppHeader({
    super.key,
    required this.onMenuTap,
    this.searchHint,
    this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCountAsync = ref.watch(unreadNotificationsCountProvider);
    final notificationCount = unreadCountAsync.valueOrNull ?? 0;
    final isMobile = Responsive.isMobile(context);
    
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.9), // Glass effect
        border: const Border(
          bottom: BorderSide(color: AppColors.borderLight, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        top: true,
        bottom: false,
        child: Container(
          height: AppConstants.headerHeight,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? AppConstants.paddingSmall : AppConstants.paddingMedium,
            vertical: 8,
          ),
          child: Row(
            children: [
              // Menu Toggle (Left side)
              FadeInWidget(
                delay: const Duration(milliseconds: 100),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onMenuTap,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      child: const Icon(
                        Icons.menu_rounded,
                        color: AppColors.textPrimary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
              
              // Spacer to push items to the right
              if (!isMobile) ...[
                const SizedBox(width: AppConstants.paddingMedium),
                // Search Bar (Desktop/Tablet)
                Expanded(
                  child: FadeInWidget(
                    delay: const Duration(milliseconds: 200),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: searchHint ?? 'Search Vendor Name and Resident Name...',
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textTertiary),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(color: AppColors.primaryPurple, width: 1),
                          ),
                          filled: true,
                          fillColor: AppColors.backgroundLight,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 0, // Center text vertically
                          ),
                        ),
                        onChanged: onSearchChanged,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                const Spacer(),
              ],
              
              // Right side items (Notifications and User Profile)
              if (!isMobile)
                const SizedBox(width: AppConstants.paddingMedium),
              
              const SizedBox(width: 8),
              
              // Search Icon (mobile only - right side)
              if (isMobile) ...[
                const Spacer(),
                FadeInWidget(
                  delay: const Duration(milliseconds: 200),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppConstants.searchRoute,
                          arguments: '',
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          Icons.search,
                          color: AppColors.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              
              // Notifications
              FadeInWidget(
                delay: const Duration(milliseconds: 300),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationsScreen(),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.notifications_outlined,
                            color: AppColors.textPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    if (notificationCount > 0)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: const BoxDecoration(
                            color: AppColors.primaryPurple,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Center(
                            child: Text(
                              notificationCount > 9 ? '9+' : '$notificationCount',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              // User Profile
              FadeInWidget(
                delay: const Duration(milliseconds: 400),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, AppConstants.profileRoute);
                    },
                    child: CircleAvatar(
                        radius: isMobile ? 18 : 20,
                        backgroundColor: AppColors.primaryPurple,
                        child: Text(
                          'HV',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: isMobile ? 12 : 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
