-- ============================================================================
-- CHECK FOREIGN KEY CONSTRAINT ON user_connections
-- This will show us what the foreign key is actually checking
-- ============================================================================

-- Step 1: Show the foreign key constraint details
SELECT
  tc.constraint_name,
  tc.table_name,
  kcu.column_name,
  ccu.table_name AS foreign_table_name,
  ccu.column_name AS foreign_column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
  AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
  AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_name = 'user_connections'
  AND kcu.column_name = 'connected_user_id';

-- Step 2: Check if the listener user_id exists in the referenced table
-- (This will tell us if it's checking profiles or something else)
SELECT 
  'Checking if listener exists in profiles:' as check_type,
  CASE 
    WHEN EXISTS (
      SELECT 1 FROM public.profiles 
      WHERE id = '4a7017b1-56a7-450b-a6eb-22b288007aa2'
    ) THEN '✅ Listener profile EXISTS'
    ELSE '❌ Listener profile MISSING'
  END as status;

-- Step 3: Show the actual profile data if it exists
SELECT 
  'Profile data for listener:' as info,
  id,
  username,
  full_name,
  email,
  account_type,
  is_verified
FROM public.profiles
WHERE id = '4a7017b1-56a7-450b-a6eb-22b288007aa2';

-- Step 4: Check user_connections table structure
SELECT 
  column_name,
  data_type,
  is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'user_connections'
ORDER BY ordinal_position;

-- Step 5: Try to see what user you're logged in as
SELECT 
  'Current user attempting connection:' as info,
  id,
  username,
  email,
  account_type
FROM public.profiles
WHERE email = 'kirouser533@gmail.com';  -- This is the listener's email, need to find YOUR user

-- Step 6: Show all profiles to understand the data
SELECT 
  'All profiles in database:' as info,
  id,
  username,
  full_name,
  email,
  account_type,
  is_verified
FROM public.profiles
ORDER BY created_at DESC
LIMIT 10;
