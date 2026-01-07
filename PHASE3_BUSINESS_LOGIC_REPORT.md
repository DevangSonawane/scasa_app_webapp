# Phase 3: Business Logic & State Management - Analysis Report

**Generated:** $(date)

---

## 3.1 State Management Audit

### Web App State Management

**Redux Store (`store/slices/authSlice.ts`):**
- State: `{ isAuthenticated: boolean, user: User | null, isLoading: boolean }`
- Actions: `setUser`, `setLoading`, `logout`
- Usage: Global auth state

**React Context (`contexts/AuthContext.tsx`):**
- Provides: `{ user, isAuthenticated, login, signup, logout, isLoading }`
- Wraps Redux store
- Session restoration on mount

**TanStack Query:**
- Used for server state caching
- QueryClient configured in App.tsx

### Flutter App State Management

**Riverpod Providers:**
- `authProvider`: `StateNotifierProvider<AuthNotifier, UserModel?>`
- Feature-specific providers: `residentsNotifierProvider`, `vendorsNotifierProvider`, etc.
- All use `StateNotifier` pattern

**Comparison:**
| Aspect | Web App | Flutter App | Status |
|--------|---------|-------------|--------|
| **Auth State** | Redux + Context | Riverpod StateNotifier | ✅ Equivalent |
| **Server State** | TanStack Query | Riverpod AsyncValue | ✅ Equivalent |
| **State Structure** | `{ isAuthenticated, user, isLoading }` | `UserModel?` (null = not authenticated) | ⚠️ **DIFFERENT** (no explicit isLoading) |
| **Session Restore** | localStorage check on mount | Supabase Auth session check | ⚠️ **DIFFERENT APPROACH** |

**Mismatch:** Flutter doesn't have explicit `isLoading` state in auth provider, while web app does.

---

## 3.2 Form Validation Rules Comparison

### Login Form

| Field | Web Validation | Flutter Validation | Status |
|-------|---------------|-------------------|--------|
| **Email/Mobile** | Required (client-side check) | `Validators.emailOrPhone()` - email regex or 10-digit phone | ✅ MATCH |
| **Password** | Required | `Validators.password()` - required, min 6 chars | ✅ MATCH |

### Create Resident Form

| Field | Web Validation | Flutter Validation | Status |
|-------|---------------|-------------------|--------|
| **Owner Name** | `required` | `Validators.required()` | ✅ MATCH |
| **Flat Number** | `required` | `Validators.required()` | ✅ MATCH |
| **Phone Number** | `required` | `Validators.phone()` - 10 digits | ✅ MATCH |
| **Email** | Optional | `Validators.email()` (if provided) | ✅ MATCH |
| **Residency Type** | Required | Required (dropdown) | ✅ MATCH |
| **Rent Agreement** | Optional (for rented) | File upload validation | ⚠️ **NEEDS VERIFICATION** |

### Create User Form

| Field | Web Validation | Flutter Validation | Status |
|-------|---------------|-------------------|--------|
| **User Name** | Required | `Validators.required()` | ✅ MATCH |
| **Email** | Required, email format | `Validators.email()` | ✅ MATCH |
| **Mobile** | Required | `Validators.phone()` - 10 digits | ✅ MATCH |
| **Password** | Required, min 6 chars | `Validators.password()` - min 6 | ✅ MATCH |
| **Confirm Password** | Must match password | Cross-field validation | ✅ MATCH |
| **Flat Number** | Required for residents | Required for residents | ✅ MATCH |

### Settings (Password Reset)

| Field | Web Validation | Flutter Validation | Status |
|-------|---------------|-------------------|--------|
| **Identifier** | Required | `Validators.required()` | ✅ MATCH |
| **New Password** | Required, min 6 chars | Required, min 6 chars | ✅ MATCH |
| **Confirm Password** | Must match | Must match | ✅ MATCH |

**Status:** ✅ Validation rules match between apps

---

## 3.3 Data Transformation Comparison

### Date Formatting

**Web App:**
- Uses JavaScript `Date` methods
- `toLocaleDateString()` for display
- `toISOString()` for API

**Flutter App (`formatters.dart`):**
- `AppFormatters.date()`: `MMM d, yyyy` (e.g., "Jan 15, 2024")
- `AppFormatters.dateShort()`: `dd/MM/yyyy` (e.g., "15/01/2024")
- `AppFormatters.dateTime()`: `MMM d, yyyy, h:mm a`
- `AppFormatters.relativeTime()`: "X days ago", etc.

