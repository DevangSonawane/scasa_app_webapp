# Comprehensive Implementation Plan: Web to Flutter Feature Parity

**Generated:** $(date)  
**Based on:** 7-Phase Deep Analysis  
**Status:** Ready for Implementation

---

## Executive Summary

This plan addresses **35 gaps** identified across 7 phases of analysis:
- **CRITICAL:** 8 issues (authentication, missing screens, permissions)
- **HIGH:** 12 issues (document upload, vendor management, UI fixes)
- **MEDIUM:** 10 issues (formatting, validation, navigation)
- **LOW:** 5 issues (polish, optimizations)

---

## Phase 1: Critical Authentication Fixes

### 1.1 Implement Custom Authentication (CRITICAL)

**Problem:** Flutter uses Supabase Auth while web uses custom SHA-256 authentication stored in `users` table. These are incompatible.

**Solution:** Replace Supabase Auth with custom authentication matching web app.

**Files to Modify:**
- `society/lib/features/auth/providers/auth_provider.dart`
- `society/lib/features/auth/presentation/screens/login_screen.dart`
- `society/lib/core/services/auth_service.dart` (NEW)

**Implementation Steps:**

1. **Create Auth Service** (`society/lib/core/services/auth_service.dart`):
```dart
class AuthService {
  static Future<UserModel?> login(String emailOrMobile, String password) async {
    // Query users table by email OR mobile
    final response = await SupabaseService.client
        .from('users')
        .select()
        .or('email.eq.$emailOrMobile,mobile_number.eq.$emailOrMobile')
        .maybeSingle();
    
    if (response == null) return null;
    
    // Verify password hash
    final passwordHash = _hashPassword(password);
    if (passwordHash != response['password_hash']) return null;
    
    return UserModel.fromJson(response);
  }
  
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
  
  static Future<void> saveSession(UserModel user) async {
    // Save to secure storage (SharedPreferences or similar)
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentUser', jsonEncode(user.toJson()));
  }
  
  static Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('currentUser');
    if (userJson == null) return null;
    
    final user = UserModel.fromJson(jsonDecode(userJson));
    // Verify user still exists in database
    final verified = await SupabaseService.client
        .from('users')
        .select()
        .eq('user_id', user.userId)
        .maybeSingle();
    
    if (verified == null) {
      await prefs.remove('currentUser');
      return null;
    }
    
    return UserModel.fromJson(verified);
  }
}
```

2. **Update AuthProvider** to use `AuthService` instead of Supabase Auth
3. **Update LoginScreen** to use new auth flow
4. **Remove Supabase Auth dependencies** from auth flow

**Dependencies:**
- `shared_preferences` package
- `crypto` package (already used)

**Testing:**
- Login with email
- Login with mobile number
- Session restoration on app restart
- Logout clears session

---

### 1.2 Fix Permission System (CRITICAL)

**Problem:** Flutter uses hardcoded switch statements that don't match web app's `ROLE_PERMISSIONS` structure.

**Solution:** Implement `ROLE_PERMISSIONS` structure matching web app.

**Files to Modify:**
- `society/lib/core/utils/permissions.dart`

**Implementation:**

