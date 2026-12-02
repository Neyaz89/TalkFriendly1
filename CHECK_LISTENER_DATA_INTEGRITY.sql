-- ============================================================================
-- Quick Check: Are listeners' user_ids valid?
-- Run this first to see the problem
-- ============================================================================

-- Check 1: Count listeners
SELECT 'Total listeners' as info, COUNT(*) as count FROM listeners;

-- Check 2: Check if listener user_ids exist in auth.users
SELECT 
  'Listeners with valid auth.users' as info,
  COUNT(*) as count
FROM listeners l
INNER JOIN auth.users au ON l.user_id = au.id;

-- Check 3: Check if listener user_ids exist in profiles
SELECT 
  'Listeners with valid profiles' as info,
  COUNT(*) as count
FROM listeners l
INNER JOIN profiles p ON l.user_id = p.id;

-- Check 4: Show problematic listeners (those without valid user_id)
SELECT 
  l.id,
  l.user_id,
  l.name,
  CASE 
    WHEN au.id IS NULL THEN '❌ No auth.users entry'
    ELSE '✅ Has auth.users'
  END as auth_status,
  CASE 
    WHEN p.id IS NULL THEN '❌ No profile entry'
    ELSE '✅ Has profile'
  END as profile_status
FROM listeners l
LEFT JOIN auth.users au ON l.user_id = au.id
LEFT JOIN profiles p ON l.user_id = p.id;

SELECT '📋 Check complete. Review the results above.' as status;
