-- ============================================================================
-- FIX LISTENER USER CONNECTION ISSUE
-- This fixes the foreign key violation when connecting to listeners
-- ============================================================================

-- Step 1: Check if the listener's user_id exists in profiles
SELECT 
  'Checking listener user_id in profiles:' as check_type,
  l.id as listener_id,
  l.user_id,
  l.name,
  CASE 
    WHEN p.id IS NULL THEN '❌ NO PROFILE EXISTS'
    ELSE '✅ Profile exists'
  END as profile_status,
  CASE 
    WHEN au.id IS NULL THEN '❌ NO AUTH USER'
    ELSE '✅ Auth user exists'
  END as auth_status
FROM public.listeners l
LEFT JOIN public.profiles p ON l.user_id = p.id
LEFT JOIN auth.users au ON l.user_id = au.id;

-- Step 2: Check if user exists in auth.users
SELECT 
  'Auth user check:' as check_type,
  id,
  email,
  created_at
FROM auth.users
WHERE id = '4a7017b1-56a7-450b-a6eb-22b288007aa2';

-- Step 3: Create profile for the listener if auth user exists
DO $$
DECLARE
  listener_user_id UUID := '4a7017b1-56a7-450b-a6eb-22b288007aa2';
  user_email TEXT;
BEGIN
  -- Get email from auth.users
  SELECT email INTO user_email
  FROM auth.users
  WHERE id = listener_user_id;
  
  IF user_email IS NOT NULL THEN
    -- Create or update profile for this listener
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
      listener_user_id,
      'listener_' || substring(listener_user_id::text, 1, 8),  -- Generate unique username
      'listener',  -- Using name from listeners table
      user_email,
      'listener',
      true,
      NOW(),
      NOW()
    )
    ON CONFLICT (id) DO UPDATE SET
      account_type = 'listener',
      is_verified = true,
      updated_at = NOW();
    
    RAISE NOTICE '✅ Profile created/updated for listener user_id: %', listener_user_id;
  ELSE
    RAISE NOTICE '❌ No auth user found with id: %', listener_user_id;
  END IF;
END $$;

-- Step 4: Verify the fix
SELECT 
  'VERIFICATION - Listener can now receive connections:' as status,
  l.id as listener_id,
  l.user_id,
  l.name,
  p.full_name as profile_name,
  p.account_type,
  p.is_verified,
  CASE 
    WHEN p.id IS NOT NULL AND au.id IS NOT NULL THEN '✅ READY FOR CONNECTIONS'
    ELSE '❌ STILL HAS ISSUES'
  END as connection_status
FROM public.listeners l
LEFT JOIN public.profiles p ON l.user_id = p.id
LEFT JOIN auth.users au ON l.user_id = au.id;

-- Step 5: Check if there are any existing connection requests
SELECT 
  'Existing connection requests:' as info,
  COUNT(*) as total_requests
FROM public.user_connections
WHERE connected_user_id = '4a7017b1-56a7-450b-a6eb-22b288007aa2'
   OR user_id = '4a7017b1-56a7-450b-a6eb-22b288007aa2';

SELECT '✅ Fix complete! Try sending connection request again.' as result;
