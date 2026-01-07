# Phase 1: API Endpoint Deep Dive - Complete Mapping Report

**Generated:** $(date)  
**Web App:** `soc_managment/` (React/TypeScript)  
**Flutter App:** `society/` (Flutter/Dart)

---

## 1.1 Complete API Inventory

### Web App Supabase Queries

#### Dashboard (`Dashboard.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `maintenance_requests` | SELECT (count) | `select('*', { count: 'exact', head: true })` | `.eq('status', 'pending')` | None |
| `maintenance_payments` | SELECT | `select('status, due_date')` | `.in('status', ['unpaid', 'overdue', 'partial'])` | None |
| `vendors` | SELECT (count) | `select('*', { count: 'exact', head: true })` | None | None |

#### Residents (`Residents.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `residents` | SELECT | `select('*')` | None | `.order('created_at', { ascending: false })` |
| `residents` | DELETE | `delete()` | `.eq('id', residentId)` | None |

#### CreateResident (`CreateResident.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `residents-documents` | SELECT | `select('*')` | `.eq('resident_id', residentId)` | None |
| `residents-documents` | DELETE | `delete()` | `.eq('id', documentId)` | None |
| `residents` | INSERT | `insert([residentData])` | None | None |

#### Maintenance (`Maintenance.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `maintenance_requests` | SELECT | `select('*')` | None | `.order('date_requested', { ascending: false })` |
| `maintenance_requests` | INSERT | `insert([requestData])` | None | None |
| `maintenance_requests` | UPDATE | `update(updateData)` | `.eq('id', requestId)` | None |

#### MaintenancePayments (`MaintenancePayments.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `maintenance_payments` | SELECT | `select('*')` | None | `.order('year', { ascending: false }).order('month', { ascending: false }).order('flat_number', { ascending: true })` |
| `residents` | SELECT | `select('id, flat_number, owner_name')` | None | None |
| `maintenance_payments` | SELECT | `select('flat_number')` | `.eq('year', year).eq('month', month)` | None |
| `maintenance_payments` | INSERT | `insert(newPayments)` | None | None |
| `maintenance_payments` | UPDATE | `update({ amount: invoiceTotal })` | `.eq('id', paymentId)` | None |
| `maintenance_payments` | UPDATE | `update(updateData)` | `.eq('id', paymentId)` | None |

#### NoticeBoard (`NoticeBoard.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `notices` | SELECT | `select('*')` | `.eq('is_archived', false)` | `.order('date', { ascending: false })` |
| `notices` | INSERT | `insert([noticeData])` | None | None |
| `notices` | UPDATE | `update({ title, content, priority, category, date })` | `.eq('id', noticeId)` | None |
| `notices` | UPDATE | `update({ is_archived: true })` | `.eq('id', noticeId)` | None |

#### Vendors (`Vendors.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `vendors` | SELECT | `select('*')` | None | `.order('created_at', { ascending: false })` |
| `vendors` | DELETE | `delete()` | `.eq('id', vendorId)` | None |
| `vendors` | UPDATE | `update({ paid_bill, outstanding_bill })` | `.eq('id', vendorId)` | None |
| `billing_history` | INSERT | `insert({ vendor_id, amount_paid, payment_date })` | None | None |

#### VendorDetail (`VendorDetail.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `vendors` | SELECT | `select('*')` | `.eq('id', vendorId)` | None |
| `vendor_invoices` | SELECT | `select('*')` | `.eq('vendor_id', vendorId)` | None |
| `billing_history` | SELECT | `select('*')` | `.eq('vendor_id', vendorId)` | None |

#### CreateVendorInvoice (`CreateVendorInvoice.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `vendors` | SELECT | `select('*')` | None | None |
| `vendor_invoices` | INSERT | `insert({ vendor_id, invoice_number, ... })` | None | None |
| `vendors` | UPDATE | `update({ total_bill, outstanding_bill })` | `.eq('id', vendorId)` | None |

#### UsersList (`UsersList.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `users` | SELECT | `select('*')` | None | None |
| `users` | DELETE | `delete()` | `.eq('user_id', userId)` | None |

#### CreateUser (`CreateUser.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `users` | SELECT | `select('*')` | `.or('email.eq.${email},mobile_number.eq.${mobile}')` | None |
| `users` | INSERT | `insert({ user_name, email, mobile_number, password_hash, role, flat_no })` | None | None |

#### Settings (`Settings.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `users` | SELECT | `select('user_id, mobile_number, user_name, email')` | `.or('email.eq.${input},mobile_number.eq.${input},user_name.ilike.%${input}%')` | None |
| `users` | UPDATE | `update({ password_hash })` | `.eq('user_id', userId)` | None |