**Comparison:**
- Web: `new Date(date).toLocaleDateString()` → varies by locale
- Flutter: Consistent format `MMM d, yyyy`
- **Status:** ⚠️ **DIFFERENT** - Web uses locale-specific, Flutter uses fixed format

### Currency Formatting

**Web App:**
- Uses `toLocaleString('en-IN')` for Indian number format
- Example: `₹1,23,456`

**Flutter App:**
- `AppFormatters.currency()`: `₹${amount.toStringAsFixed(0)}`
- Example: `₹123456` (no comma formatting)

**Status:** ⚠️ **MISMATCH** - Flutter doesn't format with commas

**Recommendation:** Update Flutter formatter:
```dart
static String currency(double amount) {
  final formatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );
  return formatter.format(amount);
}
```

### Number Formatting

**Web App:**
- Uses `toLocaleString('en-IN')` for numbers
- Example: `1,23,456`

**Flutter App:**
- No number formatting utility
- Uses `toString()` or `toStringAsFixed()`

**Status:** ⚠️ **MISSING** - Flutter needs number formatting

---

## 3.4 Permission System Comparison

### Web App ROLE_PERMISSIONS

```typescript
admin: [
  { module: 'dashboard', actions: ['read', 'write', 'delete', 'admin'] },
  { module: 'residents', actions: ['read', 'write', 'delete', 'admin'] },
  { module: 'maintenance', actions: ['read', 'write', 'delete', 'admin'] },
  { module: 'maintenance_payments', actions: ['read', 'write', 'delete', 'admin'] },
  { module: 'vendors', actions: ['read', 'write', 'delete', 'admin'] },
  { module: 'users', actions: ['read', 'write', 'delete', 'admin'] },
  // ... all modules
],
receptionist: [
  { module: 'dashboard', actions: ['read'] },
  { module: 'residents', actions: ['read', 'write', 'delete'] },
  { module: 'notices', actions: ['read', 'write', 'delete'] },
  { module: 'maintenance', actions: ['read', 'write', 'delete'] },
  { module: 'maintenance_payments', actions: ['read', 'write', 'delete'] },
  { module: 'vendors', actions: ['read', 'write', 'delete'] },
  // ... most modules except 'users'
],
resident: [
  { module: 'dashboard', actions: ['read'] },
  { module: 'residents', actions: ['read'] },
  { module: 'notices', actions: ['read'] },
  { module: 'maintenance', actions: ['read'] },
  { module: 'maintenance_payments', actions: ['read'] },
  { module: 'vendors', actions: ['read'] },
],
```

### Flutter App Permissions

```dart
// Hardcoded switch statements
canView(role, module):
  - Admin: true (all)
  - Receptionist: module != 'users' && module != 'vendors' && module != 'helpers'
  - Resident: specific modules only

canCreate(role, module):
  - Admin: true (all)
  - Receptionist: only 'complaints' || 'permissions'
  - Resident: 'complaints' || 'permissions' || 'helpers' || 'maintenance'

canUpdate(role, module):
  - Admin: true (all)
  - Receptionist: 'complaints' || 'permissions' || 'maintenance'
  - Resident: 'complaints' || 'permissions'

canDelete(role, module):
  - Admin: true (all)
  - Receptionist: false
  - Resident: false
```

### Critical Mismatches

1. **Receptionist Permissions:**
   - **Web:** Can view/update/delete vendors
   - **Flutter:** Cannot view vendors (`module != 'vendors'`)
   - **Impact:** Receptionist cannot access vendors in Flutter

2. **Receptionist Permissions:**
   - **Web:** Can view/update/delete maintenance_payments
   - **Flutter:** Can view (via `canViewAllPayments`) but update/delete not explicitly checked
   - **Impact:** May have permission issues

3. **Resident Permissions:**
   - **Web:** Can only READ maintenance, maintenance_payments, vendors
   - **Flutter:** Can CREATE maintenance requests (different from web)
   - **Status:** ⚠️ **DIFFERENT** - Flutter allows more than web

4. **Module Names:**
   - **Web:** Uses `'maintenance'` for maintenance requests
   - **Flutter:** Uses `'maintenance'` for maintenance requests, `'maintenance_payments'` for payments
   - **Status:** ✅ MATCH

**Recommendation:** Flutter should implement the same ROLE_PERMISSIONS structure as web app for consistency.

---

## Summary

### ✅ Matched: Validation rules, basic state management
### ⚠️ Mismatched: Date formatting, currency formatting, permission logic
### ❌ Missing: Number formatting utility, consistent permission structure

