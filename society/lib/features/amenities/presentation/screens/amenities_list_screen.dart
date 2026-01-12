import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../../../shared/widgets/animations/fade_in_widget.dart';
import '../widgets/add_amenity_dialog.dart';
import '../../providers/amenities_provider.dart';
import '../../data/models/amenity_model.dart';
import 'amenity_detail_screen.dart';

class AmenitiesListScreen extends ConsumerWidget {
  const AmenitiesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amenitiesAsync = ref.watch(amenitiesNotifierProvider);
    final padding = Responsive.getScreenPadding(context);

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
                    Text('Amenities', style: AppTextStyles.h1),
                    const SizedBox(height: 4),
                    Text(
                      'Book and manage society amenities',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                CustomButton(
                  text: 'Add Amenity',
                  icon: Icons.add,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const AddAmenityDialog(),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Amenities Grid
            amenitiesAsync.when(
              data: (amenities) {
                if (amenities.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(48.0),
                      child: Column(
                        children: [
                          Icon(Icons.pool, size: 64, color: AppColors.textSecondary),
                          const SizedBox(height: 16),
                          Text(
                            'No amenities found',
                            style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.isDesktop(context) ? 4 : (Responsive.isTablet(context) ? 2 : 1),
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: amenities.length,
                  itemBuilder: (context, index) {
                    final amenity = amenities[index];
                    return FadeInWidget(
                      delay: Duration(milliseconds: index * 50),
                      child: _buildAmenityCard(context, amenity),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => ErrorStateWidget(
                message: error.toString(),
                onRetry: () => ref.refresh(amenitiesNotifierProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenityCard(BuildContext context, AmenityModel amenity) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AmenityDetailScreen(amenity: amenity),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image or Placeholder
            Expanded(
              flex: 3,
              child: Container(
                color: AppColors.primaryPurple.withOpacity(0.1),
                child: amenity.images.isNotEmpty
                    ? Image.network(
                        amenity.images.first,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image_not_supported, size: 48, color: AppColors.textSecondary)),
                      )
                    : const Center(
                        child: Icon(Icons.pool, size: 64, color: AppColors.primaryPurple),
                      ),
              ),
            ),
            
            // Content
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            amenity.name,
                            style: AppTextStyles.h3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildStatusBadge(amenity.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      amenity.description,
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Max: ${amenity.maxOccupancy}',
                          style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          amenity.bookingFee > 0 ? '\$${amenity.bookingFee}/hr' : 'Free',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(AmenityStatus status) {
    Color color;
    switch (status) {
      case AmenityStatus.available:
        color = AppColors.successGreen;
        break;
      case AmenityStatus.maintenance:
        color = AppColors.warningYellow;
        break;
      case AmenityStatus.closed:
        color = AppColors.errorRed;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toString().split('.').last.toUpperCase(),
        style: AppTextStyles.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }
}