```dart
class Permission {
  final String module;
  final List<String> actions; // ['read', 'write', 'delete', 'admin']
  
  Permission({required this.module, required this.actions});
}

class ROLE_PERMISSIONS {
  static const Map<String, List<Permission>> permissions = {
    'admin': [
      Permission(module: 'dashboard', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'residents', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'notices', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'maintenance', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'maintenance_payments', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'vendors', actions: ['read', 'write', 'delete', 'admin']),
      Permission(module: 'users', actions: ['read', 'write', 'delete', 'admin']),
    ],
    'receptionist': [
      Permission(module: 'dashboard', actions: ['read']),
      Permission(module: 'residents', actions: ['read', 'write', 'delete']),
      Permission(module: 'notices', actions: ['read', 'write', 'delete']),
      Permission(module: 'maintenance', actions: ['read', 'write', 'delete']),
      Permission(module: 'maintenance_payments', actions: ['read', 'write', 'delete']),
      Permission(module: 'vendors', actions: ['read', 'write', 'delete']),
    ],
    'resident': [
      Permission(module: 'dashboard', actions: ['read']),
      Permission(module: 'residents', actions: ['read']),
      Permission(module: 'notices', actions: ['read']),
      Permission(module: 'maintenance', actions: ['read']),
      Permission(module: 'maintenance_payments', actions: ['read']),
      Permission(module: 'vendors', actions: ['read']),
    ],
  };
  
  static bool hasPermission(String role, String module, String action) {
    final rolePermissions = permissions[role.toLowerCase()];
    if (rolePermissions == null) return false;
    
    final modulePermission = rolePermissions.firstWhere(
      (p) => p.module == module,
      orElse: () => Permission(module: '', actions: []),
    );
    
    if (modulePermission.module.isEmpty) return false;
    
    return modulePermission.actions.contains(action) || 
           modulePermission.actions.contains('admin');
  }
  
  static bool canView(String role, String module) {
    return hasPermission(role, module, 'read');
  }
  
  static bool canCreate(String role, String module) {
    return hasPermission(role, module, 'write');
  }
  
  static bool canUpdate(String role, String module) {
    return hasPermission(role, module, 'write');
  }
  
  static bool canDelete(String role, String module) {
    return hasPermission(role, module, 'delete');
  }
}
```

**Update all permission checks** to use `ROLE_PERMISSIONS.hasPermission()`.

---

## Phase 2: Missing Screens Implementation

### 2.1 Create EditResident Screen (HIGH)

**Route:** `/residents/:id/edit`  
**Web Reference:** `soc_managment/src/pages/EditResident.tsx`

**Files to Create:**
- `society/lib/features/residents/presentation/screens/edit_resident_screen.dart`

**Key Features:**
- Pre-populate form with existing resident data
- Document management (view, upload, delete)
- Rent agreement upload (if rented)
- Update resident information
- Update residents_living array

**Implementation Steps:**
1. Create screen with form fields matching `CreateResidentScreen`
2. Load resident data by ID on init
3. Implement document upload/delete
4. Implement update API call
5. Add route in `main.dart`

---

### 2.2 Create VendorDetail Screen (HIGH)

**Route:** `/vendors/:id`  
**Web Reference:** `soc_managment/src/pages/VendorDetail.tsx`

**Files to Create:**
- `society/lib/features/vendors/presentation/screens/vendor_detail_screen.dart`

**Key Features:**
- Display vendor information
- List vendor invoices
- List billing history
- Show total/outstanding/paid bills
- Navigate to create invoice

**Implementation Steps:**
1. Create screen layout
2. Fetch vendor by ID
3. Fetch vendor invoices (new repository method)
4. Fetch billing history (new repository method)
5. Display data in cards/lists
6. Add route in `main.dart`

---

### 2.3 Create CreateVendor Screen (HIGH)

**Route:** `/vendors/create`  
**Web Reference:** `soc_managment/src/pages/CreateVendor.tsx`

**Files to Create:**
- `society/lib/features/vendors/presentation/screens/create_vendor_screen.dart`

**Key Features:**
- Form: vendor_name, email, phone_number, work_details
- Validation
- Create vendor API call
- Navigate to vendors list on success

**Implementation Steps:**
1. Create form screen
2. Add validation
3. Use existing `VendorRepository.createVendor()`
4. Add route in `main.dart`

---

### 2.4 Create CreateVendorInvoice Screen (HIGH)

**Route:** `/vendors/create-invoice` or `/vendors/:vendorId/create-invoice`  
**Web Reference:** `soc_managment/src/pages/CreateVendorInvoice.tsx`

**Files to Create:**
- `society/lib/features/vendors/presentation/screens/create_vendor_invoice_screen.dart`

**Key Features:**
- Select vendor (or pre-select from route param)
- Invoice number, date, due date
- Dynamic invoice items (description, charges)
- Add/remove item rows
- Preview invoice (PDF)
- Generate invoice
- Update vendor outstanding bill

**Implementation Steps:**
1. Create complex form with dynamic items
2. Implement PDF preview (use existing `PdfService`)
3. Create invoice in database
4. Update vendor bills
5. Add route in `main.dart`

**Dependencies:**
- Expand `vendor_invoice_repository.dart`
- PDF generation service

---

### 2.5 Create CreateUser Screen (HIGH)

**Route:** `/users/create`  
**Web Reference:** `soc_managment/src/pages/CreateUser.tsx`