#### Profile (`Profile.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `users` | SELECT | `select('*')` | `.eq('user_id', userId)` | None |

#### ResidentDetail (`ResidentDetail.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `residents` | SELECT | `select('*')` | `.eq('id', residentId)` | None |
| `residents` | DELETE | `delete()` | `.eq('id', residentId)` | None |

#### EditResident (`EditResident.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `residents` | SELECT | `select('*')` | `.eq('id', residentId)` | None |
| `residents-documents` | SELECT | `select('*')` | `.eq('resident_id', residentId)` | None |
| `residents-documents` | DELETE | `delete()` | `.eq('id', documentId)` | None |
| `residents` | SELECT | `select('rent_agreement_url')` | `.eq('id', residentId)` | None |
| `residents` | UPDATE | `update(residentData)` | `.eq('id', residentId)` | None |

#### AuthContext (`AuthContext.tsx`)
| Table | Operation | Query Details | Filters | Ordering |
|-------|-----------|--------------|---------|----------|
| `users` | SELECT | `select('*')` | `.eq('user_id', userId)` | None |
| `users` | SELECT | `select('*')` | `.or('email.eq.${emailOrMobile},mobile_number.eq.${emailOrMobile}')` | None |
| `users` | SELECT | `select('*')` | `.or('email.eq.${email}${mobile ? ',mobile_number.eq.${mobile}' : ''}')` | None |
| `users` | INSERT | `insert({ user_name, email, mobile_number, password_hash, role, flat_no })` | None | None |

---

### Flutter App Supabase Queries

#### Maintenance Requests Repository
| Method | Table | Operation | Query Details | Filters | Ordering |
|--------|-------|-----------|--------------|---------|----------|
| `getRequests()` | `maintenance_requests` | SELECT | `select()` | None | `.order('date_requested', ascending: false)` |
| `getRequestById()` | `maintenance_requests` | SELECT | `select()` | `.eq('id', id)` | None |
| `createRequest()` | `maintenance_requests` | INSERT | `insert(data)` | None | None |
| `updateRequest()` | `maintenance_requests` | UPDATE | `update(data)` | `.eq('id', id)` | None |
| `deleteRequest()` | `maintenance_requests` | DELETE | `delete()` | `.eq('id', id)` | None |

#### Maintenance Payments Repository
| Method | Table | Operation | Query Details | Filters | Ordering |
|--------|-------|-----------|--------------|---------|----------|
| `getPayments()` | `maintenance_payments` | SELECT | `select()` | None | `.order('year', ascending: false).order('month', ascending: false).order('flat_number')` |
| `getPaymentById()` | `maintenance_payments` | SELECT | `select()` | `.eq('id', id)` | None |
| `createPayment()` | `maintenance_payments` | INSERT | `insert(data)` | None | None |
| `updatePayment()` | `maintenance_payments` | UPDATE | `update(data)` | `.eq('id', id)` | None |
| `deletePayment()` | `maintenance_payments` | DELETE | `delete()` | `.eq('id', id)` | None |
| `generatePaymentsForMonth()` | `maintenance_payments` | INSERT | `insert(paymentsData)` | None | None |
| `getPaymentsByFlatNumber()` | `maintenance_payments` | SELECT | `select()` | `.eq('flat_number', flatNumber)` | `.order('year', ascending: false).order('month', ascending: false)` |

#### Vendors Repository
| Method | Table | Operation | Query Details | Filters | Ordering |
|--------|-------|-----------|--------------|---------|----------|
| `getVendors()` | `vendors` | SELECT | `select()` | None | `.order('created_at', ascending: false)` |
| `getVendorById()` | `vendors` | SELECT | `select()` | `.eq('id', id)` | None |
| `createVendor()` | `vendors` | INSERT | `insert(data)` | None | None |
| `updateVendor()` | `vendors` | UPDATE | `update(data)` | `.eq('id', id)` | None |
| `deleteVendor()` | `vendors` | DELETE | `delete()` | `.eq('id', id)` | None |

#### Notice Repository
| Method | Table | Operation | Query Details | Filters | Ordering |
|--------|-------|-----------|--------------|---------|----------|
| `getNotices()` | `notices` | SELECT | `select()` | `.eq('is_archived', false)` | `.order('date', ascending: false)` |
| `getNoticeById()` | `notices` | SELECT | `select()` | `.eq('id', id)` | None |
| `createNotice()` | `notices` | INSERT | `insert(data)` | None | None |
| `updateNotice()` | `notices` | UPDATE | `update(data)` | `.eq('id', id)` | None |

