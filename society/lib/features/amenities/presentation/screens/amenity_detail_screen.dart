import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../data/models/amenity_model.dart';
import 'book_amenity_screen.dart';

class AmenityDetailScreen extends ConsumerWidget {
  final AmenityModel amenity;

  const AmenityDetailScreen({super.key, required this.amenity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(amenity.name),
              background: amenity.images.isNotEmpty
                  ? Image.network(
                      amenity.images.first,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: AppColors.primaryPurple.withOpacity(0.1),
                      child: const Center(
                        child: Icon(Icons.pool, size: 80, color: AppColors.primaryPurple),
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Details', style: AppTextStyles.h2),
                      _buildStatusBadge(amenity.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    amenity.description,
                    style: AppTextStyles.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  
                  // Info Grid
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.5,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    children: [
                      _buildInfoTile(Icons.location_on, 'Location', amenity.location),
                      _buildInfoTile(Icons.people, 'Capacity', '${amenity.maxOccupancy} people'),
                      _buildInfoTile(Icons.attach_money, 'Price', amenity.bookingFee > 0 ? '\$${amenity.bookingFee}/hr' : 'Free'),
                      _buildInfoTile(Icons.schedule, 'Hours', '9:00 AM - 10:00 PM'), // Placeholder
                    ],
                  ),

                  if (amenity.rules != null) ...[
                    const SizedBox(height: 32),
                    Text('Rules', style: AppTextStyles.h2),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.warningYellow.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.warningYellow.withOpacity(0.3)),
                      ),
                      child: Text(
                        amenity.rules!,
                        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.gray800),
                      ),
                    ),
                  ],

                  const SizedBox(height: 48),
                  CustomButton(
                    text: 'Book Now',
                    onPressed: amenity.status == AmenityStatus.available
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookAmenityScreen(amenity: amenity),
                              ),
                            );
                          }
                        : null,
                    fullWidth: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primaryPurple, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
              Text(value, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toString().split('.').last.toUpperCase(),
        style: AppTextStyles.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
