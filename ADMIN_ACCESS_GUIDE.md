# 🔐 TalkFriendly Admin Panel Access Guide

## 📋 Overview

Your TalkFriendly application has a **complete admin dashboard** with the following features:

### Admin Dashboard Features:
- ✅ Platform statistics (users, listeners, appointments, revenue)
- ✅ Revenue tracking and financial overview
- ✅ User growth analytics with charts
- ✅ Listener application approval system
- ✅ Recent activity monitoring
- ✅ Comprehensive admin activity logging
- ✅ Role-based permissions system

---

## 🚀 How to Access Admin Panel

### Step 1: Check if Admin Tables Exist

First, run this in **Supabase SQL Editor**:

```sql
-- Check if admin system tables exist
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name LIKE 'admin%'
ORDER BY table_name;
```

**Expected tables:**
- `admin_roles`
- `admin_users`
- `admin_permissions`
- `admin_sessions`
- `admin_activity_log`

---

### Step 2: Run Admin System Migration (if tables don't exist)

If the admin tables don't exist, run this migration:

**Location:** `migrations/008_admin_and_verification_system.sql`

1. Open Supabase Dashboard → SQL Editor
2. Click "New Query"
3. Copy the entire contents of `migrations/008_admin_and_verification_system.sql`
4. Click "Run"

---

### Step 3: Create Your Super Admin Account

You have **TWO OPTIONS**:

#### Option A: Use the Script (Recommended)

1. Make sure you have `.env.local` with these variables:
   ```env
   NEXT_PUBLIC_SUPABASE_URL=your_supabase_url
   SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
   ```

2. Run the script:
   ```bash
   npm run create-super-admin
   ```

3. Follow the prompts:
   - Enter your email
   - Enter a password (min 8 characters)
   - Enter a username
   - Enter your full name

#### Option B: Create Admin Manually via SQL

Run this in **Supabase SQL Editor** (replace with your details):

```sql
-- Step 1: Create a regular user account first
-- Go to Supabase Dashboard → Authentication → Add User manually
-- Email: admin@yourdomain.com
-- Password: YourSecurePassword123
-- Auto Confirm User: YES

-- Step 2: Get the user_id from auth.users
SELECT id, email FROM auth.users WHERE email = 'admin@yourdomain.com';
-- Copy the id (UUID)

-- Step 3: Update profile to admin type
UPDATE public.profiles 
SET account_type = 'admin'
WHERE id = 'PASTE_USER_ID_HERE';

-- Step 4: Create super_admin role (if not exists)
INSERT INTO public.admin_roles (role_name, role_description, is_super_admin)
VALUES ('super_admin', 'Super Administrator with full access', true)
ON CONFLICT (role_name) DO NOTHING;

-- Step 5: Get the role_id
SELECT id FROM public.admin_roles WHERE role_name = 'super_admin';
-- Copy the id

-- Step 6: Create admin_user record
INSERT INTO public.admin_users (
  user_id,
  role_id,
  is_active,
  created_at,
  updated_at
)
VALUES (
  'PASTE_USER_ID_HERE',
  'PASTE_ROLE_ID_HERE',
  true,
  NOW(),
  NOW()
);

-- Step 7: Verify admin user was created
SELECT 
  au.id,
  p.email,
  p.full_name,
  p.account_type,
  ar.role_name,
  au.is_active
FROM public.admin_users au
JOIN public.profiles p ON au.user_id = p.id
JOIN public.admin_roles ar ON au.role_id = ar.id;
```

---

### Step 4: Login to Admin Panel

1. **Navigate to:** `http://localhost:3000/admin/login`

2. **Enter your credentials:**
   - Email: (the email you created)
   - Password: (the password you set)

3. **After successful login, you'll be redirected to:**
   `http://localhost:3000/admin/dashboard`

---

## 📊 Admin Dashboard Pages

Once logged in, you have access to:

### 1. **Main Dashboard** (`/admin/dashboard`)
   - Total users, listeners, appointments
   - Revenue metrics
   - User growth charts
   - Pending listener applications
   - Recent activity

### 2. **Listener Applications** (`/admin/listener-applications`)
   - View all listener registration applications
   - Approve/reject applications
   - Request additional information
   - View verification documents

### 3. **Individual Application Review** (`/admin/listener-applications/[id]`)
   - Detailed application view
   - Professional credentials
   - Uploaded documents
   - Review notes and actions

---

## 🔧 Troubleshooting

### Issue 1: "Admin account not found or inactive"

**Solution:** Run this to check your admin user:

```sql
SELECT 
  p.id,
  p.email,
  p.account_type,
  au.is_active,
  ar.role_name
FROM public.profiles p
LEFT JOIN public.admin_users au ON p.id = au.user_id
LEFT JOIN public.admin_roles ar ON au.role_id = ar.id
WHERE p.email = 'your-email@example.com';
```

If `account_type` is not 'admin':
```sql
UPDATE public.profiles 
SET account_type = 'admin' 
WHERE email = 'your-email@example.com';
```

If `admin_users` row doesn't exist, create it using Step 6 from Option B above.

---

### Issue 2: "Access denied. Admin privileges required."

**Solution:** Your profile doesn't have admin account_type. Run:

```sql
UPDATE public.profiles 
SET account_type = 'admin' 
WHERE id = 'YOUR_USER_ID';
```

---

### Issue 3: Can't see the admin login page

**Solution:** Make sure your dev server is running:
```bash
npm run dev
```

Then navigate to: `http://localhost:3000/admin/login`

---

## 🔑 Admin Permissions System

The admin system has role-based permissions:

### Super Admin
- Full access to all features
- Can manage other admins
- Can view all reports
- Can approve/reject listeners

### Regular Admin Roles (you can create custom roles)
- Limited permissions based on role configuration
- Defined in `admin_roles` and `admin_permissions` tables

---

## 📝 Quick Start Checklist

- [ ] Run `migrations/008_admin_and_verification_system.sql` in Supabase
- [ ] Create admin user via script OR manually
- [ ] Navigate to `http://localhost:3000/admin/login`
- [ ] Login with your admin credentials
- [ ] Access dashboard at `http://localhost:3000/admin/dashboard`

---

## 🆘 Need Help?

If you're still having issues:

1. **Check Supabase logs** for any errors
2. **Verify tables exist** using the query in Step 1
3. **Check your user's account_type** in profiles table
4. **Verify admin_users record exists** for your user

Run this comprehensive check:

```sql
-- Comprehensive admin access check
SELECT 
  'Auth User' as check_type,
  au.id,
  au.email,
  au.created_at
FROM auth.users au
WHERE au.email = 'your-email@example.com'

UNION ALL

SELECT 
  'Profile' as check_type,
  p.id,
  p.email,
  p.account_type::text
FROM public.profiles p
WHERE p.email = 'your-email@example.com'

UNION ALL

SELECT 
  'Admin User' as check_type,
  adu.id::text,
  ar.role_name,
  adu.is_active::text
FROM public.admin_users adu
JOIN public.admin_roles ar ON adu.role_id = ar.id
JOIN public.profiles p ON adu.user_id = p.id
WHERE p.email = 'your-email@example.com';
```

All three rows should exist for successful admin login!

---

## 🎯 Summary

**Admin Panel URL:** `http://localhost:3000/admin/login`

**What you need:**
1. ✅ Admin tables (from migration 008)
2. ✅ User account with `account_type = 'admin'` in profiles
3. ✅ Record in `admin_users` table
4. ✅ Record in `admin_roles` table (super_admin)

**Features you get:**
- Complete dashboard with analytics
- Listener application approval workflow
- Financial tracking
- User management
- Activity logging
