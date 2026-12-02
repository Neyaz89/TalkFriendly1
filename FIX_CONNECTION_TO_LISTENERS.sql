-- ============================================================================
-- Diagnose and Fix Connection Issues with Listeners
-- Run this in Supabase SQL Editor
-- ============================================================================

-- Step 1: Check if listeners have entries in profiles table
SELECT 
  'Listener profiles check' as check_name,
  COUNT(*) as listener_count
FROM profiles
WHERE account_type = 'listener';

-- Step 2: Check if there are listeners in listeners table but not in profiles
SELECT 
  'Orphaned listeners' as check_name,
  COUNT(*) as orphan_count
FROM listeners l
LEFT JOIN profiles p ON l.user_id = p.id
WHERE p.id IS NULL;

-- Step 3: Check foreign key constraints on user_connections
SELECT 
  conname as constraint_name,
  conrelid::regclass as table_name,
  confrelid::regclass as referenced_table,
  pg_get_constraintdef(oid) as definition
FROM pg_constraint
WHERE conname LIKE '%user_connections%'
  AND contype = 'f';

-- Step 4: Fix - Ensure all listeners have proper profile entries
-- This will ensure listener users exist in profiles table
INSERT INTO profiles (id, username, email, full_name, account_type, is_verified)
SELECT 
  l.user_id,
  l.name as username,
  l.user_id || '@temp.local' as email, -- temporary email
  l.name as full_name,
  'listener' as account_type,
  COALESCE(l.verification_status = 'approved', false) as is_verified
FROM listeners l
LEFT JOIN profiles p ON l.user_id = p.id
WHERE p.id IS NULL
ON CONFLICT (id) DO UPDATE
SET 
  account_type = 'listener',
  is_verified = COALESCE(EXCLUDED.is_verified, profiles.is_verified);

-- Step 5: Verify the fix
SELECT 
  'Verification after fix' as check_name,
  l.user_id,
  l.name as listener_name,
  p.id as profile_id,
  p.account_type,
  p.is_verified
FROM listeners l
LEFT JOIN profiles p ON l.user_id = p.id
ORDER BY l.name;

-- Step 6: Check if user_connections table needs the foreign key relaxed
-- If listeners don't have auth.users entries, we might need to adjust

-- Show all current listeners with their profile status
SELECT 
  l.id as listener_id,
  l.user_id,
  l.name,
  p.id as profile_exists,
  p.account_type,
  au.id as auth_user_exists
FROM listeners l
LEFT JOIN profiles p ON l.user_id = p.id
LEFT JOIN auth.users au ON l.user_id = au.id
ORDER BY l.name;

SELECT '✅ Diagnosis and fix complete! Check results above.' as status;
