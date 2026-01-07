import 'package:supabase_flutter/supabase_flutter.dart';
import 'logger_service.dart';
import '../../features/auth/data/models/user_model.dart';
import 'auth_service.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;
  
  // Cache for current user to avoid repeated SharedPreferences reads
  static UserModel? _cachedUser;
  static DateTime? _cacheTimestamp;
  static const Duration _cacheValidity = Duration(minutes: 5);
  
  /// Get current user from session storage (for custom auth)
  /// Uses caching to avoid repeated SharedPreferences reads
  static Future<UserModel?> getCurrentUser() async {
    try {
      // Return cached user if still valid
      if (_cachedUser != null && _cacheTimestamp != null) {
        final cacheAge = DateTime.now().difference(_cacheTimestamp!);
        if (cacheAge < _cacheValidity) {
          LoggerService.debug('Using cached user: ${_cachedUser!.email}');
          return _cachedUser;
        }
      }
      
      // Fetch fresh user from session
      final user = await AuthService.restoreSession();
      _cachedUser = user;
      _cacheTimestamp = DateTime.now();
      return user;
    } catch (e) {
      LoggerService.warning('Error getting current user: $e');
      _cachedUser = null;
      _cacheTimestamp = null;
      return null;
    }
  }
  
  /// Clear cached user (call after logout or session invalidation)
  static void clearCachedUser() {
    _cachedUser = null;
    _cacheTimestamp = null;
  }
  
  /// Update cached user (call after successful login)
  static void updateCachedUser(UserModel user) {
    _cachedUser = user;
    _cacheTimestamp = DateTime.now();
    LoggerService.debug('Updated cached user: ${user.email}');
  }
  
  /// Ensure user is authenticated before making queries
  /// Throws exception if not authenticated
  /// Accepts optional user parameter for custom auth (if null, tries to get from session, then checks Supabase Auth for backward compatibility)
  static Future<void> ensureAuthenticated([UserModel? user]) async {
    // If user is provided (custom auth), use it
    if (user != null) {
      LoggerService.debug('Authenticated user: ${user.email}');
      return;
    }
    
    // Try to get user from custom auth session
    final currentUser = await getCurrentUser();
    if (currentUser != null) {
      LoggerService.debug('Authenticated user from session: ${currentUser.email}');
      return;
    }
    
    // Fallback to Supabase Auth check for backward compatibility
    final supabaseUser = client.auth.currentUser;
    final session = client.auth.currentSession;
    
    if (supabaseUser == null || session == null) {
      LoggerService.warning('Query attempted without authentication');
      throw Exception('Authentication required. Please log in.');
    }
    
    if (session.isExpired) {
      LoggerService.warning('Session expired for user: ${supabaseUser.email}');
      try {
        client.auth.signOut();
      } catch (_) {
        // Ignore signout errors
      }
      throw Exception('Session expired. Please log in again.');
    }
    
    LoggerService.debug('Authenticated user: ${supabaseUser.email}');
  }
  
  /// Handle and log Supabase errors with context
  /// Returns user-friendly error message
  static String handleError(dynamic error, [String? context]) {
    String message = 'Unknown error';
    String contextStr = context != null ? " in $context" : "";
    
    if (error is PostgrestException) {
      message = error.message.isNotEmpty ? error.message : 'Database error';
      LoggerService.error('Postgrest Error$contextStr: $message', error);
      
      // Provide user-friendly error messages
      if (message.contains('permission denied') || 
          message.contains('row-level security') ||
          message.contains('new row violates row-level security')) {
        return 'Permission denied. Check your authentication and RLS policies.';
      }
      if (message.contains('relation') && message.contains('does not exist')) {
        return 'Table not found. Please check your database schema.';
      }
      if (message.contains('null value') && message.contains('violates not-null constraint')) {
        return 'Required field is missing. Please check your data.';
      }
      
      return 'Database error: $message';
    } else if (error is AuthException) {
      message = 'Authentication error: ${error.message}';
      LoggerService.error('Auth Error$contextStr: $message', error);
      return message;
    } else if (error is Exception) {
      message = error.toString();
      LoggerService.error('Exception$contextStr: $message', error);
      return message;
    } else {
      message = error.toString();
      LoggerService.error('Error$contextStr: $message', error);
      return message;
    }
  }
  
  /// Execute a query with proper error handling and authentication check
  /// Accepts optional user parameter for custom auth
  /// If user is null, automatically tries to get from session
  static Future<T> executeQuery<T>({
    required Future<T> Function() query,
    required String context,
    bool requireAuth = true,
    UserModel? user, // Optional user for custom auth
  }) async {
    try {
      if (requireAuth) {
        try {
          await ensureAuthenticated(user);
        } on Exception catch (authError) {
          // If auth fails, clear session and rethrow
          LoggerService.warning('Authentication failed in $context: $authError');
          // Only clear Supabase Auth if we're using it (user is null)
          if (user == null) {
            try {
              client.auth.signOut();
            } catch (_) {
              // Ignore signout errors
            }
          }
          rethrow;
        }
      }
      
      return await query();
    } on PostgrestException catch (e) {
      // Check if it's an auth-related error
      if (e.message.contains('JWT') || 
          e.message.contains('authentication') ||
          e.message.contains('permission denied') ||
          e.code == 'PGRST301') {
        LoggerService.warning('Auth error in query $context, clearing session');
        try {
          client.auth.signOut();
        } catch (_) {
          // Ignore signout errors
        }
      }
      final errorMsg = handleError(e, context);
      throw Exception(errorMsg);
    } on AuthException catch (e) {
      LoggerService.warning('Auth exception in $context, clearing session');
      try {
        client.auth.signOut();
      } catch (_) {
        // Ignore signout errors
      }
      final errorMsg = handleError(e, context);
      throw Exception(errorMsg);
    } catch (e, stackTrace) {
      // Check if it's an auth-related error message
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('authentication') || 
          errorStr.contains('session expired') ||
          errorStr.contains('jwt')) {
        LoggerService.warning('Auth-related error in $context, clearing session');
        try {
          client.auth.signOut();
        } catch (_) {
          // Ignore signout errors
        }
      }
      LoggerService.error('Unexpected error $context', e, stackTrace);
      final errorMsg = handleError(e, context);
      throw Exception(errorMsg);
    }
  }
}

