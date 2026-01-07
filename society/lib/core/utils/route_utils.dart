/// Utility functions for extracting route parameters from route paths
class RouteUtils {
  /// Extract ID parameter from a route path
  /// Handles both `/residents/:id/edit` and `/residents/123/edit` formats
  /// Returns null if ID cannot be extracted
  static String? extractIdFromPath(String route, String routePattern) {
    try {
      final uri = Uri.parse(route);
      final pathSegments = uri.pathSegments;
      
      // Parse the pattern to understand structure
      final patternSegments = routePattern.split('/').where((s) => s.isNotEmpty).toList();
      
      // Find the index of :id or :vendorId in pattern
      final idIndex = patternSegments.indexWhere((s) => s.startsWith(':'));
      
      if (idIndex == -1 || idIndex >= pathSegments.length) {
        return null;
      }
      
      return pathSegments[idIndex];
    } catch (e) {
      return null;
    }
  }
  
  /// Extract resident ID from edit route
  /// Example: `/residents/123/edit` -> `123`
  static String? extractResidentId(String route) {
    return extractIdFromPath(route, '/residents/:id/edit');
  }
  
  /// Extract vendor ID from view route
  /// Example: `/vendors/123` -> `123`
  static String? extractVendorId(String route) {
    return extractIdFromPath(route, '/vendors/:id');
  }
  
  /// Extract vendor ID from create invoice route
  /// Example: `/vendors/123/create-invoice` -> `123`
  static String? extractVendorIdFromInvoiceRoute(String route) {
    return extractIdFromPath(route, '/vendors/:vendorId/create-invoice');
  }
  
  /// Check if a route matches a pattern (supports :param placeholders)
  /// Example: matchesPattern('/residents/123/edit', '/residents/:id/edit') -> true
  static bool matchesPattern(String route, String pattern) {
    try {
      final uri = Uri.parse(route);
      final pathSegments = uri.pathSegments;
      final patternSegments = pattern.split('/').where((s) => s.isNotEmpty).toList();
      
      if (pathSegments.length != patternSegments.length) {
        return false;
      }
      
      for (int i = 0; i < patternSegments.length; i++) {
        final patternSegment = patternSegments[i];
        final pathSegment = pathSegments[i];
        
        // If pattern segment is a parameter (:id, :vendorId, etc.), skip comparison
        if (patternSegment.startsWith(':')) {
          continue;
        }
        
        // Otherwise, segments must match exactly
        if (patternSegment != pathSegment) {
          return false;
        }
      }
      
      return true;
    } catch (e) {
      return false;
    }
  }
}