**Files to Create:**
- `society/lib/features/users/presentation/screens/create_user_screen.dart` (may already exist, verify)

**Key Features:**
- Form: user_name, email, mobile_number, password, role, flat_no
- Validation
- Check for existing user
- Hash password (SHA-256)
- Create user API call

**Implementation Steps:**
1. Verify if screen exists
2. If missing, create form screen
3. Add validation
4. Use existing `UserRepository.createUser()`
5. Add route in `main.dart`

---

### 2.6 Create NotFound Screen (MEDIUM)

**Route:** `*` (catch-all)  
**Web Reference:** `soc_managment/src/pages/NotFound.tsx`

**Files to Create:**
- `society/lib/shared/screens/not_found_screen.dart`

**Key Features:**
- 404 error message
- "Go Home" button
- Navigate to dashboard

**Implementation Steps:**
1. Create simple error screen
2. Add catch-all route in `main.dart`

---

## Phase 3: Document Upload Implementation

### 3.1 Implement Document Upload Service (HIGH)

**Problem:** Document upload completely missing in Flutter.

**Files to Create:**
- `society/lib/core/services/document_service.dart`

**Implementation:**

```dart
class DocumentService {
  static Future<String?> uploadDocument({
    required File file,
    required String bucket,
    required String folder,
    required String fileName,
  }) async {
    try {
      final fileExt = file.path.split('.').last;
      final filePath = '$folder/$fileName-${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      
      final bytes = await file.readAsBytes();
      
      final response = await SupabaseService.client.storage
          .from(bucket)
          .upload(filePath, bytes);
      
      if (response != null) {
        final publicUrl = SupabaseService.client.storage
            .from(bucket)
            .getPublicUrl(filePath);
        
        return publicUrl;
      }
      
      return null;
    } catch (e) {
      LoggerService.error('Error uploading document', e);
      return null;
    }
  }
  
  static Future<bool> deleteDocument({
    required String bucket,
    required String filePath,
  }) async {
    try {
      await SupabaseService.client.storage
          .from(bucket)
          .remove([filePath]);
      return true;
    } catch (e) {
      LoggerService.error('Error deleting document', e);
      return false;
    }
  }
  
  static Future<List<String>> listDocuments({
    required String bucket,
    required String folder,
  }) async {
    try {
      final response = await SupabaseService.client.storage
          .from(bucket)
          .list(path: folder);
      
      return response.map((f) => f.name).toList();
    } catch (e) {
      LoggerService.error('Error listing documents', e);
      return [];
    }
  }
}
```

### 3.2 Add Document Management to CreateResidentScreen (HIGH)

**Files to Modify:**
- `society/lib/features/residents/presentation/screens/create_resident_screen.dart`

**Implementation:**
1. Add document list state
2. Add file picker UI
3. Upload documents on submit
4. Store document URLs in resident data

**Dependencies:**
- `file_picker` package
- `DocumentService` (from 3.1)

### 3.3 Add Document Management to EditResidentScreen (HIGH)

**Files to Create/Modify:**
- `society/lib/features/residents/presentation/screens/edit_resident_screen.dart`

**Implementation:**
1. Load existing documents
2. Display document list
3. Add/delete documents
4. Update documents array on save

---

## Phase 4: UI/UX Fixes

### 4.1 Fix Primary Color (CRITICAL)

**File:** `society/lib/core/theme/app_colors.dart`

**Change:**
```dart
// OLD
static const Color primaryPurple = Color(0xFF7B2CBF);

// NEW
static const Color primaryPurple = Color(0xFF8C52FF); // Match web app
static const Color primaryPurpleHover = Color(0xFF7A45E6); // Match web app
```

**Impact:** All purple UI elements will match web app.

---

### 4.2 Fix Border Radius (MEDIUM)

**File:** `society/lib/core/theme/app_theme.dart`

**Changes:**
```dart
// Cards: 8px (not 12px)
cardTheme: CardThemeData(
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8), // Changed from 12
  ),
),

// Inputs: 6px (not 8px)
inputDecorationTheme: InputDecorationTheme(
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(6), // Changed from 8
  ),
),
```

**File:** `society/lib/core/constants/app_constants.dart`

