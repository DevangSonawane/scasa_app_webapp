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

  bool get isAuthenticated => state != null;
}

final authProvider =
    StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier();
});
