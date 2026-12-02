-- ============================================================================
-- DIAGNOSE AND FIX LISTENER CONNECTION ISSUES
-- Run this in Supabase SQL Editor to fix foreign key violations
-- ============================================================================

-- Step 1: Check which listeners have invalid user_id references
SELECT 
  l.id as listener_id,
  l.user_id,
  l.full_name,
  l.email,
  CASE 
    WHEN p.id IS NULL THEN '❌ NO PROFILE'
    ELSE '✅ Has Profile'
  END as profile_status,
  CASE 
    WHEN au.id IS NULL THEN '❌ NO AUTH USER'
    ELSE '✅ Has Auth User'
  END as auth_status
FROM public.listeners l
LEFT JOIN public.profiles p ON l.user_id = p.id
LEFT JOIN auth.users au ON l.user_id = au.id
ORDER BY l.created_at DESC;

-- Step 2: Find orphaned listeners (no matching profile or auth user)
SELECT 
  'ORPHANED LISTENERS:' as issue,
  COUNT(*) as count
FROM public.listeners l
LEFT JOIN public.profiles p ON l.user_id = p.id
WHERE p.id IS NULL;

-- Step 3: Check if there are any listener applications that could help us match
SELECT 
  la.id as application_id,
  la.user_id as app_user_id,
  la.full_name,
  la.email,
  la.status,
  l.id as listener_id,
  l.user_id as listener_user_id,
  CASE 
    WHEN l.id IS NULL THEN '❌ No listener record'
    ELSE '✅ Has listener record'
  END as listener_status,
  CASE 
    WHEN p.id IS NULL THEN '❌ No profile'
    ELSE '✅ Has profile'
  END as profile_status
FROM public.listener_applications la
LEFT JOIN public.listeners l ON la.email = l.email
LEFT JOIN public.profiles p ON la.user_id = p.id
WHERE la.status = 'approved'
ORDER BY la.created_at DESC;

-- ============================================================================
-- FIX APPROACH 1: Create missing profiles for listeners
-- ============================================================================
-- This creates profiles for listeners who don't have them

DO $$
DECLARE
  listener_record RECORD;
  new_profile_created BOOLEAN;
BEGIN
  FOR listener_record IN 
    SELECT l.id as listener_id, l.user_id, l.full_name, l.email, l.phone
    FROM public.listeners l
    LEFT JOIN public.profiles p ON l.user_id = p.id
    WHERE p.id IS NULL
  LOOP
    -- Check if this user_id exists in auth.users
    IF EXISTS (SELECT 1 FROM auth.users WHERE id = listener_record.user_id) THEN
      -- User exists in auth, create profile
      BEGIN
        INSERT INTO public.profiles (
          id,
          full_name,
          email,
          phone,
          account_type,
          is_verified,
          created_at,
          updated_at
        ) VALUES (
          listener_record.user_id,
          listener_record.full_name,
          listener_record.email,
          listener_record.phone,
          'listener',
          true,  -- Assume verified if they're in listeners table
          NOW(),
          NOW()
        )
        ON CONFLICT (id) DO NOTHING;
        
        RAISE NOTICE '✅ Created profile for listener: % (user_id: %)', 
          listener_record.full_name, listener_record.user_id;
      EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE '⚠️ Could not create profile for listener %: %', 
          listener_record.full_name, SQLERRM;
      END;
    ELSE
      RAISE NOTICE '❌ Listener % has invalid user_id % (not in auth.users)', 
        listener_record.full_name, listener_record.user_id;
    END IF;
  END LOOP;
END $$;

-- ============================================================================
-- FIX APPROACH 2: Match listeners to existing users by email
-- ============================================================================
-- If a listener has an invalid user_id but their email matches an existing user,
-- update the listener to use the correct user_id

DO $$
DECLARE
  listener_record RECORD;
  correct_user_id UUID;
BEGIN
  FOR listener_record IN 
    SELECT l.id as listener_id, l.user_id as old_user_id, l.email, l.full_name
    FROM public.listeners l
    LEFT JOIN public.profiles p ON l.user_id = p.id
    WHERE p.id IS NULL AND l.email IS NOT NULL
  LOOP
    -- Try to find the correct user by email
    SELECT au.id INTO correct_user_id
    FROM auth.users au
    WHERE au.email = listener_record.email
    LIMIT 1;
    
    IF correct_user_id IS NOT NULL THEN
      -- Update listener with correct user_id
      UPDATE public.listeners
      SET user_id = correct_user_id,
          updated_at = NOW()
      WHERE id = listener_record.listener_id;
      
      -- Ensure profile exists
      INSERT INTO public.profiles (
        id,
        full_name,
        email,
        account_type,
        is_verified,
        created_at,
        updated_at
      ) VALUES (
        correct_user_id,
        listener_record.full_name,
        listener_record.email,
        'listener',
        true,
        NOW(),
        NOW()
      )
      ON CONFLICT (id) DO UPDATE SET
        account_type = 'listener',
        is_verified = true,
        updated_at = NOW();
      
      RAISE NOTICE '✅ Fixed listener % - matched email to user_id: %', 
        listener_record.full_name, correct_user_id;
    ELSE
      RAISE NOTICE '❌ Could not find auth user for listener email: %', 
        listener_record.email;
    END IF;
  END LOOP;
END $$;

-- ============================================================================
-- FIX APPROACH 3: Delete listeners with no valid user
-- ============================================================================
-- WARNING: Only run this if you're okay with removing invalid listener records
-- Comment out if you don't want to delete anything

-- DELETE FROM public.listeners
-- WHERE user_id NOT IN (SELECT id FROM auth.users)
-- RETURNING id, full_name, email;

-- ============================================================================
-- VERIFICATION: Check if all issues are resolved
-- ============================================================================

SELECT 
  'FINAL CHECK:' as status,
  COUNT(*) as total_listeners,
  COUNT(p.id) as listeners_with_profiles,
  COUNT(*) - COUNT(p.id) as listeners_without_profiles
FROM public.listeners l
LEFT JOIN public.profiles p ON l.user_id = p.id;

-- Check if all listeners can now receive connections
SELECT 
  l.id,
  l.full_name,
  l.email,
  CASE 
    WHEN p.id IS NOT NULL AND au.id IS NOT NULL THEN '✅ READY FOR CONNECTIONS'
    ELSE '❌ STILL HAS ISSUES'
  END as connection_status
FROM public.listeners l
LEFT JOIN public.profiles p ON l.user_id = p.id
LEFT JOIN auth.users au ON l.user_id = au.id
ORDER BY l.created_at DESC;

SELECT '✅ Diagnostic and fix complete!' as result;
