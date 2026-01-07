import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import 'animations/fade_slide_widget.dart';
import '../../core/constants/animation_constants.dart';

/// Universal clickable table widget with responsive layouts
/// Mobile: Card-based vertical list
/// Tablet: 2-column grid of cards
/// Desktop: Full table with hover effects
class ClickableTableWidget<T> extends StatelessWidget {
  final List<String> columns;
  final List<T> data;
  final List<DataCell> Function(BuildContext context, T item, int index) buildTableCells;
  final Widget Function(BuildContext context, T item, int index) buildCardContent;
  final void Function(T item, int index)? onItemTap;
  final Widget? Function(int index)? trailingBuilder;
  final Widget? emptyWidget;
  final String? emptyMessage;
  final bool isLoading;
  final Widget? loadingWidget;

  const ClickableTableWidget({
    super.key,
    required this.columns,
    required this.data,
    required this.buildTableCells,
    required this.buildCardContent,
    this.onItemTap,
    this.trailingBuilder,
    this.emptyWidget,
    this.emptyMessage,
    this.isLoading = false,
    this.loadingWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return loadingWidget ?? _buildLoadingState(context);
    }

    if (data.isEmpty) {
      return emptyWidget ?? _buildEmptyState(context);
    }

    final isMobile = Responsive.isMobile(context);
    final isTablet = Responsive.isTablet(context);

    if (isMobile) {
      return _buildMobileView(context);
    } else if (isTablet) {
      return _buildTabletView(context);
    } else {
      return _buildDesktopView(context);
    }
  }

  /// Mobile: Vertical card list
  Widget _buildMobileView(BuildContext context) {
    return Column(
      children: data.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;

        return FadeSlideWidget(
          delay: Duration(milliseconds: 50 * index),
          direction: SlideDirection.up,
          child: Padding(
            padding: EdgeInsets.only(bottom: Responsive.getCardSpacing(context)),
            child: _buildClickableCard(
              context: context,
              item: item,
              index: index,
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Tablet: 2-column grid
  Widget _buildTabletView(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      itemCount: data.length,
      itemBuilder: (context, index) {
        return FadeSlideWidget(
          delay: Duration(milliseconds: 50 * index),
          direction: SlideDirection.up,
          child: _buildClickableCard(
            context: context,
            item: data[index],
            index: index,
          ),
        );
      },
    );
  }

  /// Desktop: Full table
  Widget _buildDesktopView(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderLight),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: MediaQuery.of(context).size.width - 48,
            ),
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(AppColors.gray100),
              dataRowColor: MaterialStateProperty.resolveWith<Color>(
                (Set<MaterialState> states) {
                  if (states.contains(MaterialState.hovered)) {
                    return AppColors.gray50;
                  }
                  if (states.contains(MaterialState.selected)) {
                    return AppColors.primaryPurple.withOpacity(0.1);
                  }
                  return AppColors.white;
                },
              ),
              columns: columns.map((column) {
                return DataColumn(
                  label: Text(
                    column,
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
              rows: data.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;

                return DataRow(
                  onSelectChanged: onItemTap != null
                      ? (_) => onItemTap!(item, index)
                      : null,
                  cells: [
                    ...buildTableCells(context, item, index),
                    if (trailingBuilder != null)
                      DataCell(trailingBuilder!(index) ?? const SizedBox()),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  /// Build clickable card for mobile/tablet
  Widget _buildClickableCard({
    required BuildContext context,
    required T item,
    required int index,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        onTap: onItemTap != null ? () => onItemTap!(item, index) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildCardContent(context, item, index),
              if (trailingBuilder != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: trailingBuilder!(index) ?? const SizedBox(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Loading state
  Widget _buildLoadingState(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
          ),
        ),
      ),
    );
  }

  /// Empty state
  Widget _buildEmptyState(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 64,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: 16),
              Text(
                emptyMessage ?? 'No data available',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
