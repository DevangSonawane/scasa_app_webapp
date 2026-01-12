import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/services/search_service.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../features/residents/providers/residents_provider.dart';
import '../../../../features/residents/data/models/resident_model.dart';
import '../../../../features/vendors/providers/vendors_provider.dart';
import '../../../../features/vendors/data/models/vendor_model.dart';
import '../../../../features/complaints/providers/complaints_provider.dart';
import '../../../../features/complaints/data/models/complaint_model.dart';
import '../../../../features/permissions/providers/permissions_provider.dart';
import '../../../../features/permissions/data/models/permission_model.dart';
import '../../../../features/helpers/providers/helpers_provider.dart';
import '../../../../features/helpers/data/models/helper_model.dart';
import '../../../../features/users/providers/users_provider.dart';
import '../../../../features/auth/data/models/user_model.dart';
import '../../../../features/dashboard/providers/notices_provider.dart';
import '../../../../features/dashboard/data/models/notice_model.dart';

class SearchResultsScreen extends ConsumerStatefulWidget {
  final String query;

  const SearchResultsScreen({
    super.key,
    required this.query,
  });

  @override
  ConsumerState<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  late String _searchQuery;

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.query;
  }

  void _navigateToResult(SearchResult result) {
    if (result.route != null) {
      String route = result.route!;
      Object? arguments;

      // Handle specific routes with IDs
      if (result.type == 'resident' && result.data?['residentId'] != null) {
        route = '${AppConstants.residentsRoute}/${result.data!['residentId']}';
      } else if (result.type == 'visitor' && result.data?['visitorId'] != null) {
        route = '${AppConstants.visitorsRoute}/${result.data!['visitorId']}';
      } else if (result.type == 'vendor' && result.data?['vendorId'] != null) {
        route = '${AppConstants.vendorsRoute}/${result.data!['vendorId']}';
      } else if (result.type == 'user' && result.data?['userId'] != null) {
        route = '${AppConstants.usersRoute}/${result.data!['userId']}';
      } else if (result.type == 'transaction' && result.data?['transactionId'] != null) {
        route = AppConstants.transactionDetailRoute.replaceAll(':id', result.data!['transactionId']);
      }
      
      // Navigate
      Navigator.pushNamed(context, route, arguments: arguments);
    }
  }

  @override
  Widget build(BuildContext context) {
    final residentsAsync = ref.watch(residentsNotifierProvider);
    final vendorsAsync = ref.watch(vendorsNotifierProvider);
    final complaintsAsync = ref.watch(complaintsNotifierProvider);
    final permissionsAsync = ref.watch(permissionsNotifierProvider);
    final helpersAsync = ref.watch(helpersNotifierProvider);
    final usersAsync = ref.watch(usersNotifierProvider);
    final noticesAsync = ref.watch(noticesNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          autofocus: true,
          style: AppTextStyles.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Search...',
            border: InputBorder.none,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.primaryPurple),
            onPressed: () {
              // Search is already happening on change
            },
          ),
        ],
      ),
      body: _buildSearchResults(
        residentsAsync,
        vendorsAsync,
        complaintsAsync,
        permissionsAsync,
        helpersAsync,
        usersAsync,
        noticesAsync,
      ),
    );
  }
  
  Widget _buildSearchResults(
    AsyncValue<List<ResidentModel>> residentsAsync,
    AsyncValue<List<VendorModel>> vendorsAsync,
    AsyncValue<List<ComplaintModel>> complaintsAsync,
    AsyncValue<List<PermissionModel>> permissionsAsync,
    AsyncValue<List<HelperModel>> helpersAsync,
    AsyncValue<List<UserModel>> usersAsync,
    AsyncValue<List<NoticeModel>> noticesAsync,
  ) {
    // Check for any errors first
    if (residentsAsync.hasError) {
      return ErrorStateWidget(
        message: _getErrorMessage(residentsAsync.error!),
        onRetry: () => ref.invalidate(residentsNotifierProvider),
      );
    }
    if (vendorsAsync.hasError) {
      return ErrorStateWidget(
        message: _getErrorMessage(vendorsAsync.error!),
        onRetry: () => ref.invalidate(vendorsNotifierProvider),
      );
    }
    if (complaintsAsync.hasError) {
      return ErrorStateWidget(
        message: _getErrorMessage(complaintsAsync.error!),
        onRetry: () => ref.invalidate(complaintsNotifierProvider),
      );
    }
    if (permissionsAsync.hasError) {
      return ErrorStateWidget(
        message: _getErrorMessage(permissionsAsync.error!),
        onRetry: () => ref.invalidate(permissionsNotifierProvider),
      );
    }
    if (helpersAsync.hasError) {
      return ErrorStateWidget(
        message: _getErrorMessage(helpersAsync.error!),
        onRetry: () => ref.invalidate(helpersNotifierProvider),
      );
    }
    if (usersAsync.hasError) {
      return ErrorStateWidget(
        message: _getErrorMessage(usersAsync.error!),
        onRetry: () => ref.invalidate(usersNotifierProvider),
      );
    }
    if (noticesAsync.hasError) {
      return ErrorStateWidget(
        message: _getErrorMessage(noticesAsync.error!),
        onRetry: () => ref.invalidate(noticesNotifierProvider),
      );
    }
    
    // Check if any are loading
    if (residentsAsync.isLoading || 
        vendorsAsync.isLoading || 
        complaintsAsync.isLoading || 
        permissionsAsync.isLoading || 
        helpersAsync.isLoading || 
        usersAsync.isLoading || 
        noticesAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    // All loaded, extract data
    final residents = residentsAsync.value ?? <ResidentModel>[];
    final vendors = vendorsAsync.value ?? <VendorModel>[];
    final complaints = complaintsAsync.value ?? <ComplaintModel>[];
    final permissions = permissionsAsync.value ?? <PermissionModel>[];
    final helpers = helpersAsync.value ?? <HelperModel>[];
    final users = usersAsync.value ?? <UserModel>[];
    final notices = noticesAsync.value ?? <NoticeModel>[];
    
    final results = SearchService.searchAll(
      query: _searchQuery,
      residents: residents.isNotEmpty ? residents : null,
      vendors: vendors.isNotEmpty ? vendors : null,
      complaints: complaints.isNotEmpty ? complaints : null,
      permissions: permissions.isNotEmpty ? permissions : null,
      helpers: helpers.isNotEmpty ? helpers : null,
      users: users.isNotEmpty ? users : null,
      notices: notices.isNotEmpty ? notices : null,
    );

    if (_searchQuery.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Start typing to search',
              style: AppTextStyles.h3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'No results found',
              style: AppTextStyles.h3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];
        return FadeInWidget(
          delay: Duration(milliseconds: index * 50),
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryPurple.withOpacity(0.1),
                child: Icon(
                  SearchService.getTypeIcon(result.type),
                  color: AppColors.primaryPurple,
                ),
              ),
              title: Text(
                result.title,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    result.subtitle,
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPurple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      SearchService.getTypeLabel(result.type),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primaryPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
              onTap: () => _navigateToResult(result),
            ),
          ),
        );
      },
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

