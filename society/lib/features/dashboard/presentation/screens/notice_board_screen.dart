import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/statistics_card.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/responsive_statistics_grid.dart';
import '../../../../shared/widgets/animations/shimmer_loading.dart';
import '../../../../shared/widgets/animated_dialog.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/permissions.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../data/models/notice_model.dart';
import '../../providers/notices_provider.dart';
import 'add_notice_screen.dart';
import 'edit_notice_screen.dart';
import 'view_notice_screen.dart';

class NoticeBoardScreen extends ConsumerStatefulWidget {
  const NoticeBoardScreen({super.key});

  @override
  ConsumerState<NoticeBoardScreen> createState() => _NoticeBoardScreenState();
}

class _NoticeBoardScreenState extends ConsumerState<NoticeBoardScreen> {
  String _searchQuery = '';

  Color _getPriorityColor(NoticePriority priority) {
    switch (priority) {
      case NoticePriority.high:
        return AppColors.errorRed;
      case NoticePriority.medium:
        return AppColors.warningYellow;
      case NoticePriority.low:
        return AppColors.successGreen;
    }
  }

  Color _getCategoryColor(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.emergency:
        return AppColors.errorRed;
      case NoticeCategory.maintenance:
        return AppColors.infoBlue;
      case NoticeCategory.event:
        return AppColors.primaryPurple;
      case NoticeCategory.general:
        return AppColors.textSecondary;
    }
  }

  String _getPriorityLabel(NoticePriority priority) {
    switch (priority) {
      case NoticePriority.high:
        return 'High';
      case NoticePriority.medium:
        return 'Medium';
      case NoticePriority.low:
        return 'Low';
    }
  }

  String _getCategoryLabel(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.general:
        return 'General';
      case NoticeCategory.maintenance:
        return 'Maintenance';
      case NoticeCategory.event:
        return 'Event';
      case NoticeCategory.emergency:
        return 'Emergency';
    }
  }

  Future<void> _deleteNotice(String id, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AnimatedAlertDialog(
        title: 'Delete Notice',
        content: Text('Are you sure you want to delete "$title"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.errorRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(noticesNotifierProvider.notifier).deleteNotice(id);
        if (mounted) {
          CustomSnackbar.show(
            context,
            message: 'Notice deleted successfully',
            type: SnackbarType.success,
          );
        }
      } catch (e) {
        if (mounted) {
          CustomSnackbar.show(
            context,
            message: 'Error deleting notice: ${e.toString()}',
            type: SnackbarType.error,
          );
        }
      }
    }
  }

  Future<void> _archiveNotice(String id, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AnimatedAlertDialog(
        title: 'Archive Notice',
        content: Text('Are you sure you want to archive "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryPurple,
            ),
            child: const Text('Archive'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(noticesNotifierProvider.notifier).archiveNotice(id);
        if (mounted) {
          CustomSnackbar.show(
            context,
            message: 'Notice archived successfully',
            type: SnackbarType.success,
          );
        }
      } catch (e) {
        if (mounted) {
          CustomSnackbar.show(
            context,
            message: 'Error archiving notice: ${e.toString()}',
            type: SnackbarType.error,
          );
        }
      }
    }
  }

  IconData _getCategoryIcon(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.maintenance:
        return Icons.build;
      case NoticeCategory.event:
        return Icons.calendar_today;
      case NoticeCategory.emergency:
        return Icons.warning;
      case NoticeCategory.general:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final noticesAsync = ref.watch(noticesNotifierProvider);
    final user = ref.watch(authProvider);
    final userRole = Permissions.getUserRole(user);
    final canAddNotice = Permissions.canAddNotice(userRole);
    final canDeleteNotice = Permissions.canDelete(userRole, 'notices');
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

    return noticesAsync.when(
      data: (notices) {
        final thisMonth = notices.where((n) {
          final now = DateTime.now();
          return n.createdAt.month == now.month && n.createdAt.year == now.year;
        }).length;
        final highPriority = notices.where((n) => n.priority == NoticePriority.high).length;
        
        // Filter notices based on search query
        final filteredNotices = _searchQuery.isEmpty
            ? notices
            : notices.where((n) {
                final query = _searchQuery.toLowerCase();
                return n.title.toLowerCase().contains(query) ||
                    n.content.toLowerCase().contains(query) ||
                    n.author.toLowerCase().contains(query) ||
                    _getCategoryLabel(n.category).toLowerCase().contains(query);
              }).toList();
        
        return Container(
          color: AppColors.backgroundLight,
          child: SingleChildScrollView(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notice Board', style: AppTextStyles.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Manage and publish notices for residents',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (canAddNotice) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: CustomButton(
                                text: 'Create Notice',
                                icon: Icons.add,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const AddNoticeScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Notice Board', style: AppTextStyles.h1),
                              const SizedBox(height: 4),
                              Text(
                                'Manage and publish notices for residents',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          if (canAddNotice)
                            CustomButton(
                              text: 'Create Notice',
                              icon: Icons.add,
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AddNoticeScreen(),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                const SizedBox(height: 24),
                
                // Statistics Cards
                ResponsiveStatisticsGrid(
                  children: [
                    StatisticsCard(
                      title: 'Total Notices',
                      value: '${notices.length}',
                      subtitle: 'All notices',
                      borderColor: AppColors.primaryPurple,
                      valueColor: AppColors.primaryPurple,
                      icon: Icons.campaign,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'This Month',
                      value: '$thisMonth',
                      subtitle: 'Notices this month',
                      borderColor: AppColors.infoBlue,
                      valueColor: AppColors.infoBlue,
                      icon: Icons.calendar_today,
                      showTrend: true,
                    ),
                    StatisticsCard(
                      title: 'High Priority',
                      value: '$highPriority',
                      subtitle: 'High priority notices',
                      borderColor: AppColors.errorRed,
                      valueColor: AppColors.errorRed,
                      icon: Icons.priority_high,
                      showTrend: true,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Search
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search notices by title, content, author, or category...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 24),
                
                // Notices Cards (matching web app layout)
                filteredNotices.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.campaign,
                        title: 'No notices found',
                        message: _searchQuery.isEmpty
                            ? 'Create your first notice to get started'
                            : 'Try adjusting your search query',
                      )
                    : Column(
                        children: filteredNotices.map((notice) {
                          final categoryIcon = _getCategoryIcon(notice.category);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(color: AppColors.borderLight),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header with icon, title, and badges
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryPurple.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          categoryIcon,
                                          size: 20,
                                          color: AppColors.primaryPurple,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              notice.title,
                                              style: AppTextStyles.h4,
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: _getPriorityColor(notice.priority).withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    '${_getPriorityLabel(notice.priority)} priority',
                                                    style: TextStyle(
                                                      color: _getPriorityColor(notice.priority),
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: _getCategoryColor(notice.category).withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(4),
                                                    border: Border.all(
                                                      color: _getCategoryColor(notice.category).withOpacity(0.3),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    _getCategoryLabel(notice.category),
                                                    style: TextStyle(
                                                      color: _getCategoryColor(notice.category),
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Date and author info
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
                                              const SizedBox(width: 4),
                                              Text(
                                                AppFormatters.date(notice.date),
                                                style: AppTextStyles.bodySmall.copyWith(
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.person, size: 14, color: AppColors.textSecondary),
                                              const SizedBox(width: 4),
                                              Text(
                                                notice.author,
                                                style: AppTextStyles.bodySmall.copyWith(
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  // Content
                                  Text(
                                    notice.content,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Action buttons
                                  if (canAddNotice || canDeleteNotice)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        if (canAddNotice)
                                          TextButton.icon(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => EditNoticeScreen(notice: notice),
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.edit, size: 16),
                                            label: const Text('Edit'),
                                            style: TextButton.styleFrom(
                                              foregroundColor: AppColors.primaryPurple,
                                            ),
                                          ),
                                        if (canAddNotice && canDeleteNotice)
                                          const SizedBox(width: 8),
                                        if (canDeleteNotice) ...[
                                          TextButton.icon(
                                            onPressed: () => _archiveNotice(notice.id, notice.title),
                                            icon: const Icon(Icons.archive, size: 16),
                                            label: const Text('Archive'),
                                            style: TextButton.styleFrom(
                                              foregroundColor: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton.icon(
                                            onPressed: () => _deleteNotice(notice.id, notice.title),
                                            icon: const Icon(Icons.delete, size: 16),
                                            label: const Text('Delete'),
                                            style: TextButton.styleFrom(
                                              foregroundColor: AppColors.errorRed,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ],
            ),
          ),
        );
      },
      loading: () => Container(
        color: AppColors.backgroundLight,
        child: SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerLoading(width: 200, height: 32),
              const SizedBox(height: 24),
              ResponsiveStatisticsGrid(
                children: List.generate(3, (index) => const ShimmerLoading(width: double.infinity, height: 120)),
              ),
            ],
          ),
        ),
      ),
      error: (error, stack) => ErrorStateWidget(
        message: error.toString(),
        onRetry: () => ref.refresh(noticesNotifierProvider),
      ),
    );
  }
}
