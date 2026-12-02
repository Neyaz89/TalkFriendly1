-- ============================================================================
-- Grant Admin Permission (Alternative Simple Method)
-- This gives super_admin permission to your account
-- ============================================================================

-- Grant super_admin permission
INSERT INTO public.admin_permissions (
  user_id,
  permission,
  is_active,
  granted_by,
  granted_at,
  grant_reason,
  created_at,
  updated_at
)
VALUES (
  'fe96a029-df7f-4991-be77-4c247a261480',
  'super_admin',
  true,
  'fe96a029-df7f-4991-be77-4c247a261480',
  NOW(),
  'Initial super admin setup',
  NOW(),
  NOW()
)
ON CONFLICT (user_id, permission) DO UPDATE SET
  is_active = true,
  updated_at = NOW();

-- Verify permission was granted
SELECT 
  '✅ Admin Permission Granted:' as status,
  ap.id,
  ap.user_id,
  p.email,
  ap.permission,
  ap.is_active
FROM public.admin_permissions ap
JOIN public.profiles p ON ap.user_id = p.id
WHERE p.email = 'talkfriendly1@gmail.com';
