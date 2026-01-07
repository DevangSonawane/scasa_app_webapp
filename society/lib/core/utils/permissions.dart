import '../../features/auth/data/models/user_model.dart';

enum UserRole {
  admin,
  receptionist,
  resident,
  visitor,
}

extension UserRoleExtension on String {
  UserRole toUserRole() {
    switch (toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'receptionist':
        return UserRole.receptionist;
      case 'resident':
        return UserRole.resident;
      case 'visitor':
        return UserRole.visitor;
      default:
        return UserRole.resident;
    }
  }
}

/// Permission model matching web app structure
class Permission {
  final String module;
  final List<String> actions; // ['read', 'write', 'delete', 'admin']

  const Permission({
    required this.module,
    required this.actions,
  });
}

/// Role-based permissions matching web app ROLE_PERMISSIONS
class ROLE_PERMISSIONS {
  static const Map<String, List<Permission>> permissions = {
    'admin': [
      Permission(module: 'dashboard', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'residents', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'notices', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'maintenance', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'maintenance_payments', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'amenities', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'finance', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'visitors', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'security', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'parking', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'vendors', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'users', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'complaints', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'permissions', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'helpers', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'expenses_charges', actions: ['read', 'write', 'delete', 'admin']),
    ],
    'receptionist': [
      Permission(module: 'dashboard', actions: ['read']),
      Permission(module: 'residents', actions: ['read', 'write', 'delete']),
      Permission(module: 'notices', actions: ['read', 'write', 'delete']),
      Permission(module: 'maintenance', actions: ['read', 'write', 'delete']),
      Permission(module: 'maintenance_payments', actions: ['read', 'write', 'delete']),
      Permission(module: 'amenities', actions: ['read', 'write', 'delete']),
      Permission(module: 'visitors', actions: ['read', 'write', 'delete']),
      Permission(module: 'security', actions: ['read', 'write', 'delete']),
      Permission(module: 'parking', actions: ['read', 'write', 'delete']),
      Permission(module: 'vendors', actions: ['read', 'write', 'delete']),
      Permission(module: 'complaints', actions: ['read', 'write', 'delete']),
      Permission(module: 'permissions', actions: ['read', 'write', 'delete']),
    ],
    'resident': [
      Permission(module: 'dashboard', actions: ['read']),
      Permission(module: 'residents', actions: ['read']),
      Permission(module: 'notices', actions: ['read']),
      Permission(module: 'maintenance', actions: ['read']), // Match web app - residents can create via special handling
      Permission(module: 'maintenance_payments', actions: ['read']),
      Permission(module: 'vendors', actions: ['read']),
      // Flutter-only modules (not in web app ROLE_PERMISSIONS but needed for Flutter features)
      Permission(module: 'complaints', actions: ['read', 'write']),
      Permission(module: 'permissions', actions: ['read', 'write']),
      Permission(module: 'helpers', actions: ['read', 'write']),
    ],
    'visitor': [
      Permission(module: 'notices', actions: ['read']),
      Permission(module: 'parking', actions: ['read']), // Match web app
    ],
  };
}

class Permissions {
  /// Check if user has permission for a module and action
  /// Matches web app's hasPermission function
  static bool hasPermission(String module, String action, UserModel? user) {
    if (user == null) return false;
    
    final role = user.role.toLowerCase();
    final rolePermissions = ROLE_PERMISSIONS.permissions[role];
    
    if (rolePermissions == null) return false;
    
    final modulePermission = rolePermissions.firstWhere(
      (p) => p.module == module,
      orElse: () => const Permission(module: '', actions: []),
    );
    
    if (modulePermission.module.isEmpty) return false;
    
    // Admin action grants all permissions
    return modulePermission.actions.contains(action) ||
           modulePermission.actions.contains('admin');
  }

  /// Check if user can access a module (has read permission)
  /// Matches web app's canAccess function
  static bool canAccess(String module, UserModel? user) {
    return hasPermission(module, 'read', user);
  }

