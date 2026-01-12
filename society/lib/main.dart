import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/constants/app_constants.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/signup_screen.dart';
import 'features/auth/providers/auth_provider.dart';
import 'shared/widgets/app_drawer.dart';
import 'shared/widgets/app_header.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/residents/presentation/screens/residents_list_screen.dart';
import 'features/residents/presentation/screens/create_resident_screen.dart';
import 'features/residents/presentation/screens/resident_profile_screen.dart';
import 'core/utils/permissions.dart';
import 'features/finance/presentation/screens/transaction_detail_screen.dart';
import 'features/maintenance_requests/presentation/screens/maintenance_requests_screen.dart';
import 'features/finance/presentation/screens/finance_screen.dart';
import 'features/complaints/presentation/screens/complaints_screen.dart';
import 'features/permissions/presentation/screens/permissions_screen.dart';
import 'features/vendors/presentation/screens/vendors_screen.dart';
import 'features/helpers/presentation/screens/helpers_screen.dart';
import 'features/users/presentation/screens/users_screen.dart';
import 'features/dashboard/presentation/screens/notice_board_screen.dart';
import 'features/expenses_charges/presentation/screens/deposit_renovation_screen.dart';
import 'features/expenses_charges/presentation/screens/society_owned_room_screen.dart';
import 'features/search/presentation/screens/search_results_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/auth/presentation/screens/auth_gate.dart';
import 'core/config/app_config.dart';
import 'core/services/crash_reporting_service.dart';
import 'shared/widgets/error_boundary.dart';
import 'shared/screens/not_found_screen.dart';
import 'features/residents/presentation/screens/edit_resident_screen.dart';
import 'features/residents/presentation/screens/view_resident_screen.dart';
import 'features/residents/data/models/resident_model.dart';
import 'features/residents/data/repositories/resident_repository.dart';
import 'features/residents/providers/residents_provider.dart';
import 'features/vendors/presentation/screens/add_vendor_screen.dart';
import 'features/vendors/presentation/screens/view_vendor_screen.dart';
import 'features/vendors/presentation/screens/create_invoice_screen.dart';
import 'features/vendors/presentation/screens/edit_vendor_screen.dart';
import 'features/vendors/data/models/vendor_model.dart';
import 'features/vendors/data/repositories/vendor_repository.dart';
import 'features/users/presentation/screens/create_user_screen.dart';
import 'features/users/presentation/screens/view_user_screen.dart';
import 'features/users/presentation/screens/edit_user_screen.dart';
import 'features/users/data/repositories/user_repository.dart';
import 'features/auth/data/models/user_model.dart';
import 'features/amenities/presentation/screens/amenities_list_screen.dart';
import 'features/security/presentation/screens/security_dashboard_screen.dart';
import 'features/visitors/presentation/screens/visitors_list_screen.dart';
import 'features/visitors/presentation/screens/visitor_form_screen.dart';
import 'features/visitors/data/models/visitor_model.dart';
import 'features/parking/presentation/screens/parking_screen.dart';
import 'core/utils/route_utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure system UI for immersive mode
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Load environment variables
  await AppConfig.load();

  // Initialize crash reporting (wraps app initialization)
  await CrashReportingService.initialize();

  // Initialize Supabase with environment variables
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  // Set up global error handling
  _setupErrorHandling();

  runApp(
    const ProviderScope(
      child: ErrorBoundary(
        context: 'App',
        child: SCASAApp(),
      ),
    ),
  );
}

/// Set up global error handling for production
void _setupErrorHandling() {
  // Handle Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    // In production, report to crash reporting service
    CrashReportingService.captureException(
      details.exception,
      stackTrace: details.stack,
      hint: 'Flutter Framework Error',
    );
    
    // In debug mode, use default behavior
    FlutterError.presentError(details);
  };

  // Handle errors outside Flutter framework (async errors, etc.)
  PlatformDispatcher.instance.onError = (error, stack) {
    CrashReportingService.captureException(
      error,
      stackTrace: stack,
      hint: 'Platform Error',
    );
    return true; // Handled
  };

  // Customize error widget builder
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: Container(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                'Something went wrong',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  details.exception.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  };
}


