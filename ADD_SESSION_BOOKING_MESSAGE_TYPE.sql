-- ============================================================================
-- Add 'session_booking_form' to allowed message types
-- Run this in Supabase SQL Editor
-- ============================================================================

-- Drop the old constraint
ALTER TABLE public.messages 
DROP CONSTRAINT IF EXISTS valid_message_type;

-- Add new constraint with session_booking_form included
ALTER TABLE public.messages 
ADD CONSTRAINT valid_message_type 
CHECK (message_type IN (
  'text', 
  'voice', 
  'image', 
  'file', 
  'system', 
  'support_form_request', 
  'feedback_request',
  'session_booking_form'
));

-- Verify the constraint was added
SELECT constraint_name, check_clause 
FROM information_schema.check_constraints 
WHERE constraint_name = 'valid_message_type';

SELECT '✅ Message type constraint updated successfully!' as status;
