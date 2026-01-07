import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';

/// Reusable template for detail pages with responsive layout
class DetailPageTemplate extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget>? actions;
  final Widget? bottomActionBar;
  final bool showBackButton;
  final VoidCallback? onBack;

  const DetailPageTemplate({
    super.key,
    required this.title,
    required this.content,
    this.actions,
    this.bottomActionBar,
    this.showBackButton = true,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.getScreenPadding(context);
    final safeAreaPadding = Responsive.getSafeAreaPadding(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: onBack ?? () => Navigator.of(context).pop(),
              )
            : null,
        title: Text(
          title,
          style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
        ),
        actions: !isMobile && actions != null ? actions : null,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.borderLight,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: padding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.getMaxContentWidth(context) ?? double.infinity,
                  ),
                  child: content,
                ),
              ),
            ),
            if (isMobile && bottomActionBar != null)
              Container(
                padding: EdgeInsets.only(
                  left: padding.left,
                  right: padding.right,
                  top: 12,
                  bottom: safeAreaPadding.bottom + 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: bottomActionBar!,
              ),
          ],
        ),
      ),
      floatingActionButton: isMobile && actions != null && actions!.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                // Show action sheet
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (context) => Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: actions!.map((action) => action).toList(),
                    ),
                  ),
                );
              },
              backgroundColor: AppColors.primaryPurple,
              icon: const Icon(Icons.more_vert, color: Colors.white),
              label: const Text('Actions', style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }
}

/// Section card for organizing detail page content
class DetailSection extends StatelessWidget {
  final String? title;
  final IconData? icon;
  final List<Widget> children;
  final EdgeInsets? padding;

  const DetailSection({
    super.key,
    this.title,
    this.icon,
    required this.children,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final sectionPadding = padding ?? EdgeInsets.all(isMobile ? 16.0 : 24.0);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: sectionPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null || icon != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: AppColors.primaryPurple),
                    const SizedBox(width: 8),
                  ],
                  if (title != null)
                    Text(
                      title!,
                      style: AppTextStyles.h3,
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Info row widget for displaying key-value pairs
class DetailInfoRow extends StatelessWidget {
  final String label;
  final Widget value;
  final bool isHighlighted;

  const DetailInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12.0 : 16.0),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                DefaultTextStyle(
                  style: isHighlighted
                      ? AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryPurple,
                        )
                      : AppTextStyles.bodyMedium,
                  child: value,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 150,
                  child: Text(
                    label,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: DefaultTextStyle(
                    style: isHighlighted
                        ? AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryPurple,
                          )
                        : AppTextStyles.bodyMedium,
                    child: value,
                  ),
                ),
              ],
            ),
    );
  }
}