class SCASAApp extends StatelessWidget {
  const SCASAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
      routes: {
        AppConstants.loginRoute: (context) => const LoginScreen(),
        AppConstants.signupRoute: (context) => const SignupScreen(),
        AppConstants.dashboardRoute: (context) => const MainScaffold(initialRoute: AppConstants.dashboardRoute),
        AppConstants.residentsRoute: (context) => const MainScaffold(initialRoute: AppConstants.residentsRoute),
        AppConstants.createResidentRoute: (context) => const CreateResidentScreen(),
        AppConstants.createVisitorRoute: (context) => const VisitorFormScreen(),
        AppConstants.visitorsRoute: (context) => const MainScaffold(initialRoute: AppConstants.visitorsRoute),
        AppConstants.parkingRoute: (context) => const MainScaffold(initialRoute: AppConstants.parkingRoute),
        AppConstants.amenitiesRoute: (context) => const MainScaffold(initialRoute: AppConstants.amenitiesRoute),
        AppConstants.securityRoute: (context) => const MainScaffold(initialRoute: AppConstants.securityRoute),
        AppConstants.maintenanceRequestsRoute: (context) => const MainScaffold(initialRoute: AppConstants.maintenanceRequestsRoute),
        AppConstants.financeRoute: (context) => const MainScaffold(initialRoute: AppConstants.financeRoute),
        AppConstants.complaintsRoute: (context) => const MainScaffold(initialRoute: AppConstants.complaintsRoute),
        AppConstants.permissionsRoute: (context) => const MainScaffold(initialRoute: AppConstants.permissionsRoute),
        AppConstants.vendorsRoute: (context) => const MainScaffold(initialRoute: AppConstants.vendorsRoute),
        AppConstants.helpersRoute: (context) => const MainScaffold(initialRoute: AppConstants.helpersRoute),
        AppConstants.usersRoute: (context) => const MainScaffold(initialRoute: AppConstants.usersRoute),
        AppConstants.noticeBoardRoute: (context) => const MainScaffold(initialRoute: AppConstants.noticeBoardRoute),
        AppConstants.depositRenovationRoute: (context) => const MainScaffold(initialRoute: AppConstants.depositRenovationRoute),
        AppConstants.societyOwnedRoomRoute: (context) => const MainScaffold(initialRoute: AppConstants.societyOwnedRoomRoute),
        AppConstants.settingsRoute: (context) => const MainScaffold(initialRoute: AppConstants.settingsRoute),
        AppConstants.profileRoute: (context) => const MainScaffold(initialRoute: AppConstants.profileRoute),
        AppConstants.searchRoute: (context) {
          final query = ModalRoute.of(context)!.settings.arguments as String? ?? '';
          return SearchResultsScreen(query: query);
        },
        // Simple routes without parameters
        AppConstants.createVendorRoute: (context) => const AddVendorScreen(),
        AppConstants.createUserRoute: (context) => const CreateUserScreen(),
      },
      onGenerateRoute: (settings) {
        // Handle dynamic routes with parameters
        final routeName = settings.name ?? '';
        final arguments = settings.arguments;

        // Handle /residents/:id/edit
        if (RouteUtils.matchesPattern(routeName, '/residents/:id/edit')) {
          final residentId = RouteUtils.extractResidentId(routeName) ?? 
                            (arguments is String ? arguments : null) ??
                            (arguments is Map ? arguments['id'] as String? : null);
          
          if (residentId != null) {
            return MaterialPageRoute(
              builder: (context) => _EditResidentRouteBuilder(residentId: residentId),
              settings: settings,
            );
          }
        }

        // Handle /visitors/:id/edit
        if (RouteUtils.matchesPattern(routeName, '/visitors/:id/edit')) {
          final visitor = arguments as VisitorModel?;
          
          if (visitor != null) {
            return MaterialPageRoute(
              builder: (context) => VisitorFormScreen(visitor: visitor),
              settings: settings,
            );
          }
        }

        // Handle /residents/:id (view resident)
        if (RouteUtils.matchesPattern(routeName, '/residents/:id') && 
            !routeName.endsWith('/edit')) {
          final residentId = RouteUtils.extractIdFromPath(routeName, '/residents/:id') ??
                            (arguments is String ? arguments : null) ??
                            (arguments is Map ? arguments['id'] as String? : null);
          
          if (residentId != null) {
            return MaterialPageRoute(
              builder: (context) => _ViewResidentRouteBuilder(residentId: residentId),
              settings: settings,
            );
          }
        }

        // Handle /vendors/:vendorId/create-invoice (check before /vendors/:id)
        if (RouteUtils.matchesPattern(routeName, '/vendors/:vendorId/create-invoice')) {
          final vendorId = RouteUtils.extractVendorIdFromInvoiceRoute(routeName) ??
                          (arguments is String ? arguments : null) ??
                          (arguments is Map ? arguments['vendorId'] as String? : null);
          
          if (vendorId != null) {
            return MaterialPageRoute(
              builder: (context) => _CreateInvoiceRouteBuilder(vendorId: vendorId),
              settings: settings,
            );
          }
        }

        // Handle /vendors/:id/edit (check before /vendors/:id)
        if (RouteUtils.matchesPattern(routeName, '/vendors/:id/edit')) {
          final vendorId = RouteUtils.extractIdFromPath(routeName, '/vendors/:id/edit') ??
                          (arguments is String ? arguments : null) ??
                          (arguments is Map ? arguments['id'] as String? : null);
          
          if (vendorId != null) {
            return MaterialPageRoute(
              builder: (context) => _EditVendorRouteBuilder(vendorId: vendorId),
              settings: settings,
            );
          }
        }

        // Handle /vendors/:id (view vendor - must be last to avoid matching /edit or /create-invoice)
        if (RouteUtils.matchesPattern(routeName, '/vendors/:id') && 
            !routeName.contains('/create-invoice') &&
            !routeName.endsWith('/edit')) {
          final vendorId = RouteUtils.extractVendorId(routeName) ??
                          (arguments is String ? arguments : null) ??
                          (arguments is Map ? arguments['id'] as String? : null);
          
          if (vendorId != null) {
            return MaterialPageRoute(
              builder: (context) => _ViewVendorRouteBuilder(vendorId: vendorId),
              settings: settings,
            );
          }
        }

        // Handle /users/:id (view user)
        if (RouteUtils.matchesPattern(routeName, '/users/:id') && 
            !routeName.endsWith('/edit')) {
          final userId = RouteUtils.extractIdFromPath(routeName, '/users/:id') ??
                        (arguments is String ? arguments : null) ??
                        (arguments is Map ? arguments['id'] as String? : null);
          
          if (userId != null) {
            return MaterialPageRoute(
              builder: (context) => _ViewUserRouteBuilder(userId: userId),
              settings: settings,
            );
          }
        }

        // Handle /users/:id/edit
        if (RouteUtils.matchesPattern(routeName, '/users/:id/edit')) {
          final userId = RouteUtils.extractIdFromPath(routeName, '/users/:id/edit') ??
                        (arguments is String ? arguments : null) ??
                        (arguments is Map ? arguments['id'] as String? : null);
          
          if (userId != null) {
            return MaterialPageRoute(
              builder: (context) => _EditUserRouteBuilder(userId: userId),
              settings: settings,
            );
          }
        }

        // Handle /finance/transaction/:id (transaction detail)
        if (RouteUtils.matchesPattern(routeName, '/finance/transaction/:id')) {
          final transactionId = RouteUtils.extractIdFromPath(routeName, '/finance/transaction/:id') ??
                               (arguments is String ? arguments : null) ??
                               (arguments is Map ? arguments['id'] as String? : null);
          
          if (transactionId != null) {
            return MaterialPageRoute(
              builder: (context) => TransactionDetailScreen(transactionId: transactionId),
              settings: settings,
            );
          }
        }

        // If route not found, return not found screen
        return MaterialPageRoute(
          builder: (context) => const NotFoundScreen(),
          settings: settings,
        );
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const NotFoundScreen(),
        );
      },
    );
  }
}

