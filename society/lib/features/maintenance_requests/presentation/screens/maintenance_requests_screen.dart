import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/permissions.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../../providers/maintenance_requests_provider.dart';
import '../../data/models/maintenance_request_model.dart';
import '../widgets/create_maintenance_request_dialog.dart';
import '../widgets/update_status_dialog.dart';

class MaintenanceRequestsScreen extends ConsumerStatefulWidget {
  const MaintenanceRequestsScreen({super.key});

  @override
  ConsumerState<MaintenanceRequestsScreen> createState() => _MaintenanceRequestsScreenState();
}

class _MaintenanceRequestsScreenState extends ConsumerState<MaintenanceRequestsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedStatus = 'all';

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

  List<MaintenanceRequestModel> _filterByStatus(List<MaintenanceRequestModel> requests, String status) {
    if (status == 'all') return requests;
    return requests.where((r) => r.status.value == status).toList();
  }

  int _getCountByStatus(List<MaintenanceRequestModel> requests, String status) {
    return _filterByStatus(requests, status).length;
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(maintenanceRequestsNotifierProvider);
    final user = ref.watch(authProvider);
    final userRole = Permissions.getUserRole(user);
    final isAdminOrReceptionist = userRole == UserRole.admin || userRole == UserRole.receptionist;
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);

    return requestsAsync.when(
      data: (allRequests) {
        // Filter requests for residents (only their flat)
        final requests = userRole == UserRole.resident && user?.flatNo != null
            ? allRequests.where((r) => r.flatNumber == user!.flatNo).toList()
            : allRequests;

        return Container(
          color: AppColors.backgroundLight,
          child: Column(
            children: [
              // Header
              Container(
                padding: padding,
                color: AppColors.white,
                child: isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Maintenance', style: AppTextStyles.h1),
                          const SizedBox(height: 4),
                          Text(
                            'Manage maintenance requests and service issues',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (isAdminOrReceptionist) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: CustomButton(
                                text: 'New Request',
                                icon: Icons.add,
                                onPressed: () => _showCreateDialog(context, ref, user?.name ?? 'Resident'),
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
                              Text('Maintenance', style: AppTextStyles.h1),
                              const SizedBox(height: 4),
                              Text(
                                'Manage maintenance requests and service issues',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          if (isAdminOrReceptionist)
                            CustomButton(
                              text: 'New Request',
                              icon: Icons.add,
                              onPressed: () => _showCreateDialog(context, ref, user?.name ?? 'Resident'),
                            ),
                        ],
                      ),
              ),
              
              // Tabs
              Container(
                color: AppColors.white,
                child: TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primaryPurple,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primaryPurple,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  padding: EdgeInsets.zero,
                  onTap: (index) {
                    setState(() {
                      switch (index) {
                        case 0:
                          _selectedStatus = 'all';
                          break;
                        case 1:
                          _selectedStatus = 'pending';
                          break;
                        case 2:
                          _selectedStatus = 'in-progress';
                          break;
                        case 3:
                          _selectedStatus = 'completed';
                          break;
                      }
                    });
                  },
                  tabs: [
                    Tab(text: 'All (${requests.length})'),
                    Tab(text: 'Pending (${_getCountByStatus(requests, 'pending')})'),
                    Tab(text: 'In Progress (${_getCountByStatus(requests, 'in-progress')})'),
                    Tab(text: 'Completed (${_getCountByStatus(requests, 'completed')})'),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildRequestsList(_filterByStatus(requests, 'all'), isAdminOrReceptionist, padding),
                    _buildRequestsList(_filterByStatus(requests, 'pending'), isAdminOrReceptionist, padding),
                    _buildRequestsList(_filterByStatus(requests, 'in-progress'), isAdminOrReceptionist, padding),
                    _buildRequestsList(_filterByStatus(requests, 'completed'), isAdminOrReceptionist, padding),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
        ),
      ),
      error: (error, stack) => ErrorStateWidget(
        message: _getErrorMessage(error),
        onRetry: () => ref.invalidate(maintenanceRequestsNotifierProvider),
      ),
    );
  }

  Widget _buildRequestsList(
    List<MaintenanceRequestModel> requests,
    bool isAdminOrReceptionist,
    EdgeInsets padding,
  ) {
    if (requests.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.build,
        title: 'No maintenance requests',
        message: _selectedStatus == 'all'
            ? 'All systems are running smoothly.'
            : 'No ${_selectedStatus.replaceAll('-', ' ')} requests',
      );
    }

    return ListView.builder(
      padding: padding,
      itemCount: requests.length,
      itemBuilder: (context, index) {
        return FadeInWidget(
          delay: Duration(milliseconds: index * 50),
          child: _buildRequestCard(requests[index], isAdminOrReceptionist),
        );
      },
    );
  }

  Widget _buildRequestCard(MaintenanceRequestModel request, bool isAdminOrReceptionist) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getStatusIcon(request.status),
                    size: 20,
                    color: _getStatusColor(request.status),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.title,
                        style: AppTextStyles.h3,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildBadge(
                            request.status.value,
                            _getStatusColor(request.status),
                          ),
                          _buildBadge(
                            '${request.priority.value} priority',
                            _getPriorityColor(request.priority),
                          ),
                          _buildBadge(
                            request.category.value,
                            AppColors.gray600,
                            isOutline: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          AppFormatters.dateShort(request.dateRequested),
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
            const SizedBox(height: 12),
            Text(
              request.description,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Requested by: ${request.requestedBy}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.home, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Flat: ${request.flatNumber}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
                if (request.assignedTo != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.assignment_ind, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        'Assigned to: ${request.assignedTo}',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
              ],
            ),
            if (isAdminOrReceptionist) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: CustomButton(
                  text: 'Update Status',
                  icon: Icons.edit,
                  type: ButtonType.secondary,
                  fullWidth: false,
                  onPressed: () => _showUpdateStatusDialog(context, ref, request),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color, {bool isOutline = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: isOutline ? Border.all(color: color, width: 1) : null,
      ),
      child: Text(
        text,
        style: AppTextStyles.bodySmall.copyWith(
          color: isOutline ? color : color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getStatusColor(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.pending:
        return AppColors.warningYellow;
      case MaintenanceStatus.inProgress:
        return AppColors.infoBlue;
      case MaintenanceStatus.completed:
        return AppColors.successGreen;
      case MaintenanceStatus.cancelled:
        return AppColors.errorRed;
    }
  }

  IconData _getStatusIcon(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.pending:
        return Icons.schedule;
      case MaintenanceStatus.inProgress:
        return Icons.build;
      case MaintenanceStatus.completed:
        return Icons.check_circle;
      case MaintenanceStatus.cancelled:
        return Icons.cancel;
    }
  }

  Color _getPriorityColor(MaintenancePriority priority) {
    switch (priority) {
      case MaintenancePriority.high:
        return AppColors.errorRed;
      case MaintenancePriority.medium:
        return AppColors.warningYellow;
      case MaintenancePriority.low:
        return AppColors.successGreen;
    }
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref, String userName) {
    showDialog(
      context: context,
      builder: (context) => CreateMaintenanceRequestDialog(
        requestedBy: userName,
        onCreated: () {
          // The notifier already calls loadRequests() after create, so no need to invalidate
          CustomSnackbar.show(
            context,
            message: 'Maintenance request created successfully!',
            type: SnackbarType.success,
          );
        },
      ),
    );
  }

  void _showUpdateStatusDialog(
    BuildContext context,
    WidgetRef ref,
    MaintenanceRequestModel request,
  ) {
    showDialog(
      context: context,
      builder: (context) => UpdateStatusDialog(
        request: request,
        onUpdated: () {
          // The notifier already calls loadRequests() after update, so no need to invalidate
          CustomSnackbar.show(
            context,
            message: 'Request status updated successfully!',
            type: SnackbarType.success,
          );
        },
      ),
    );
  }
  
  String _getErrorMessage(Object error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('authentication') || errorStr.contains('login')) {
      return 'Authentication error. Please check your login status.';
    } else if (errorStr.contains('network') || errorStr.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorStr.length > 100) {
      return '${errorStr.substring(0, 100)}...';
    }
    return error.toString();
  }
}

