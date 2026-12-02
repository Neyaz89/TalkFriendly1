-- ============================================================================
-- CREATE ADMIN ACCOUNT FOR talkfriendly1@gmail.com
-- User already created in Authentication - Just run this script!
-- ============================================================================

-- Step 1: Verify the user was created in auth.users
SELECT 
  '1️⃣ Checking if auth user exists:' as step,
  id,
  email,
  created_at,
  confirmed_at
FROM auth.users
WHERE email = 'talkfriendly1@gmail.com';

-- If you see a result above with an ID, continue. Otherwise, create the user first!

-- ============================================================================
-- Step 2: Create or update profile with admin account_type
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
    RAISE EXCEPTION '❌ User not found! Please create user in Authentication first.';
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
  
  RAISE NOTICE '✅ Profile created/updated with admin account_type';
END $$;

-- Step 3: Verify profile was created
SELECT 
  '2️⃣ Verifying profile:' as step,
  id,
  username,
  email,
  account_type,
  is_verified
FROM public.profiles
WHERE email = 'talkfriendly1@gmail.com';

-- ============================================================================
-- Step 4: Create super_admin role (if not exists)
-- ============================================================================

INSERT INTO public.admin_roles (
  role_name,
  role_description,
  is_super_admin,
  created_at,
  updated_at
)
VALUES (
  'super_admin',
  'Super Administrator with full platform access',
  true,
  NOW(),
  NOW()
)
ON CONFLICT (role_name) DO NOTHING;

-- Step 5: Verify role exists
SELECT 
  '3️⃣ Checking admin role:' as step,
  id,
  role_name,
  role_description,
  is_super_admin
FROM public.admin_roles
WHERE role_name = 'super_admin';

-- ============================================================================
-- Step 6: Create admin_users record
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
  
  RAISE NOTICE '✅ Admin user record created successfully!';
END $$;

-- ============================================================================
-- FINAL VERIFICATION: Check everything is set up correctly
-- ============================================================================

SELECT 
  '✅ FINAL CHECK - Admin Account Complete:' as status,
  p.id as user_id,
  p.email,
  p.username,
  p.full_name,
  p.account_type,
  ar.role_name,
  ar.is_super_admin,
  au.is_active as admin_active,
  'All set! You can now login at /admin/login' as next_step
FROM public.profiles p
JOIN public.admin_users au ON p.id = au.user_id
JOIN public.admin_roles ar ON au.role_id = ar.id
WHERE p.email = 'talkfriendly1@gmail.com';

-- ============================================================================
-- SUCCESS! 🎉
-- ============================================================================
-- 
-- If you see the final check result above, your admin account is ready!
-- 
-- Login URL: http://localhost:3000/admin/login
-- Email: talkfriendly1@gmail.com
-- Password: (the password you set when creating the user)
-- 
-- After login, you'll be redirected to: http://localhost:3000/admin/dashboard
-- ============================================================================