**Change:**
```dart
static const double cardBorderRadius = 8.0; // Changed from 12.0
static const double inputBorderRadius = 6.0; // Changed from 8.0
```

---

### 4.3 Add Card Borders and Shadows (MEDIUM)

**File:** `society/lib/core/theme/app_theme.dart`

**Change:**
```dart
cardTheme: CardThemeData(
  color: AppColors.white,
  elevation: 1, // Changed from 0 (adds shadow)
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
    side: BorderSide(color: AppColors.borderLight, width: 1), // Add border
  ),
),
```

---

## Phase 5: Data Formatting Fixes

### 5.1 Fix Currency Formatting (MEDIUM)

**File:** `society/lib/core/utils/formatters.dart`

**Change:**
```dart
import 'package:intl/intl.dart';

static String currency(double amount) {
  final formatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );
  return formatter.format(amount);
}
```

**Dependencies:**
- `intl` package (already used)

---

### 5.2 Add Number Formatting Utility (LOW)

**File:** `society/lib/core/utils/formatters.dart`

**Add:**
```dart
static String number(double number) {
  final formatter = NumberFormat('#,##,###', 'en_IN');
  return formatter.format(number);
}
```

---

## Phase 6: Repository Expansions

### 6.1 Expand Vendor Invoice Repository (HIGH)

**File:** `society/lib/features/finance/data/repositories/vendor_invoice_repository.dart`

**Add Methods:**
```dart
Future<List<VendorInvoiceModel>> getInvoicesByVendorId(String vendorId) async {
  return SupabaseService.executeQuery<List<VendorInvoiceModel>>(
    context: 'getInvoicesByVendorId',
    query: () async {
      final response = await SupabaseService.client
          .from('vendor_invoices')
          .select()
          .eq('vendor_id', vendorId)
          .order('invoice_date', ascending: false);
      
      return (response as List)
          .map((json) => VendorInvoiceModel.fromJson(json as Map<String, dynamic>))
          .toList();
    },
  );
}
```

---

### 6.2 Expand Billing History Repository (HIGH)

**File:** `society/lib/features/finance/data/repositories/billing_history_repository.dart`

**Add Methods:**
```dart
Future<List<BillingHistoryModel>> getHistoryByVendorId(String vendorId) async {
  return SupabaseService.executeQuery<List<BillingHistoryModel>>(
    context: 'getHistoryByVendorId',
    query: () async {
      final response = await SupabaseService.client
          .from('billing_history')
          .select()
          .eq('vendor_id', vendorId)
          .order('payment_date', ascending: false);
      
      return (response as List)
          .map((json) => BillingHistoryModel.fromJson(json as Map<String, dynamic>))
          .toList();
    },
  );
}

Future<BillingHistoryModel> createHistoryEntry({
  required String vendorId,
  required double amountPaid,
  required DateTime paymentDate,
}) async {
  return SupabaseService.executeQuery<BillingHistoryModel>(
    context: 'createHistoryEntry',
    query: () async {
      final data = {
        'vendor_id': vendorId,
        'amount_paid': amountPaid,
        'payment_date': paymentDate.toIso8601String().split('T')[0],
      };
      
      final response = await SupabaseService.client
          .from('billing_history')
          .insert(data)
          .select()
          .single();
      
      return BillingHistoryModel.fromJson(response);
    },
  );
}
```

---

### 6.3 Add Dashboard Statistics Queries (HIGH)

**File:** `society/lib/features/dashboard/providers/dashboard_stats_provider.dart`

**Add Methods:**
```dart
Future<DashboardStats> getStats() async {
  // Pending maintenance requests count
  final maintenanceCount = await SupabaseService.client
      .from('maintenance_requests')
      .select('*', const FetchOptions(count: CountOption.exact, head: true))
      .eq('status', 'pending');
  
  // Pending maintenance payments
  final paymentsData = await SupabaseService.client
      .from('maintenance_payments')
      .select('status, due_date')
      .in_('status', ['unpaid', 'overdue', 'partial']);
  
  final pendingBills = (paymentsData as List)
      .where((p) => ['unpaid', 'partial'].contains(p['status']))
      .length;
  
  // Total vendors count
  final vendorsCount = await SupabaseService.client
      .from('vendors')
      .select('*', const FetchOptions(count: CountOption.exact, head: true));
  
  return DashboardStats(
    pendingMaintenance: maintenanceCount.count ?? 0,
    pendingBills: pendingBills,
    totalVendors: vendorsCount.count ?? 0,
  );
}
```

