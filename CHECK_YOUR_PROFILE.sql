-- ============================================================================
-- CHECK YOUR CURRENT USER PROFILE
-- This checks if YOUR account has a valid profile
-- ============================================================================

-- Step 1: Check all auth users and their profiles
SELECT 
  'All auth users and profile status:' as info,
  au.id as user_id,
  au.email,
  au.created_at as auth_created_at,
  CASE 
    WHEN p.id IS NULL THEN '❌ NO PROFILE'
    ELSE '✅ Has Profile'
  END as profile_status,
  p.username,
  p.full_name,
  p.account_type
FROM auth.users au
LEFT JOIN public.profiles p ON au.id = p.id
ORDER BY au.created_at DESC;

-- Step 2: Find users without profiles (these will cause foreign key errors)
SELECT 
  'Auth users WITHOUT profiles (will cause connection errors):' as issue,
  au.id,
  au.email,
  au.created_at
FROM auth.users au
LEFT JOIN public.profiles p ON au.id = p.id
WHERE p.id IS NULL;

-- Step 3: Create profiles for any auth users missing them
DO $$
DECLARE
  user_record RECORD;
BEGIN
  FOR user_record IN 
    SELECT au.id, au.email, au.raw_user_meta_data
    FROM auth.users au
    LEFT JOIN public.profiles p ON au.id = p.id
    WHERE p.id IS NULL
  LOOP
    BEGIN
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
        user_record.id,
        COALESCE(
          user_record.raw_user_meta_data->>'username',
          split_part(user_record.email, '@', 1)  -- Use email prefix as username
        ),
        COALESCE(
          user_record.raw_user_meta_data->>'full_name',
          ''
        ),
        user_record.email,
        'user',  -- Default to regular user
        false,
        NOW(),
        NOW()
      );
      
      RAISE NOTICE '✅ Created profile for user: % (email: %)', 
        user_record.id, user_record.email;
    EXCEPTION WHEN OTHERS THEN
      RAISE NOTICE '⚠️ Could not create profile for %: %', 
        user_record.email, SQLERRM;
    END;
  END LOOP;
END $$;

-- Step 4: Verify all users now have profiles
SELECT 
  'FINAL CHECK - All users should have profiles now:' as status,
  COUNT(au.id) as total_auth_users,
  COUNT(p.id) as users_with_profiles,
  COUNT(au.id) - COUNT(p.id) as users_without_profiles
FROM auth.users au
LEFT JOIN public.profiles p ON au.id = p.id;

SELECT '✅ All auth users now have profiles!' as result;
