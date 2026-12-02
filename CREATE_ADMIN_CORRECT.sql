-- ============================================================================
-- CREATE ADMIN ACCOUNT FOR talkfriendly1@gmail.com
-- CORRECT VERSION - Uses admin_permissions table
-- ============================================================================

-- Step 1: Verify the user exists
SELECT 
  '1️⃣ Checking auth user:' as step,
  id,
  email,
  created_at,
  confirmed_at
FROM auth.users
WHERE email = 'talkfriendly1@gmail.com';

-- ============================================================================
-- Step 2: Create/Update profile with admin account_type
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

-- Step 3: Verify profile
SELECT 
  '2️⃣ Profile status:' as step,
  id,
  username,
  full_name,
  email,
  account_type,
  is_verified
FROM public.profiles
WHERE email = 'talkfriendly1@gmail.com';

-- ============================================================================
-- Step 4: Grant super_admin permission
-- ============================================================================

DO $$
DECLARE
  user_id_val UUID;
BEGIN
  -- Get user_id
  SELECT id INTO user_id_val
  FROM public.profiles
  WHERE email = 'talkfriendly1@gmail.com';
  
  IF user_id_val IS NULL THEN
    RAISE EXCEPTION '❌ Profile not found!';
  END IF;
  
  -- Grant super_admin permission
  INSERT INTO public.admin_permissions (
    user_id,
    permission,
    is_active,
    granted_by,
    granted_at,
    grant_reason,
    created_at,
    updated_at
  )
  VALUES (
    user_id_val,
    'super_admin',
    true,
    user_id_val,  -- Self-granted for initial setup
    NOW(),
    'Initial super admin setup',
    NOW(),
    NOW()
  )
  ON CONFLICT (user_id, permission) DO UPDATE SET
    is_active = true,
    updated_at = NOW();
  
  RAISE NOTICE '✅ Super admin permission granted';
END $$;

-- Step 5: Verify permission was granted
SELECT 
  '3️⃣ Admin permission:' as step,
  ap.id,
  ap.user_id,
  p.email,
  ap.permission,
  ap.is_active,
  ap.granted_at
FROM public.admin_permissions ap
JOIN public.profiles p ON ap.user_id = p.id
WHERE p.email = 'talkfriendly1@gmail.com';

-- ============================================================================
-- FINAL VERIFICATION
-- ============================================================================

SELECT 
  '✅ SUCCESS - Admin Account Complete:' as status,
  p.id as user_id,
  p.email,
  p.username,
  p.full_name,
  p.account_type,
  ap.permission,
  ap.is_active,
  'Login at: http://localhost:3000/admin/login' as next_step
FROM public.profiles p
JOIN public.admin_permissions ap ON p.id = ap.user_id
WHERE p.email = 'talkfriendly1@gmail.com'
  AND ap.permission = 'super_admin'
  AND ap.is_active = true;

-- ============================================================================
-- 🎉 DONE!
-- ============================================================================
-- 
-- Your admin account is ready!
-- 
-- Login URL: http://localhost:3000/admin/login
-- Email: talkfriendly1@gmail.com
-- Password: (the password you set when creating the user)
-- 
-- After login, you'll be redirected to: http://localhost:3000/admin/dashboard
-- ============================================================================
