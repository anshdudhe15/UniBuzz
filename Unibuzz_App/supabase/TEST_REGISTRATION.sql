-- ================================================================
-- REGISTRATION TESTING & VERIFICATION
-- Run these queries in Supabase SQL Editor to diagnose issues
-- ================================================================

-- 1) Check if tables exist and have correct columns
-- ==================================================
\d public.event_registrations
\d public.participate
\d public.users

-- 2) Check if RLS is enabled (should see "rls_enabled: true")
-- ==================================================
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
  AND tablename IN ('event_registrations', 'participate', 'users');

-- 3) Check if RLS policies exist
-- ==================================================
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual 
FROM pg_policies 
WHERE tablename IN ('event_registrations', 'participate')
ORDER BY tablename, policyname;

-- 4) Check if triggers exist
-- ==================================================
SELECT trigger_name, event_manipulation, event_object_table, action_statement, action_timing
FROM information_schema.triggers 
WHERE event_object_schema = 'public' 
  AND event_object_table IN ('event_registrations', 'participate')
ORDER BY event_object_table, trigger_name;

-- 5) Test if you have any events in database
-- ==================================================
SELECT event_id, name, event_type, max_members, participants_count 
FROM public.events 
LIMIT 5;

-- 6) Test if your user profile exists (replace with your actual user_id)
-- ==================================================
-- First, get your current user_id:
SELECT auth.uid() as my_user_id;

-- Then check if profile exists:
SELECT * FROM public.users WHERE user_id = auth.uid();

-- 7) MANUAL TEST: Try inserting a registration (this will tell us the exact error)
-- ==================================================
-- Replace 'YOUR_EVENT_ID_HERE' with an actual event_id from step 5
-- This should work if everything is set up correctly:

INSERT INTO public.event_registrations (event_id, user_id)
VALUES (
  'YOUR_EVENT_ID_HERE',  -- Replace with actual event_id
  auth.uid()
);

-- 8) Check if the registration was created
-- ==================================================
SELECT * FROM public.event_registrations 
WHERE user_id = auth.uid()
ORDER BY created_at DESC;

-- 9) Check if participate row was auto-created by trigger
-- ==================================================
SELECT * FROM public.participate 
WHERE user_id = auth.uid()
ORDER BY created_at DESC;

-- 10) If you get errors, check if created_at columns exist
-- ==================================================
-- If you get "column created_at does not exist", run these:

-- ALTER TABLE public.event_registrations 
--   ADD COLUMN IF NOT EXISTS created_at timestamptz DEFAULT now(),
--   ADD COLUMN IF NOT EXISTS updated_at timestamptz DEFAULT now();

-- ALTER TABLE public.participate 
--   ADD COLUMN IF NOT EXISTS created_at timestamptz DEFAULT now(),
--   ADD COLUMN IF NOT EXISTS updated_at timestamptz DEFAULT now();

-- CREATE INDEX IF NOT EXISTS idx_event_reg_created_at ON public.event_registrations(created_at DESC);
-- CREATE INDEX IF NOT EXISTS idx_participate_created_at ON public.participate(created_at DESC);
