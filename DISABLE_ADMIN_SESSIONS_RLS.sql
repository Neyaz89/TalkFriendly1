-- ============================================================================
-- Disable RLS on admin_sessions 
-- The table is already protected by admin authentication
-- ============================================================================

-- Simply disable RLS
ALTER TABLE public.admin_sessions DISABLE ROW LEVEL SECURITY;

-- Verify
SELECT 
  '✅ RLS Status:' as status,
  tablename,
  CASE 
    WHEN rowsecurity THEN '🔒 RLS Enabled'
    ELSE '🔓 RLS Disabled'
  END as rls_status
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename = 'admin_sessions';
