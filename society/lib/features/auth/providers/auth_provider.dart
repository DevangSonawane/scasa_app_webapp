import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_model.dart';
import '../../../core/services/logger_service.dart';
import '../../../core/services/auth_service.dart';

/// Auth provider using custom authentication (matching web app)
/// Uses SHA-256 password hashing and users table (not Supabase Auth)
class AuthNotifier extends StateNotifier<UserModel?> {
  AuthNotifier() : super(null) {
    restoreSession();
  }

  /// 🔹 Restore session on app restart
  Future<void> restoreSession() async {
    try {
      final user = await AuthService.restoreSession();
      if (user != null) {
        state = user;
        LoggerService.info('Session restored successfully for user: ${user.email}');
      } else {
        state = null;
        LoggerService.info('No valid session found');
      }
    } catch (e, stackTrace) {
      LoggerService.error('Error restoring session', e, stackTrace);
      state = null;
    }
  }

  /// 🔐 LOGIN (Email or Mobile + Password)
  /// Uses custom authentication with SHA-256 password hashing
  Future<bool> login(String emailOrMobile, String password) async {
    try {
      final user = await AuthService.login(emailOrMobile, password);
      if (user != null) {
        state = user;
        LoggerService.info('Login successful for user: ${user.email}');
        return true;
      } else {
        LoggerService.warning('Login failed for: $emailOrMobile');
        return false;
      }
    } catch (e, stackTrace) {
      LoggerService.error('Error during login', e, stackTrace);
      return false;
    }
  }

  /// 🚪 LOGOUT
  Future<void> logout() async {
    try {
      await AuthService.clearSession();
      state = null;
      LoggerService.info('User logged out');
    } catch (e, stackTrace) {
      LoggerService.error('Error during logout', e, stackTrace);
      state = null;
    }
  }

  /// 📝 SIGNUP (Name, Email, Password, Role, etc.)
  /// Uses custom authentication with SHA-256 password hashing
  Future<String?> signup({
    required String name,
    required String email,
    required String password,
    required String role,
    String? mobileNumber,
    String? flatNumber,
  }) async {
    try {
      final user = await AuthService.signup(
        name: name,
        email: email,
        password: password,
        role: role,
        mobileNumber: mobileNumber,
        flatNumber: flatNumber,
      );
      
      if (user != null) {
        state = user;
        LoggerService.info('Signup successful for user: ${user.email}');
        return null; // Success, no error
      } else {
        LoggerService.warning('Signup failed for: $email');
        return 'User with this email or mobile number already exists';
      }
    } catch (e, stackTrace) {
      LoggerService.error('Error during signup', e, stackTrace);
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('already exists') || errorStr.contains('duplicate')) {
        return 'User with this email or mobile number already exists';
      } else if (errorStr.contains('flat number')) {
        return 'Flat number is required for residents';
      }
      return 'An error occurred during signup. Please try again.';
    }
  }

  bool get isAuthenticated => state != null;
}

final authProvider =
    StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier();
});