  /// Check if user can view a module (backward compatibility)
  static bool canView(UserRole role, String module) {
    final roleStr = role.toString().split('.').last;
    final rolePermissions = ROLE_PERMISSIONS.permissions[roleStr];
    
    if (rolePermissions == null) return false;
    
    final modulePermission = rolePermissions.firstWhere(
      (p) => p.module == module,
      orElse: () => const Permission(module: '', actions: []),
    );
    
    return modulePermission.module.isNotEmpty &&
           (modulePermission.actions.contains('read') ||
            modulePermission.actions.contains('admin'));
  }

  /// Check if user can create in a module (backward compatibility)
  static bool canCreate(UserRole role, String module) {
    final roleStr = role.toString().split('.').last;
    final rolePermissions = ROLE_PERMISSIONS.permissions[roleStr];
    
    if (rolePermissions == null) return false;
    
    final modulePermission = rolePermissions.firstWhere(
      (p) => p.module == module,
      orElse: () => const Permission(module: '', actions: []),
    );
    
    return modulePermission.module.isNotEmpty &&
           (modulePermission.actions.contains('write') ||
            modulePermission.actions.contains('admin'));
  }

  /// Check if user can update in a module (backward compatibility)
  static bool canUpdate(UserRole role, String module) {
    return canCreate(role, module); // Write permission covers update
  }

  /// Check if user can delete in a module (backward compatibility)
  static bool canDelete(UserRole role, String module) {
    final roleStr = role.toString().split('.').last;
    final rolePermissions = ROLE_PERMISSIONS.permissions[roleStr];
    
    if (rolePermissions == null) return false;
    
    final modulePermission = rolePermissions.firstWhere(
      (p) => p.module == module,
      orElse: () => const Permission(module: '', actions: []),
    );
    
    return modulePermission.module.isNotEmpty &&
           (modulePermission.actions.contains('delete') ||
            modulePermission.actions.contains('admin'));
  }

  /// Check if user can manage users
  static bool canManageUsers(UserRole role) {
    final roleStr = role.toString().split('.').last;
    final rolePermissions = ROLE_PERMISSIONS.permissions[roleStr];
    if (rolePermissions == null) return false;
    final modulePermission = rolePermissions.firstWhere(
      (p) => p.module == 'users',
      orElse: () => const Permission(module: '', actions: []),
    );
    return modulePermission.actions.contains('admin');
  }

  /// Check if user can manage vendors
  static bool canManageVendors(UserRole role) {
    final roleStr = role.toString().split('.').last;
    final rolePermissions = ROLE_PERMISSIONS.permissions[roleStr];
    if (rolePermissions == null) return false;
    final modulePermission = rolePermissions.firstWhere(
      (p) => p.module == 'vendors',
      orElse: () => const Permission(module: '', actions: []),
    );
    return modulePermission.actions.contains('admin');
  }

  /// Check if user can manage helpers
  static bool canManageHelpers(UserRole role) {
    final roleStr = role.toString().split('.').last;
    final rolePermissions = ROLE_PERMISSIONS.permissions[roleStr];
    if (rolePermissions == null) return false;
    final modulePermission = rolePermissions.firstWhere(
      (p) => p.module == 'helpers',
      orElse: () => const Permission(module: '', actions: []),
    );
    return modulePermission.actions.contains('admin');
  }

  /// Check if user can view all residents
  static bool canViewAllResidents(UserRole role) {
    return canView(role, 'residents') && canDelete(role, 'residents');
  }

  /// Check if user can view all maintenance payments
  static bool canViewAllPayments(UserRole role) {
    return canView(role, 'maintenance_payments') && canDelete(role, 'maintenance_payments');
  }

  /// Check if user can add notices
  static bool canAddNotice(UserRole role) {
    return canCreate(role, 'notices');
  }

  /// Get user role from UserModel
  static UserRole getUserRole(UserModel? user) {
    if (user == null) return UserRole.resident;
    return user.role.toUserRole();
  }

}

