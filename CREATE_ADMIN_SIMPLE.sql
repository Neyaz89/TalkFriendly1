-- ============================================================================
-- CREATE ADMIN ACCOUNT FOR talkfriendly1@gmail.com
-- Simple version - just run this!
-- ============================================================================

-- Step 1: Check what admin tables exist
SELECT 
  '📋 Checking admin tables:' as step,
  table_name
FROM information_schema.tables
WHERE table_schema = 'public' 
  AND table_name LIKE 'admin%'
ORDER BY table_name;

-- Step 2: Check admin_roles table structure
SELECT 
  '📋 Checking admin_roles columns:' as step,
  column_name,
  data_type
FROM information_schema.columns
WHERE table_schema = 'public' 
  AND table_name = 'admin_roles'
ORDER BY ordinal_position;

-- Step 3: See what roles exist
SELECT 
  '📋 Existing admin roles:' as step,
  *
FROM public.admin_roles
LIMIT 5;

-- Step 4: Verify the user exists
SELECT 
  '1️⃣ Checking if user exists:' as step,
  id,
  email,
  created_at
FROM auth.users
WHERE email = 'talkfriendly1@gmail.com';

-- ============================================================================
-- Step 5: Update profile to admin
-- ============================================================================

DO $$
DECLARE
  user_id_val UUID;
BEGIN
  -- Get the user_id
  SELECT id INTO user_id_val
  FROM auth.users
  WHERE email = 'talkfriendly1@gmail.com';
  
  IF user_id_val IS NULL THEN
    RAISE EXCEPTION '❌ User not found! Create user in Authentication first.';
  END IF;
  
  -- Create or update profile
  INSERT INTO public.profiles (
    id,
    username,
    full_name,
    email,
    account_type,
    is_verified,
    created_at,
    updated_at
  ) VALUES (
    user_id_val,
    'admin_talkfriendly',
    'TalkFriendly Admin',
    'talkfriendly1@gmail.com',
    'admin',
    true,
    NOW(),
    NOW()
  )
  ON CONFLICT (id) DO UPDATE SET
    account_type = 'admin',
    is_verified = true,
    updated_at = NOW();
  
  RAISE NOTICE '✅ Profile updated with admin account_type';
END $$;

-- Step 6: Verify profile
SELECT 
  '2️⃣ Profile status:' as step,
  id,
  username,
  email,
  account_type,
  is_verified
FROM public.profiles
WHERE email = 'talkfriendly1@gmail.com';

-- ============================================================================
-- Step 7: Create or get admin role (adjust based on actual table structure)
-- ============================================================================

DO $$
DECLARE
  role_id_val UUID;
  role_exists BOOLEAN;
BEGIN
  -- Check if super_admin role exists
  SELECT id INTO role_id_val
  FROM public.admin_roles
  WHERE role_name = 'super_admin';
  
  -- If doesn't exist, create it (adjust columns based on actual structure)
  IF role_id_val IS NULL THEN
    INSERT INTO public.admin_roles (role_name, role_description, created_at, updated_at)
    VALUES ('super_admin', 'Super Administrator', NOW(), NOW())
    RETURNING id INTO role_id_val;
    RAISE NOTICE '✅ Created super_admin role';
  ELSE
    RAISE NOTICE '✅ Super_admin role already exists';
  END IF;
END $$;

-- Step 8: Verify role
SELECT 
  '3️⃣ Admin role:' as step,
  *
FROM public.admin_roles
WHERE role_name = 'super_admin';

-- ============================================================================
-- Step 9: Create admin_users record
-- ============================================================================

DO $$
DECLARE
  user_id_val UUID;
  role_id_val UUID;
BEGIN
  -- Get user_id
  SELECT id INTO user_id_val
  FROM public.profiles
  WHERE email = 'talkfriendly1@gmail.com';
  
  -- Get role_id
  SELECT id INTO role_id_val
  FROM public.admin_roles
  WHERE role_name = 'super_admin';
  
  IF user_id_val IS NULL THEN
    RAISE EXCEPTION '❌ Profile not found!';
  END IF;
  
  IF role_id_val IS NULL THEN
    RAISE EXCEPTION '❌ Super admin role not found!';
  END IF;
  
  -- Create admin_users record
  INSERT INTO public.admin_users (
    user_id,
    role_id,
    is_active,
    created_at,
    updated_at
  )
  VALUES (
    user_id_val,
    role_id_val,
    true,
    NOW(),
    NOW()
  )
  ON CONFLICT (user_id) DO UPDATE SET
    role_id = role_id_val,
    is_active = true,
    updated_at = NOW();
  
  RAISE NOTICE '✅ Admin user record created!';
END $$;

-- ============================================================================
-- FINAL CHECK
-- ============================================================================

SELECT 
  '✅ SUCCESS - Admin Account Ready:' as status,
  p.id as user_id,
  p.email,
  p.username,
  p.account_type,
  ar.role_name,
  au.is_active
FROM public.profiles p
JOIN public.admin_users au ON p.id = au.user_id
JOIN public.admin_roles ar ON au.role_id = ar.id
WHERE p.email = 'talkfriendly1@gmail.com';

-- ============================================================================
-- 🎉 DONE!
-- ============================================================================
-- Login at: http://localhost:3000/admin/login
-- Email: talkfriendly1@gmail.com
-- Password: (your password)
-- ============================================================================