// Route builders that fetch data and show loading states
class _EditResidentRouteBuilder extends ConsumerWidget {
  final String residentId;

  const _EditResidentRouteBuilder({required this.residentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final residentAsync = ref.watch(residentByIdProvider(residentId));

    return residentAsync.when(
      data: (resident) {
        if (resident == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Resident Not Found')),
            body: const Center(child: Text('Resident not found')),
          );
        }
        return EditResidentScreen(resident: resident);
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error loading resident: $error')),
      ),
    );
  }
}

class _ViewResidentRouteBuilder extends ConsumerWidget {
  final String residentId;

  const _ViewResidentRouteBuilder({required this.residentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final residentAsync = ref.watch(residentByIdProvider(residentId));

    return residentAsync.when(
      data: (resident) {
        if (resident == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Resident Not Found')),
            body: const Center(child: Text('Resident not found')),
          );
        }
        return ViewResidentScreen(resident: resident);
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error loading resident: $error')),
      ),
    );
  }
}

class _ViewVendorRouteBuilder extends StatelessWidget {
  final String vendorId;

  const _ViewVendorRouteBuilder({required this.vendorId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<VendorModel?>(
      future: VendorRepository().getVendorById(vendorId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Vendor Not Found')),
            body: const Center(child: Text('Vendor not found')),
          );
        }
        
        return ViewVendorScreen(vendor: snapshot.data!);
      },
    );
  }
}

