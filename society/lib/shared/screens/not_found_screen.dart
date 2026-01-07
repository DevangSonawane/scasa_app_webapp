import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/animations/fade_in_widget.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInWidget(
                delay: const Duration(milliseconds: 100),
                child: Text(
                  '404',
                  style: AppTextStyles.h1.copyWith(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryPurple,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FadeInWidget(
                delay: const Duration(milliseconds: 200),
                child: Text(
                  'Page Not Found',
                  style: AppTextStyles.h2,
                ),
              ),
              const SizedBox(height: 8),
              FadeInWidget(
                delay: const Duration(milliseconds: 300),
                child: Text(
                  "The page you're looking for doesn't exist or may have been moved.",
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),
              FadeInWidget(
                delay: const Duration(milliseconds: 400),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomButton(
                      text: 'Return Home',
                      icon: Icons.home,
                      onPressed: () {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppConstants.dashboardRoute,
                          (route) => false,
                        );
                      },
                    ),
                    const SizedBox(width: 16),
                    CustomButton(
                      text: 'Go Back',
                      icon: Icons.arrow_back,
                      onPressed: () => Navigator.of(context).pop(),
                      type: ButtonType.secondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