---

### 6.4 Add User Deletion (MEDIUM)

**File:** `society/lib/features/users/data/repositories/user_repository.dart`

**Add Method:**
```dart
Future<void> deleteUser(String userId) async {
  await SupabaseService.executeQuery<void>(
    context: 'deleteUser',
    query: () async {
      await SupabaseService.client
          .from('users')
          .delete()
          .eq('user_id', userId);
    },
  );
}
```

---

### 6.5 Add Resident Document Repository (HIGH)

**File:** `society/lib/features/residents/data/repositories/resident_document_repository.dart` (NEW)

**Create:**
```dart
class ResidentDocumentRepository {
  final String _table = 'residents-documents';
  
  Future<List<ResidentDocumentModel>> getDocumentsByResidentId(String residentId) async {
    return SupabaseService.executeQuery<List<ResidentDocumentModel>>(
      context: 'getDocumentsByResidentId',
      query: () async {
        final response = await SupabaseService.client
            .from(_table)
            .select()
            .eq('resident_id', residentId);
        
        return (response as List)
            .map((json) => ResidentDocumentModel.fromJson(json as Map<String, dynamic>))
            .toList();
      },
    );
  }
  
  Future<void> deleteDocument(String documentId) async {
    await SupabaseService.executeQuery<void>(
      context: 'deleteDocument',
      query: () async {
        await SupabaseService.client
            .from(_table)
            .delete()
            .eq('id', documentId);
      },
    );
  }
}
```

---

## Phase 7: Route Parameter Support

### 7.1 Add Route Parameters (MEDIUM)

**File:** `society/lib/main.dart`

**Update Routes:**
```dart
routes: {
  // ... existing routes ...
  '/residents/:id': (context) {
    final id = ModalRoute.of(context)!.settings.arguments as String?;
    return ResidentDetailScreen(residentId: id ?? '');
  },
  '/residents/:id/edit': (context) {
    final id = ModalRoute.of(context)!.settings.arguments as String?;
    return EditResidentScreen(residentId: id ?? '');
  },
  '/vendors/:id': (context) {
    final id = ModalRoute.of(context)!.settings.arguments as String?;
    return VendorDetailScreen(vendorId: id ?? '');
  },
  '/vendors/:vendorId/create-invoice': (context) {
    final vendorId = ModalRoute.of(context)!.settings.arguments as String?;
    return CreateVendorInvoiceScreen(vendorId: vendorId);
  },
  '*': (context) => const NotFoundScreen(), // Catch-all
},
```

**Update Navigation:**
- Update `AppDrawer` to pass route arguments
- Update search results to navigate with IDs

---

## Phase 8: Search Functionality Enhancement

### 8.1 Add Header Search (MEDIUM)

**File:** `society/lib/shared/widgets/app_header.dart`

**Add:**
- Search input field
- Debounced search (300ms)
- Dropdown results
- Navigate to resident/vendor detail on click

**Implementation:**
- Similar to web app `Header.tsx`
- Search residents and vendors
- Show results in dropdown
- Click to navigate

---

## Implementation Priority Matrix

