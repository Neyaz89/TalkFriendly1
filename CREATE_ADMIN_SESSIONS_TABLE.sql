-- ============================================================================
-- Create admin_sessions table if missing
-- ============================================================================

-- Check if table exists
SELECT 
  'Checking admin_sessions table:' as check_type,
  CASE 
    WHEN EXISTS (
      SELECT FROM information_schema.tables 
      WHERE table_schema = 'public' 
      AND table_name = 'admin_sessions'
    ) THEN '✅ Table exists'
    ELSE '❌ Table missing'
  END as status;

-- Create admin_sessions table
CREATE TABLE IF NOT EXISTS public.admin_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  
  -- Session info
  session_token TEXT UNIQUE NOT NULL,
  refresh_token TEXT,
  
  -- MFA
  mfa_verified BOOLEAN DEFAULT FALSE,
  mfa_verified_at TIMESTAMPTZ,
  
  -- Device info
  ip_address TEXT,
  user_agent TEXT,
  device_fingerprint TEXT,
  
  -- Status
  is_active BOOLEAN DEFAULT TRUE,
  
  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  last_activity_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  revoked_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  revoke_reason TEXT
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_admin_sessions_user_id ON public.admin_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_admin_sessions_session_token ON public.admin_sessions(session_token);
CREATE INDEX IF NOT EXISTS idx_admin_sessions_is_active ON public.admin_sessions(is_active) WHERE is_active = TRUE;
CREATE INDEX IF NOT EXISTS idx_admin_sessions_expires_at ON public.admin_sessions(expires_at);

-- Enable RLS
ALTER TABLE public.admin_sessions ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users can view own sessions" ON public.admin_sessions;
CREATE POLICY "Users can view own sessions" 
  ON public.admin_sessions FOR SELECT
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Super admins can view all sessions" ON public.admin_sessions;
CREATE POLICY "Super admins can view all sessions" 
  ON public.admin_sessions FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.admin_permissions ap
      JOIN public.profiles p ON p.id = auth.uid()
      WHERE p.account_type = 'admin'
      AND ap.user_id = auth.uid()
      AND ap.permission = 'super_admin'
      AND ap.is_active = TRUE
    )
  );

-- Allow inserts for authenticated users
DROP POLICY IF EXISTS "Allow session creation" ON public.admin_sessions;
CREATE POLICY "Allow session creation" 
  ON public.admin_sessions FOR INSERT
  WITH CHECK (true);

-- Verify table was created
SELECT 
  '✅ admin_sessions table ready:' as status,
  column_name,
  data_type
FROM information_schema.columns
WHERE table_schema = 'public' 
  AND table_name = 'admin_sessions'
ORDER BY ordinal_position;
