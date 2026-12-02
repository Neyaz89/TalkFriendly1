-- ============================================================================
-- Fix admin_sessions RLS policy to allow session creation
-- ============================================================================

-- Drop existing restrictive policies
DROP POLICY IF EXISTS "Allow session creation" ON public.admin_sessions;
DROP POLICY IF EXISTS "Users can insert own sessions" ON public.admin_sessions;

-- Create permissive INSERT policy that allows the API to create sessions
CREATE POLICY "Allow admin session creation"
  ON public.admin_sessions 
  FOR INSERT
  WITH CHECK (
    -- Allow if user is creating their own session
    user_id = auth.uid()
    OR
    -- Allow if user has admin account type
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = user_id
      AND account_type = 'admin'
    )
  );

-- Also ensure UPDATE is allowed for session management
DROP POLICY IF EXISTS "Allow session updates" ON public.admin_sessions;
CREATE POLICY "Allow session updates"
  ON public.admin_sessions
  FOR UPDATE
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Verify policies
SELECT 
  '✅ RLS Policies for admin_sessions:' as status,
  schemaname,
  tablename,
  policyname,
  cmd,
  qual,
  with_check
FROM pg_policies
WHERE tablename = 'admin_sessions'
ORDER BY policyname;
