-- ============================================================================
-- CHECK LISTENERS TABLE STRUCTURE
-- Run this first to see what columns exist
-- ============================================================================

-- Show all columns in listeners table
SELECT 
  column_name,
  data_type,
  is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'listeners'
ORDER BY ordinal_position;

-- Show sample listener data
SELECT * FROM public.listeners LIMIT 5;

-- Show listener count
SELECT COUNT(*) as total_listeners FROM public.listeners;