#### User Repository
| Method | Table | Operation | Query Details | Filters | Ordering |
|--------|-------|-----------|--------------|---------|----------|
| `getUsers()` | `users` | SELECT | `select()` | None | `.order('created_at', ascending: false)` |
| `getUserById()` | `users` | SELECT | `select()` | `.eq('user_id', id)` | None |
| `createUser()` | `users` | INSERT | `insert(data)` | None | None |
| `updateUser()` | `users` | UPDATE | `update(data)` | `.eq('user_id', id)` | None |

#### Resident Repository
| Method | Table | Operation | Query Details | Filters | Ordering |
|--------|-------|-----------|--------------|---------|----------|
| `getResidents()` | `residents` | SELECT | `select()` | None | `.order('created_at', ascending: false)` |
| `getResidentById()` | `residents` | SELECT | `select()` | `.eq('id', id)` | None |
| `createResident()` | `residents` | INSERT | `insert(data)` | None | None |
| `updateResident()` | `residents` | UPDATE | `update(data)` | `.eq('id', id)` | None |
| `deleteResident()` | `residents` | DELETE | `delete()` | `.eq('id', id)` | None |

---

## 1.2 API Comparison Matrix

| Table | Operation | Web App Location | Flutter App Location | Status | Notes |
|-------|-----------|------------------|---------------------|--------|-------|
| `maintenance_requests` | SELECT (count) | `Dashboard.tsx:38-41` | ❌ MISSING | **MISSING** | Dashboard stats query not in Flutter |
| `maintenance_requests` | SELECT (all) | `Maintenance.tsx:59-61` | `maintenance_request_repository.dart:8-22` | ✅ MATCH | Both order by `date_requested` desc |
| `maintenance_requests` | INSERT | `Maintenance.tsx:157-158` | `maintenance_request_repository.dart:47-69` | ✅ MATCH | Both insert request data |
| `maintenance_requests` | UPDATE | `Maintenance.tsx:198-200` | `maintenance_request_repository.dart:71-89` | ✅ MATCH | Both update by id |
| `maintenance_payments` | SELECT (all) | `MaintenancePayments.tsx:102-106` | `maintenance_payment_repository.dart:8-24` | ✅ MATCH | Both order by year, month, flat_number |
| `maintenance_payments` | SELECT (filtered) | `MaintenancePayments.tsx:206-207` | `maintenance_payment_repository.dart:143-159` | ✅ MATCH | Flutter has `getPaymentsByFlatNumber` |
| `maintenance_payments` | INSERT (bulk) | `MaintenancePayments.tsx:244-245` | `maintenance_payment_repository.dart:100-140` | ✅ MATCH | Both generate payments for month |
| `maintenance_payments` | UPDATE | `MaintenancePayments.tsx:385-386, 599-600` | `maintenance_payment_repository.dart:68-86` | ✅ MATCH | Both update payment |
| `residents` | SELECT (all) | `Residents.tsx:84-86` | `resident_repository.dart:8-32` | ✅ MATCH | Both order by `created_at` desc |
| `residents` | SELECT (by id) | `ResidentDetail.tsx:63-64` | `resident_repository.dart:34-56` | ✅ MATCH | Both select by id |
| `residents` | INSERT | `CreateResident.tsx:291-293` | `resident_repository.dart:58+` | ✅ MATCH | Both insert resident data |
| `residents` | UPDATE | `EditResident.tsx:361-362` | `resident_repository.dart:updateResident()` | ✅ MATCH | Both update by id |
| `residents` | DELETE | `Residents.tsx:148-149` | `resident_repository.dart:deleteResident()` | ✅ MATCH | Both delete by id |
| `residents-documents` | SELECT | `CreateResident.tsx:124` | ❌ MISSING | **MISSING** | Document management not in Flutter |
| `residents-documents` | DELETE | `CreateResident.tsx:134, EditResident.tsx:204` | ❌ MISSING | **MISSING** | Document deletion not in Flutter |
| `notices` | SELECT | `NoticeBoard.tsx:52-55` | `notice_repository.dart:8-23` | ✅ MATCH | Both filter `is_archived=false`, order by date |
| `notices` | INSERT | `NoticeBoard.tsx:138-139` | `notice_repository.dart:48-65` | ✅ MATCH | Both insert notice data |
| `notices` | UPDATE | `NoticeBoard.tsx:193-201, 222-224` | `notice_repository.dart:67+` | ✅ MATCH | Both update notice |
| `vendors` | SELECT (all) | `Vendors.tsx:63-65` | `vendor_repository.dart:8-22` | ✅ MATCH | Both order by `created_at` desc |
| `vendors` | SELECT (by id) | `VendorDetail.tsx:77-78` | `vendor_repository.dart:24-45` | ✅ MATCH | Both select by id |
| `vendors` | INSERT | `CreateVendor.tsx:70-72` | `vendor_repository.dart:47-64` | ✅ MATCH | Both insert vendor data |
| `vendors` | UPDATE | `Vendors.tsx:128-129, CreateVendorInvoice.tsx:243-244` | `vendor_repository.dart:66-84` | ✅ MATCH | Both update vendor |
| `vendors` | DELETE | `Vendors.tsx:81-82` | `vendor_repository.dart:86-96` | ✅ MATCH | Both delete by id |
| `vendor_invoices` | SELECT | `VendorDetail.tsx:97-98` | ❌ MISSING | **MISSING** | Vendor invoice queries not mapped |
| `vendor_invoices` | INSERT | `CreateVendorInvoice.tsx:211-226` | ❌ MISSING | **MISSING** | Vendor invoice creation not mapped |
| `billing_history` | SELECT | `VendorDetail.tsx:115-116` | ❌ MISSING | **MISSING** | Billing history queries not mapped |
| `billing_history` | INSERT | `Vendors.tsx:139-140` | ❌ MISSING | **MISSING** | Billing history insert not mapped |
| `users` | SELECT (all) | `UsersList.tsx:48-49` | `user_repository.dart:8-22` | ✅ MATCH | Both select all users |
| `users` | SELECT (by id) | `Profile.tsx:38-41, AuthContext.tsx:53-56` | `user_repository.dart:24-45` | ✅ MATCH | Both select by user_id |
| `users` | SELECT (by email/mobile) | `AuthContext.tsx:100-103, Settings.tsx:50-53` | ❌ MISSING | **MISSING** | Email/mobile lookup not in repository |
| `users` | INSERT | `CreateUser.tsx:110-119, AuthContext.tsx:155-164` | `user_repository.dart:47-63` | ✅ MATCH | Both insert user data |
| `users` | UPDATE | `Settings.tsx:112-113` | `user_repository.dart:65+` | ✅ MATCH | Both update user |
| `users` | DELETE | `UsersList.tsx:66-67` | ❌ MISSING | **MISSING** | User deletion not in repository |