class _CreateInvoiceRouteBuilder extends StatelessWidget {
  final String vendorId;

  const _CreateInvoiceRouteBuilder({required this.vendorId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<VendorModel?>(
      future: VendorRepository().getVendorById(vendorId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Vendor Not Found')),
            body: const Center(child: Text('Vendor not found')),
          );
        }
        
        return CreateInvoiceScreen(vendor: snapshot.data!);
      },
    );
  }
}

class _EditVendorRouteBuilder extends StatelessWidget {
  final String vendorId;

  const _EditVendorRouteBuilder({required this.vendorId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<VendorModel?>(
      future: VendorRepository().getVendorById(vendorId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Vendor Not Found')),
            body: const Center(child: Text('Vendor not found')),
          );
        }
        
        return EditVendorScreen(vendor: snapshot.data!);
      },
    );
  }
}

class _ViewUserRouteBuilder extends StatelessWidget {
  final String userId;

  const _ViewUserRouteBuilder({required this.userId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: UserRepository().getUserById(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('User Not Found')),
            body: const Center(child: Text('User not found')),
          );
        }
        
        return ViewUserScreen(user: snapshot.data!);
      },
    );
  }
}

class _EditUserRouteBuilder extends StatelessWidget {
  final String userId;

  const _EditUserRouteBuilder({required this.userId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: UserRepository().getUserById(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('User Not Found')),
            body: const Center(child: Text('User not found')),
          );
        }
        
        return EditUserScreen(user: snapshot.data!);
      },
    );
  }
}

class MainScaffold extends ConsumerStatefulWidget {
  final String initialRoute;

  const MainScaffold({
    super.key,
    required this.initialRoute,
  });

  @override
  ConsumerState<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<MainScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late String _currentRoute;

  @override
  void initState() {
    super.initState();
    _currentRoute = widget.initialRoute;
  }

  void _navigate(String route) {
    // If navigating to login, use Navigator to replace the entire scaffold
    if (route == AppConstants.loginRoute) {
      ref.read(authProvider.notifier).logout();
      Navigator.of(context).pushNamedAndRemoveUntil(
        route,
        (route) => false,
      );
      return;
    }
    
    // For routes that are handled by MainScaffold, just update the state
    // This avoids Navigator errors since we're already inside a scaffold
    if (_isMainScaffoldRoute(route)) {
      setState(() {
        _currentRoute = route;
      });
    } else {
      // For other routes (like create resident), use Navigator
      Navigator.of(context).pushNamed(route);
    }
  }

