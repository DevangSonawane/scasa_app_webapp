import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/data/models/user_model.dart';
import 'supabase_service.dart';
import 'logger_service.dart';

/// Custom authentication service matching web app implementation
/// Uses SHA-256 password hashing and users table (not Supabase Auth)
class AuthService {
  static const String _sessionKey = 'currentUser';

  /// Hash password using SHA-256 (matching web app)
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verify password against hash
  static bool verifyPassword(String password, String hash) {
    final passwordHash = hashPassword(password);
    return passwordHash == hash;
  }

  /// Login with email or mobile number and password
  /// Returns UserModel if successful, null otherwise
  static Future<UserModel?> login(String emailOrMobile, String password) async {
    try {
      // Query users table by email OR mobile number
      final response = await SupabaseService.executeQuery<Map<String, dynamic>?>(
        context: 'login',
        requireAuth: false, // Login doesn't require auth
        query: () async {
          return await SupabaseService.client
              .from('users')
              .select()
              .or('email.eq.$emailOrMobile,mobile_number.eq.$emailOrMobile')
              .maybeSingle();
        },
      );

      if (response == null) {
        LoggerService.warning('User not found: $emailOrMobile');
        return null;
      }

      // Verify password hash
      final storedHash = response['password_hash'] as String? ?? '';
      if (storedHash.isEmpty) {
        LoggerService.warning('User has no password hash');
        return null;
      }

      if (!verifyPassword(password, storedHash)) {
        LoggerService.warning('Invalid password for user: $emailOrMobile');
        return null;
      }

      // Map to UserModel
      final user = UserModel.fromJson(response);
      
      // Save session
      await saveSession(user);
      
      // Update cache in SupabaseService
      SupabaseService.updateCachedUser(user);
      
      LoggerService.info('Login successful for user: ${user.email}');
      return user;
    } catch (e, stackTrace) {
      LoggerService.error('Error during login', e, stackTrace);
      return null;
    }
  }

  /// Save user session to secure storage
  static Future<void> saveSession(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
      LoggerService.info('Session saved for user: ${user.email}');
    } catch (e, stackTrace) {
      LoggerService.error('Error saving session', e, stackTrace);
    }
  }

  /// Restore user session from storage
  /// Verifies user still exists in database
  static Future<UserModel?> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_sessionKey);
      
      if (userJson == null) {
        LoggerService.info('No saved session found');
        return null;
      }

      final userData = jsonDecode(userJson) as Map<String, dynamic>;
      final userId = userData['user_id'] as String?;
      
      if (userId == null) {
        LoggerService.warning('Invalid session data');
        await prefs.remove(_sessionKey);
        return null;
      }

      // Verify user still exists in database
      final verified = await SupabaseService.executeQuery<Map<String, dynamic>?>(
        context: 'restoreSession',
        requireAuth: false,
        query: () async {
          return await SupabaseService.client
              .from('users')
              .select()
              .eq('user_id', userId)
              .maybeSingle();
        },
      );

      if (verified == null) {
        LoggerService.warning('User not found in database, clearing session');
        await prefs.remove(_sessionKey);
        return null;
      }

      final user = UserModel.fromJson(verified);
      LoggerService.info('Session restored for user: ${user.email}');
      // Update cache in SupabaseService
      SupabaseService.updateCachedUser(user);
      return user;
    } catch (e, stackTrace) {
      LoggerService.error('Error restoring session', e, stackTrace);
      // Clear invalid session
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_sessionKey);
      } catch (_) {
        // Ignore cleanup errors
      }
      return null;
    }
  }

  /// Clear user session
  static Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
      // Clear cached user in SupabaseService
      SupabaseService.clearCachedUser();
      LoggerService.info('Session cleared');
    } catch (e, stackTrace) {
      LoggerService.error('Error clearing session', e, stackTrace);
    }
  }

  /// Check if user exists by email or mobile
  static Future<bool> userExists(String emailOrMobile) async {
    try {
      final response = await SupabaseService.executeQuery<Map<String, dynamic>?>(
        context: 'userExists',
        requireAuth: false,
        query: () async {
          return await SupabaseService.client
              .from('users')
              .select('user_id')
              .or('email.eq.$emailOrMobile,mobile_number.eq.$emailOrMobile')
              .maybeSingle();
        },
      );
      return response != null;
    } catch (e) {
      LoggerService.warning('Error checking user existence', e);
      return false;
    }
  }
}

