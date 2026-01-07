import 'package:flutter/material.dart';

class Responsive {
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;

  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= tabletBreakpoint;
  }

  static double getDrawerWidth(BuildContext context) {
    if (isMobile(context)) {
      return MediaQuery.of(context).size.width * 0.85;
    }
    return 280.0;
  }

  static int getStatCardsCrossAxisCount(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 3;
  }

  static EdgeInsets getScreenPadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.all(16.0);
    }
    return const EdgeInsets.all(24.0);
  }

  static double getCardSpacing(BuildContext context) {
    if (isMobile(context)) return 12.0;
    return 16.0;
  }

  /// Get safe area padding considering device insets
  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return EdgeInsets.only(
      top: mediaQuery.padding.top,
      bottom: mediaQuery.padding.bottom,
      left: mediaQuery.padding.left,
      right: mediaQuery.padding.right,
    );
  }

  /// Get responsive font size multiplier
  static double getFontScale(BuildContext context) {
    if (isMobile(context)) return 1.0;
    if (isTablet(context)) return 1.1;
    return 1.2;
  }

  /// Get grid column count for table cards
  static int getTableCardColumns(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 1; // Desktop uses table, not cards
  }

  /// Get card width for tablet grid
  static double? getCardWidth(BuildContext context) {
    if (isTablet(context)) {
      final width = MediaQuery.of(context).size.width;
      final padding = getScreenPadding(context);
      final availableWidth = width - padding.left - padding.right;
      return (availableWidth - 16) / 2; // 16 is gap between cards
    }
    return null; // Full width for mobile, table for desktop
  }

  /// Get responsive icon size
  static double getIconSize(BuildContext context, {double mobile = 20, double tablet = 24, double desktop = 24}) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }

  /// Get responsive spacing
  static double getSpacing(BuildContext context, {double mobile = 8, double tablet = 12, double desktop = 16}) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }

  /// Check if device is in landscape mode
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Get responsive max width for content
  static double? getMaxContentWidth(BuildContext context) {
    if (isDesktop(context)) {
      return 1400; // Max width for desktop content
    }
    return null; // No max width for mobile/tablet
  }
}