---

## 1.3 Missing Queries in Flutter

### Critical Missing Queries

1. **Dashboard Statistics Queries**
   - `maintenance_requests` count with `status='pending'` filter
   - `maintenance_payments` filtered by status
   - `vendors` count query
   - **Impact:** Dashboard stats not matching web app
   - **Location:** `society/lib/features/dashboard/providers/dashboard_stats_provider.dart`

2. **Resident Documents Management**
   - `residents-documents` SELECT queries
   - `residents-documents` DELETE queries
   - **Impact:** Document upload/management not available in Flutter
   - **Location:** Need new repository `resident_document_repository.dart`

3. **Vendor Invoice Queries**
   - `vendor_invoices` SELECT (by vendor_id)
   - `vendor_invoices` INSERT
   - **Impact:** Vendor invoice management incomplete
   - **Location:** `society/lib/features/finance/data/repositories/vendor_invoice_repository.dart` (needs expansion)

4. **Billing History Queries**
   - `billing_history` SELECT (by vendor_id)
   - `billing_history` INSERT
   - **Impact:** Payment history tracking incomplete
   - **Location:** `society/lib/features/finance/data/repositories/billing_history_repository.dart` (needs expansion)

5. **User Lookup Queries**
   - `users` SELECT by email or mobile number (for login)
   - `users` SELECT by username/email/mobile (for password reset)
   - **Impact:** Authentication and password reset may not work correctly
   - **Location:** `society/lib/features/auth/providers/auth_provider.dart` (has direct queries, should be in repository)

6. **User Deletion**
   - `users` DELETE query
   - **Impact:** Cannot delete users in Flutter app
   - **Location:** `society/lib/features/users/data/repositories/user_repository.dart`

---

## 1.4 Query Parameter Mismatches

### Ordering Differences
- **Web:** Uses `.order('created_at', { ascending: false })` (object syntax)
- **Flutter:** Uses `.order('created_at', ascending: false)` (named parameter)
- **Status:** ✅ Equivalent (syntax difference only)

