class AppConstants {
  // App Information
  static const String appName = 'SCASA';
  static const String appTagline = 'Society Comprehensive Administrative Solution Application';
  
  // Navigation Routes
  static const String loginRoute = '/login';
  static const String signupRoute = '/signup';
  static const String dashboardRoute = '/dashboard';
  static const String residentsRoute = '/residents';
  static const String createResidentRoute = '/residents/create';
  static const String viewResidentRoute = '/residents/:id';
  static const String editResidentRoute = '/residents/:id/edit';
  static const String visitorsRoute = '/visitors';
  static const String createVisitorRoute = '/visitors/create';
  static const String editVisitorRoute = '/visitors/:id/edit';
  static const String parkingRoute = '/parking';
  static const String amenitiesRoute = '/amenities';
  static const String amenityDetailRoute = '/amenities/:id';
  static const String bookAmenityRoute = '/amenities/:id/book';
  static const String securityRoute = '/security';
  static const String maintenanceRequestsRoute = '/maintenance';
  static const String financeRoute = '/finance';
  static const String transactionDetailRoute = '/finance/transaction/:id';
  static const String complaintsRoute = '/complaints';
  static const String permissionsRoute = '/permissions';
  static const String vendorsRoute = '/vendors';
  static const String viewVendorRoute = '/vendors/:id';
  static const String editVendorRoute = '/vendors/:id/edit';
  static const String createVendorRoute = '/vendors/create';
  static const String createVendorInvoiceRoute = '/vendors/:vendorId/create-invoice';
  static const String helpersRoute = '/helpers';
  static const String expensesChargesRoute = '/expenses-charges';
  static const String depositRenovationRoute = '/expenses-charges/deposit-renovation';
  static const String societyOwnedRoomRoute = '/expenses-charges/society-owned-room';
  static const String noticeBoardRoute = '/notice-board';
  static const String usersRoute = '/users';
  static const String viewUserRoute = '/users/:id';
  static const String editUserRoute = '/users/:id/edit';
  static const String createUserRoute = '/users/create';
  static const String settingsRoute = '/settings';
  static const String profileRoute = '/profile';
  static const String searchRoute = '/search';
  
  // Mock User Credentials
  static const String mockEmail = 'happyvalleyadmin@scasa.pro';
  static const String mockPassword = 'HPAdmin@123';
  
  // Dimensions
  static const double drawerWidth = 280.0;
  static const double headerHeight = 64.0;
  static const double cardBorderRadius = 8.0; // Match web app (was 12.0)
  static const double buttonBorderRadius = 8.0;
  static const double inputBorderRadius = 6.0; // Match web app (was 8.0)
  
  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
}