  bool _isMainScaffoldRoute(String route) {
    return route == AppConstants.dashboardRoute ||
        route == AppConstants.residentsRoute ||
        route == AppConstants.visitorsRoute ||
        route == AppConstants.parkingRoute ||
        route == AppConstants.amenitiesRoute ||
        route == AppConstants.securityRoute ||
        route == AppConstants.maintenanceRequestsRoute ||
        route == AppConstants.financeRoute ||
        route == AppConstants.complaintsRoute ||
        route == AppConstants.permissionsRoute ||
        route == AppConstants.vendorsRoute ||
        route == AppConstants.helpersRoute ||
        route == AppConstants.usersRoute ||
        route == AppConstants.settingsRoute ||
        route == AppConstants.profileRoute ||
        route == AppConstants.noticeBoardRoute ||
        route == AppConstants.depositRenovationRoute ||
        route == AppConstants.societyOwnedRoomRoute;
  }

  Widget _getCurrentScreen() {
    final user = ref.read(authProvider);
    final userRole = Permissions.getUserRole(user);
    
    // For residents, use different screens
    if (userRole == UserRole.resident) {
      switch (_currentRoute) {
        case AppConstants.dashboardRoute:
          return const DashboardScreen();
        case AppConstants.residentsRoute:
          return const ResidentProfileScreen(); // Show their profile instead of list
        case AppConstants.maintenanceRequestsRoute:
          return const MaintenanceRequestsScreen(); // Can view and create requests
        case AppConstants.noticeBoardRoute:
          return const NoticeBoardScreen(); // Read-only
        case AppConstants.complaintsRoute:
          return const ComplaintsScreen(); // Filtered to their complaints
        case AppConstants.permissionsRoute:
          return const PermissionsScreen(); // Filtered to their permissions
        case AppConstants.helpersRoute:
          return const HelpersScreen(); // Filtered to their flat
        default:
          return const DashboardScreen();
      }
    }
    
    // Admin/Receptionist screens (existing code)
    switch (_currentRoute) {
      case AppConstants.dashboardRoute:
        return const DashboardScreen();
      case AppConstants.residentsRoute:
        return const ResidentsListScreen();
      case AppConstants.maintenanceRequestsRoute:
        return const MaintenanceRequestsScreen();
      case AppConstants.financeRoute:
        return const FinanceScreen();
      case AppConstants.complaintsRoute:
        return const ComplaintsScreen();
      case AppConstants.permissionsRoute:
        return const PermissionsScreen();
      case AppConstants.vendorsRoute:
        return const VendorsScreen();
      case AppConstants.helpersRoute:
        return const HelpersScreen();
      case AppConstants.usersRoute:
        return const UsersScreen();
      case AppConstants.settingsRoute:
        return const SettingsScreen();
      case AppConstants.profileRoute:
        return const ProfileScreen();
      case AppConstants.noticeBoardRoute:
        return const NoticeBoardScreen();
      case AppConstants.depositRenovationRoute:
        return const DepositRenovationScreen();
      case AppConstants.societyOwnedRoomRoute:
        return const SocietyOwnedRoomScreen();
      case AppConstants.visitorsRoute:
        return const VisitorsListScreen();
      case AppConstants.parkingRoute:
        return const ParkingScreen();
      case AppConstants.amenitiesRoute:
        return const AmenitiesListScreen();
      case AppConstants.securityRoute:
        return const SecurityDashboardScreen();
      default:
        return const DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundLight,
      drawer: AppDrawer(
        currentRoute: _currentRoute,
        onNavigate: _navigate,
      ),
      body: Column(
        children: [
          AppHeader(
            onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.02, 0.0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    )),
                    child: child,
                  ),
                );
              },
              child: ErrorBoundary(
                context: 'MainScaffold-${_currentRoute}',
                child: Container(
                  key: ValueKey<String>(_currentRoute),
                  color: AppColors.backgroundLight,
                  child: _getCurrentScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