### Critical (Must Fix Immediately)
1. ✅ Custom authentication implementation
2. ✅ Permission system matching ROLE_PERMISSIONS
3. ✅ Primary color fix (#8c52ff)

### High Priority (Fix Soon)
4. ✅ EditResident screen
5. ✅ CreateVendor screen
6. ✅ VendorDetail screen
7. ✅ CreateVendorInvoice screen
8. ✅ Document upload service
9. ✅ Document management in resident screens
10. ✅ Dashboard statistics queries
11. ✅ Vendor invoice repository expansion
12. ✅ Billing history repository expansion

### Medium Priority (Fix When Possible)
13. ✅ CreateUser screen (verify if exists)
14. ✅ NotFound screen
15. ✅ Border radius fixes
16. ✅ Card borders and shadows
17. ✅ Currency formatting fix
18. ✅ Route parameter support
19. ✅ User deletion
20. ✅ Header search

### Low Priority (Polish)
21. ✅ Number formatting utility
22. ✅ H1 font size adjustment
23. ✅ Input border opacity matching

---

## Dependencies Required

### New Packages
```yaml
dependencies:
  file_picker: ^6.0.0  # For document uploads
  shared_preferences: ^2.2.0  # For session storage
  # intl already included
```

### Existing Packages (Verify)
- `crypto` - Password hashing
- `pdf` - PDF generation
- `supabase_flutter` - Supabase client
- `flutter_riverpod` - State management

---

## Testing Checklist

### Authentication
- [ ] Login with email
- [ ] Login with mobile number
- [ ] Invalid credentials show error
- [ ] Session persists on app restart
- [ ] Logout clears session

### Permissions
- [ ] Admin can access all modules
- [ ] Receptionist can access vendors (fixed)
- [ ] Resident can only read (not create/update/delete where restricted)

### CRUD Operations
- [ ] Create resident with documents
- [ ] Edit resident and update documents
- [ ] Create vendor
- [ ] View vendor details with invoices
- [ ] Create vendor invoice
- [ ] Create user
- [ ] Delete user

### UI/UX
- [ ] Primary color matches web (#8c52ff)
- [ ] Border radius matches (cards: 8px, inputs: 6px)
- [ ] Cards have borders and shadows
- [ ] Currency displays with commas (₹1,23,456)

### File Uploads
- [ ] Upload resident documents
- [ ] Delete uploaded documents
- [ ] Upload rent agreement
- [ ] File size validation
- [ ] File type validation

---

## Estimated Implementation Time

- **Critical Fixes:** 2-3 days
- **High Priority:** 5-7 days
- **Medium Priority:** 3-4 days
- **Low Priority:** 1-2 days

**Total:** ~11-16 days of development work

---

## Files Summary

### Files to Create (15)
1. `society/lib/core/services/auth_service.dart`
2. `society/lib/core/services/document_service.dart`
3. `society/lib/features/residents/presentation/screens/edit_resident_screen.dart`
4. `society/lib/features/residents/data/repositories/resident_document_repository.dart`
5. `society/lib/features/residents/data/models/resident_document_model.dart`
6. `society/lib/features/vendors/presentation/screens/create_vendor_screen.dart`
7. `society/lib/features/vendors/presentation/screens/vendor_detail_screen.dart`
8. `society/lib/features/vendors/presentation/screens/create_vendor_invoice_screen.dart`
9. `society/lib/features/users/presentation/screens/create_user_screen.dart` (verify)
10. `society/lib/shared/screens/not_found_screen.dart`
11. `society/lib/features/dashboard/data/models/dashboard_stats_model.dart`

### Files to Modify (20+)
1. `society/lib/features/auth/providers/auth_provider.dart`
2. `society/lib/features/auth/presentation/screens/login_screen.dart`
3. `society/lib/core/utils/permissions.dart`
4. `society/lib/core/theme/app_colors.dart`
5. `society/lib/core/theme/app_theme.dart`
6. `society/lib/core/constants/app_constants.dart`
7. `society/lib/core/utils/formatters.dart`
8. `society/lib/features/residents/presentation/screens/create_resident_screen.dart`
9. `society/lib/features/finance/data/repositories/vendor_invoice_repository.dart`
10. `society/lib/features/finance/data/repositories/billing_history_repository.dart`
11. `society/lib/features/users/data/repositories/user_repository.dart`
12. `society/lib/features/dashboard/providers/dashboard_stats_provider.dart`
13. `society/lib/main.dart`
14. `society/lib/shared/widgets/app_header.dart`
15. `society/lib/shared/widgets/app_drawer.dart`
16. `society/lib/core/constants/app_constants.dart` (routes)
17. `society/pubspec.yaml` (dependencies)

---

## Next Steps

1. **Review this plan** with the team
2. **Prioritize** based on business needs
3. **Start with Critical fixes** (authentication, permissions)
4. **Implement High priority** features (missing screens, document upload)
5. **Polish with Medium/Low** priority fixes
6. **Test thoroughly** after each phase
7. **Deploy incrementally** if possible

---

## Notes

- All code changes should maintain backward compatibility
- Test on both iOS and Android
- Ensure proper error handling for all new features
- Add proper logging for debugging
- Update documentation as features are added