### Filter Syntax
- **Web:** Uses `.or('email.eq.${value},mobile_number.eq.${value}')` (string template)
- **Flutter:** Uses `.or('email.eq.$value,mobile_number.eq.$value')` (string interpolation)
- **Status:** ✅ Equivalent (syntax difference only)

### Count Queries
- **Web:** Uses `select('*', { count: 'exact', head: true })`
- **Flutter:** ❌ Missing count queries in repositories
- **Status:** ⚠️ **MISMATCH** - Flutter needs count query support

---

## 1.5 Authentication Flow Comparison

### Web App Authentication (`AuthContext.tsx`)
1. **Login Flow:**
   - Query: `users` table with `.or('email.eq.${emailOrMobile},mobile_number.eq.${emailOrMobile}')`
   - Password verification: `verifyPassword(password, data.password_hash)` (SHA-256)
   - Session: Stores in `localStorage` as `currentUser`
   - Auto-restore: Checks `localStorage` on mount

2. **Signup Flow:**
   - Check existing: `.or('email.eq.${email}${mobile ? ',mobile_number.eq.${mobile}' : ''}')`
   - Insert: `users` table with hashed password
   - Auto-login: After successful signup

3. **Session Management:**
   - Storage: `localStorage.getItem('currentUser')`
   - Verification: Queries database to verify user still exists
   - Logout: Clears `localStorage`

### Flutter App Authentication (`auth_provider.dart`)
1. **Login Flow:**
   - Uses Supabase Auth: `signInWithPassword(email, password)`
   - Phone lookup: Queries `users` table to find email by phone
   - Fallback strategies: Multiple retry attempts, signup fallback
   - Session: Uses Supabase Auth session (not custom users table)

2. **Signup Flow:**
   - Uses Supabase Auth: `signUp(email, password)`
   - Creates user record in `users` table separately
   - Multiple retry strategies

3. **Session Management:**
   - Storage: Supabase Auth session (secure storage)
   - Verification: `_supabase.auth.currentSession`
   - Logout: `_supabase.auth.signOut()`

### Authentication Mismatches

| Feature | Web App | Flutter App | Status |
|---------|---------|-------------|--------|
| **Password Storage** | Custom `users` table with `password_hash` | Supabase Auth (separate system) | ⚠️ **MISMATCH** |
| **Password Hashing** | SHA-256 via `hashPassword()` | Supabase Auth handles | ⚠️ **MISMATCH** |
| **Login Method** | Direct query to `users` table | Supabase Auth `signInWithPassword` | ⚠️ **MISMATCH** |
| **Session Storage** | `localStorage` (JSON) | Supabase Auth session | ⚠️ **MISMATCH** |
| **User Lookup** | Query by email OR mobile | Query by mobile to get email, then auth | ⚠️ **DIFFERENT APPROACH** |

**Critical Issue:** Web app uses custom password authentication with SHA-256 hashing stored in `users` table, while Flutter uses Supabase Auth. These are **incompatible** systems.

**Additional Finding:** Flutter app DOES have SHA-256 password hashing implemented in:
- `settings_screen.dart` (password reset)
- `create_user_screen.dart` (user creation)
- `edit_user_screen.dart` (user editing)

However, the login flow (`auth_provider.dart`) uses Supabase Auth instead of custom authentication, creating an inconsistency.

**Recommendation:** Flutter app should implement the same custom authentication flow as web app to maintain parity. The password hashing infrastructure exists, but login needs to be updated to query `users` table directly and verify password hash.

---

## 1.6 Error Handling Comparison

### Web App Error Handling
- Uses `toast.error()` for user-facing errors
- Console logging for debugging
- Basic try-catch blocks
- Error messages: Generic ("Failed to load...") or specific from Supabase

### Flutter App Error Handling
- Uses `SupabaseService.executeQuery()` wrapper
- Centralized error handling in `SupabaseService`
- Logger service for structured logging
- PGRST116 error handling (not found)
- More robust error handling pattern

**Status:** ✅ Flutter has better error handling structure

---

## Summary

### ✅ Matched Queries: 20
### ⚠️ Missing Queries: 6
### ⚠️ Mismatched Approaches: 1 (Authentication)

### Priority Fixes Needed:
1. **CRITICAL:** Implement custom authentication matching web app (SHA-256 password hashing)
2. **HIGH:** Add dashboard statistics queries
3. **HIGH:** Add resident document management
4. **MEDIUM:** Expand vendor invoice and billing history repositories
5. **MEDIUM:** Add user deletion functionality
6. **LOW:** Add count query support in repositories

