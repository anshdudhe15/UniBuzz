-- =====================================================================
-- UniBuzz: SEED DATA for Testing
-- Run this AFTER supabase_complete_setup.sql
-- Uses Supabase Auth API to create users first, then seeds data
-- =====================================================================

-- ================================================================
-- NOTE: You must create auth users FIRST via Supabase Dashboard
-- or Auth API. Below we reference the user IDs that get created.
--
-- STEP 1: Create these users in Supabase Auth Dashboard:
--   (Authentication > Users > Add User)
--
-- Students (for mobile app):
--   1. Email: rahul.sharma@college.edu  | Password: Test@1234
--   2. Email: priya.patel@college.edu   | Password: Test@1234
--   3. Email: arjun.mehta@college.edu   | Password: Test@1234
--   4. Email: sneha.kumar@college.edu   | Password: Test@1234
--   5. Email: dev.singh@college.edu     | Password: Test@1234
--
-- Admins (for website):
--   6. Email: organizer@unibuzz.com     | Password: Admin@1234
--   7. Email: mentor.kapoor@college.edu | Password: Admin@1234
--   8. Email: sponsor@techcorp.com      | Password: Admin@1234
--   9. Email: organizer2@unibuzz.com    | Password: Admin@1234
--  10. Email: mentor.gupta@college.edu  | Password: Admin@1234
--
-- STEP 2: After creating auth users, get their UUIDs from the
-- Dashboard (Authentication > Users) and replace the placeholders
-- below with the actual UUIDs.
--
-- STEP 3: Run this SQL file in Supabase SQL Editor.
-- ================================================================

-- ================================================================
-- PLACEHOLDER UUIDs — REPLACE WITH ACTUAL AUTH USER IDs
-- ================================================================
-- After creating users in Supabase Auth, replace these:

-- Student UUIDs (auto-created by trigger, but we update them)
-- We'll use a DO block to update profiles since trigger creates them

DO $$
DECLARE
  -- Get actual user IDs from auth.users by email
  student1_id uuid;
  student2_id uuid;
  student3_id uuid;
  student4_id uuid;
  student5_id uuid;
  admin1_id uuid;
  admin2_id uuid;
  admin3_id uuid;
  admin4_id uuid;
  admin5_id uuid;
  
  -- Club and event IDs
  club1_id uuid;
  club2_id uuid;
  club3_id uuid;
  event1_id uuid;
  event2_id uuid;
  event3_id uuid;
  event4_id uuid;
  event5_id uuid;
  event6_id uuid;
  event7_id uuid;
  event8_id uuid;
  team1_id uuid;
  team2_id uuid;
BEGIN
  -- ================================================================
  -- Look up student IDs from auth.users
  -- ================================================================
  SELECT id INTO student1_id FROM auth.users WHERE email = 'rahul.sharma@college.edu';
  SELECT id INTO student2_id FROM auth.users WHERE email = 'priya.patel@college.edu';
  SELECT id INTO student3_id FROM auth.users WHERE email = 'arjun.mehta@college.edu';
  SELECT id INTO student4_id FROM auth.users WHERE email = 'sneha.kumar@college.edu';
  SELECT id INTO student5_id FROM auth.users WHERE email = 'dev.singh@college.edu';
  SELECT id INTO admin1_id  FROM auth.users WHERE email = 'organizer@unibuzz.com';
  SELECT id INTO admin2_id  FROM auth.users WHERE email = 'mentor.kapoor@college.edu';
  SELECT id INTO admin3_id  FROM auth.users WHERE email = 'sponsor@techcorp.com';
  SELECT id INTO admin4_id  FROM auth.users WHERE email = 'organizer2@unibuzz.com';
  SELECT id INTO admin5_id  FROM auth.users WHERE email = 'mentor.gupta@college.edu';

  -- Validate at least some users exist
  IF student1_id IS NULL AND admin1_id IS NULL THEN
    RAISE NOTICE 'WARNING: No auth users found. Create them first in Supabase Auth Dashboard.';
    RAISE NOTICE 'Skipping seed data insertion.';
    RETURN;
  END IF;

  -- ================================================================
  -- Update student profiles (trigger already created minimal rows)
  -- ================================================================
  IF student1_id IS NOT NULL THEN
    UPDATE public.users SET
      name = 'Rahul Sharma',
      prn = '2022001001',
      phone_no = '+919876543210',
      college_email = 'rahul.sharma@college.edu',
      personal_email = 'rahul.sharma@gmail.com',
      dob = '2003-05-15',
      department = 'CSE',
      division = 'A',
      current_semester = 6,
      passout_year = 2026,
      interests = ARRAY['hackathon', 'coding', 'AI', 'web development'],
      gender = 'Male'
    WHERE user_id = student1_id;
  END IF;

  IF student2_id IS NOT NULL THEN
    UPDATE public.users SET
      name = 'Priya Patel',
      prn = '2022001002',
      phone_no = '+919876543211',
      college_email = 'priya.patel@college.edu',
      personal_email = 'priya.patel@gmail.com',
      dob = '2003-08-22',
      department = 'CSE_AI_ML',
      division = 'B',
      current_semester = 6,
      passout_year = 2026,
      interests = ARRAY['dance', 'cultural', 'music', 'art'],
      gender = 'Female'
    WHERE user_id = student2_id;
  END IF;

  IF student3_id IS NOT NULL THEN
    UPDATE public.users SET
      name = 'Arjun Mehta',
      prn = '2022001003',
      phone_no = '+919876543212',
      college_email = 'arjun.mehta@college.edu',
      personal_email = 'arjun.mehta@gmail.com',
      dob = '2003-01-10',
      department = 'ENTC',
      division = 'A',
      current_semester = 4,
      passout_year = 2027,
      interests = ARRAY['sports', 'cricket', 'gaming', 'esports'],
      gender = 'Male'
    WHERE user_id = student3_id;
  END IF;

  IF student4_id IS NOT NULL THEN
    UPDATE public.users SET
      name = 'Sneha Kumar',
      prn = '2022001004',
      phone_no = '+919876543213',
      college_email = 'sneha.kumar@college.edu',
      personal_email = 'sneha.kumar@gmail.com',
      dob = '2004-03-25',
      department = 'IT',
      division = 'A',
      current_semester = 4,
      passout_year = 2027,
      interests = ARRAY['workshop', 'session', 'hackathon', 'design'],
      gender = 'Female'
    WHERE user_id = student4_id;
  END IF;

  IF student5_id IS NOT NULL THEN
    UPDATE public.users SET
      name = 'Dev Singh',
      prn = '2022001005',
      phone_no = '+919876543214',
      college_email = 'dev.singh@college.edu',
      personal_email = 'dev.singh@gmail.com',
      dob = '2003-11-30',
      department = 'MECH',
      division = 'B',
      current_semester = 6,
      passout_year = 2026,
      interests = ARRAY['gaming', 'esports', 'technical', 'robotics'],
      gender = 'Male'
    WHERE user_id = student5_id;
  END IF;

  -- ================================================================
  -- Create admin profiles
  -- ================================================================
  IF admin1_id IS NOT NULL THEN
    INSERT INTO public.admins (admin_id, name, email, college_email, admin_type, phone_no, gender)
    VALUES (admin1_id, 'Organizer One', 'organizer@unibuzz.com', 'organizer@college.edu', 'organizer', '+919000000001', 'Male')
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  IF admin2_id IS NOT NULL THEN
    INSERT INTO public.admins (admin_id, name, email, college_email, admin_type, phone_no, gender)
    VALUES (admin2_id, 'Prof. Rajesh Kapoor', 'mentor.kapoor@college.edu', 'mentor.kapoor@college.edu', 'mentor', '+919000000002', 'Male')
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  IF admin3_id IS NOT NULL THEN
    INSERT INTO public.admins (admin_id, name, email, college_email, admin_type, phone_no, gender)
    VALUES (admin3_id, 'TechCorp Sponsor', 'sponsor@techcorp.com', null, 'sponsor', '+919000000003', 'Male')
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  IF admin4_id IS NOT NULL THEN
    INSERT INTO public.admins (admin_id, name, email, college_email, admin_type, phone_no, gender)
    VALUES (admin4_id, 'Organizer Two', 'organizer2@unibuzz.com', 'organizer2@college.edu', 'organizer', '+919000000004', 'Female')
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  IF admin5_id IS NOT NULL THEN
    INSERT INTO public.admins (admin_id, name, email, college_email, admin_type, phone_no, gender)
    VALUES (admin5_id, 'Prof. Meena Gupta', 'mentor.gupta@college.edu', 'mentor.gupta@college.edu', 'mentor', '+919000000005', 'Female')
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  -- ================================================================
  -- Create Clubs
  -- ================================================================
  club1_id := uuid_generate_v4();
  club2_id := uuid_generate_v4();
  club3_id := uuid_generate_v4();

  IF admin1_id IS NOT NULL THEN
    INSERT INTO public.clubs (club_id, name, host_admin_id, department, pass_code, mentor_id, about_club, approved_by_mentor, member_count)
    VALUES 
      (club1_id, 'CodeCraft Club', admin1_id, 'CSE', 'CODE2024', admin2_id,
       'The premier coding and technology club. We organize hackathons, coding competitions, and tech workshops.',
       true, 25),
      (club2_id, 'Cultural Committee', admin4_id, 'CSE_AI_ML', 'CULT2024', admin5_id,
       'Celebrating art, music, and dance. We bring cultural vibrancy to campus through events and festivals.',
       true, 40);
    
    INSERT INTO public.clubs (club_id, name, host_admin_id, department, pass_code, mentor_id, about_club, approved_by_mentor, member_count)
    VALUES 
      (club3_id, 'Sports Council', admin1_id, 'MECH', 'SPORT2024', admin2_id,
       'Promoting fitness and sportsmanship. Inter-college tournaments, fitness drives, and sports events.',
       true, 35);
  END IF;

  -- ================================================================
  -- Club Members
  -- ================================================================
  IF admin1_id IS NOT NULL AND admin4_id IS NOT NULL THEN
    INSERT INTO public.club_members (club_id, admin_id, role)
    VALUES
      (club1_id, admin1_id, 'president'),
      (club2_id, admin4_id, 'president')
    ON CONFLICT DO NOTHING;
  END IF;

  -- ================================================================
  -- Organizer Profiles
  -- ================================================================
  IF admin1_id IS NOT NULL THEN
    INSERT INTO public.organizer_profiles (admin_id, club_id, department, role_in_club, approved)
    VALUES 
      (admin1_id, club1_id, 'CSE', 'President', true)
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  IF admin4_id IS NOT NULL THEN
    INSERT INTO public.organizer_profiles (admin_id, club_id, department, role_in_club, approved)
    VALUES 
      (admin4_id, club2_id, 'CSE_AI_ML', 'President', true)
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  -- ================================================================
  -- Mentor Profiles
  -- ================================================================
  IF admin2_id IS NOT NULL THEN
    INSERT INTO public.mentor_profiles (admin_id, department, specialization, qualification, years_experience, about, achievements, image_url)
    VALUES (admin2_id, 'CSE', 'Machine Learning & AI', 'Ph.D. Computer Science',
      15, 'Expert in ML/AI with 15 years of research experience. Published 50+ papers in top conferences.',
      'IEEE Fellow, Best Paper Award ACM 2023, 50+ Publications',
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&q=80')
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  IF admin5_id IS NOT NULL THEN
    INSERT INTO public.mentor_profiles (admin_id, department, specialization, qualification, years_experience, about, achievements, image_url)
    VALUES (admin5_id, 'CSE_AI_ML', 'Data Science & Analytics', 'Ph.D. Data Science',
      12, 'Data science expert specializing in big data analytics and visualization. Active industry collaborator.',
      'Google Research Award 2022, 30+ Publications, Industry Collaboration Lead',
      'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&q=80')
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  -- ================================================================
  -- Sponsor Profile
  -- ================================================================
  IF admin3_id IS NOT NULL THEN
    INSERT INTO public.sponsor_profiles (admin_id, company_name, sponsor_code, about_company, website_link)
    VALUES (admin3_id, 'TechCorp Solutions', 'TECH2024',
      'Leading technology solutions provider. Supporting student innovation and tech events.',
      'https://techcorp.example.com')
    ON CONFLICT (admin_id) DO NOTHING;
  END IF;

  -- ================================================================
  -- Create Events (8 diverse events)
  -- ================================================================
  event1_id := uuid_generate_v4();
  event2_id := uuid_generate_v4();
  event3_id := uuid_generate_v4();
  event4_id := uuid_generate_v4();
  event5_id := uuid_generate_v4();
  event6_id := uuid_generate_v4();
  event7_id := uuid_generate_v4();
  event8_id := uuid_generate_v4();

  IF admin1_id IS NOT NULL THEN
    -- Event 1: Hackathon (technical, team)
    INSERT INTO public.events (event_id, club_id, name, created_by_admin, rounds_count, rounds_json, description, event_type, poster_url, is_paid, fee_amount, min_members, max_members, event_place, mode, max_capacity, rules, prizes, is_active)
    VALUES (
      event1_id, club1_id, 'HackFusion 2026', admin1_id, 3,
      '[{"round": 1, "name": "Ideation", "start": "2026-03-15T09:00:00", "end": "2026-03-15T18:00:00"},
        {"round": 2, "name": "Development", "start": "2026-03-16T09:00:00", "end": "2026-03-16T22:00:00"},
        {"round": 3, "name": "Final Pitch", "start": "2026-03-17T10:00:00", "end": "2026-03-17T16:00:00"}]'::jsonb,
      'The ultimate 36-hour hackathon! Build innovative solutions to real-world problems. Prizes worth ₹50,000+. Network with industry mentors and showcase your skills.',
      'technical',
      'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?w=800&q=80',
      true, 200, 2, 4, 'Main Auditorium, Block A', 'offline', 100,
      ARRAY['Teams of 2-4 members', 'Bring your own laptop', 'Original code only', 'Internet access provided', 'Food and beverages included'],
      '[{"position": "1st", "prize": "₹25,000 + Internship"}, {"position": "2nd", "prize": "₹15,000"}, {"position": "3rd", "prize": "₹10,000"}]'::jsonb,
      true
    );

    -- Event 2: Cultural Fest (cultural, solo)
    INSERT INTO public.events (event_id, club_id, name, created_by_admin, rounds_count, rounds_json, description, event_type, poster_url, is_paid, fee_amount, min_members, max_members, event_place, mode, max_capacity, rules, prizes, is_active)
    VALUES (
      event2_id, club2_id, 'Rhythm & Blues Night', admin4_id, 1,
      '[{"round": 1, "name": "Performance", "start": "2026-03-20T18:00:00", "end": "2026-03-20T22:00:00"}]'::jsonb,
      'An evening of mesmerizing music performances. Solo and duet categories. Show your vocal/instrumental talent on the big stage!',
      'musical',
      'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=800&q=80',
      false, 0, 1, 2, 'Open Air Theatre', 'offline', 50,
      ARRAY['Solo or Duet performance', '5 minutes per act', 'Backing tracks allowed', 'Original compositions get bonus'],
      '[{"position": "1st", "prize": "₹10,000"}, {"position": "2nd", "prize": "₹5,000"}]'::jsonb,
      true
    );

    -- Event 3: Sports Tournament
    INSERT INTO public.events (event_id, club_id, name, created_by_admin, rounds_count, rounds_json, description, event_type, poster_url, is_paid, fee_amount, min_members, max_members, event_place, mode, max_capacity, rules, prizes, is_active)
    VALUES (
      event3_id, club3_id, 'Thunder Cricket League', admin1_id, 4,
      '[{"round": 1, "name": "Group Stage", "start": "2026-03-22T08:00:00", "end": "2026-03-22T18:00:00"},
        {"round": 2, "name": "Quarter Finals", "start": "2026-03-23T09:00:00", "end": "2026-03-23T17:00:00"},
        {"round": 3, "name": "Semi Finals", "start": "2026-03-24T10:00:00", "end": "2026-03-24T16:00:00"},
        {"round": 4, "name": "Finals", "start": "2026-03-25T14:00:00", "end": "2026-03-25T18:00:00"}]'::jsonb,
      'Inter-department T20 cricket tournament. 4 days of intense cricket action. Form your team and compete for glory!',
      'sports',
      'https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=800&q=80',
      true, 500, 11, 15, 'College Cricket Ground', 'offline', 16,
      ARRAY['Teams of 11-15 members', 'College ID mandatory', 'Follow ICC rules', 'White cricket attire'],
      '[{"position": "1st", "prize": "₹30,000 + Trophy"}, {"position": "2nd", "prize": "₹15,000"}]'::jsonb,
      true
    );

    -- Event 4: Gaming Tournament
    INSERT INTO public.events (event_id, club_id, name, created_by_admin, rounds_count, rounds_json, description, event_type, poster_url, is_paid, fee_amount, min_members, max_members, event_place, mode, max_capacity, rules, prizes, is_active)
    VALUES (
      event4_id, club1_id, 'Valorant Championship', admin1_id, 3,
      '[{"round": 1, "name": "Group Stage", "start": "2026-04-01T10:00:00", "end": "2026-04-01T18:00:00"},
        {"round": 2, "name": "Semis", "start": "2026-04-02T14:00:00", "end": "2026-04-02T18:00:00"},
        {"round": 3, "name": "Grand Final", "start": "2026-04-03T16:00:00", "end": "2026-04-03T20:00:00"}]'::jsonb,
      'The biggest Valorant tournament on campus! 5v5 competitive matches. Show your skills and climb the ranks!',
      'gaming',
      'https://images.unsplash.com/photo-1542751371-adc38448a05e?w=800&q=80',
      true, 100, 5, 5, 'Computer Lab, Block C', 'offline', 32,
      ARRAY['Teams of 5', 'Bring your own peripherals', 'PCs provided', 'No third-party software', 'Unrated accounts not allowed'],
      '[{"position": "1st", "prize": "₹15,000 + Gaming Headset"}, {"position": "2nd", "prize": "₹8,000"}]'::jsonb,
      true
    );

    -- Event 5: Workshop
    INSERT INTO public.events (event_id, club_id, name, created_by_admin, rounds_count, rounds_json, description, event_type, poster_url, is_paid, fee_amount, min_members, max_members, event_place, mode, max_capacity, rules, prizes, is_active)
    VALUES (
      event5_id, club1_id, 'Flutter Dev Bootcamp', admin1_id, 1,
      '[{"round": 1, "name": "Workshop", "start": "2026-03-28T10:00:00", "end": "2026-03-28T17:00:00"}]'::jsonb,
      'Hands-on Flutter development workshop. Build a complete app from scratch! Includes Firebase integration, state management, and UI design patterns.',
      'workshop',
      'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=800&q=80',
      true, 150, 1, 1, 'Seminar Hall, Block B', 'offline', 80,
      ARRAY['Bring laptop with Flutter installed', 'Basic programming knowledge required', 'Certificate provided'],
      null,
      true
    );

    -- Event 6: Dance Competition
    INSERT INTO public.events (event_id, club_id, name, created_by_admin, rounds_count, rounds_json, description, event_type, poster_url, is_paid, fee_amount, min_members, max_members, event_place, mode, max_capacity, rules, prizes, is_active)
    VALUES (
      event6_id, club2_id, 'Groove Wars', admin4_id, 2,
      '[{"round": 1, "name": "Prelims", "start": "2026-04-05T14:00:00", "end": "2026-04-05T18:00:00"},
        {"round": 2, "name": "Finals", "start": "2026-04-06T16:00:00", "end": "2026-04-06T20:00:00"}]'::jsonb,
      'Inter-college dance battle! Solo and group categories. Hip-hop, contemporary, classical — all styles welcome.',
      'dance',
      'https://images.unsplash.com/photo-1508700115892-45ecd05ae2ad?w=800&q=80',
      false, 0, 1, 8, 'Main Stage, Campus Ground', 'offline', 40,
      ARRAY['Any dance style', '3-5 minute performance', 'Props allowed', 'No offensive content'],
      '[{"position": "1st", "prize": "₹12,000"}, {"position": "2nd", "prize": "₹6,000"}, {"position": "3rd", "prize": "₹3,000"}]'::jsonb,
      true
    );

    -- Event 7: Art Exhibition
    INSERT INTO public.events (event_id, club_id, name, created_by_admin, rounds_count, rounds_json, description, event_type, poster_url, is_paid, fee_amount, min_members, max_members, event_place, mode, max_capacity, rules, prizes, is_active)
    VALUES (
      event7_id, club2_id, 'Canvas & Beyond', admin4_id, 1,
      '[{"round": 1, "name": "Exhibition", "start": "2026-04-10T10:00:00", "end": "2026-04-10T18:00:00"}]'::jsonb,
      'Express yourself through art! Painting, sketching, digital art — submit your masterpiece and win recognition.',
      'art',
      'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?w=800&q=80',
      false, 0, 1, 1, 'Art Gallery, Library Building', 'offline', 60,
      ARRAY['Any medium accepted', 'Original work only', 'Size: Max A2', 'Digital submissions via email'],
      '[{"position": "1st", "prize": "₹8,000 + Art Kit"}, {"position": "2nd", "prize": "₹4,000"}]'::jsonb,
      true
    );

    -- Event 8: Tech Session (online)
    INSERT INTO public.events (event_id, club_id, name, created_by_admin, rounds_count, rounds_json, description, event_type, poster_url, is_paid, fee_amount, min_members, max_members, event_place, mode, max_capacity, rules, prizes, is_active)
    VALUES (
      event8_id, club1_id, 'AI/ML Masterclass', admin1_id, 1,
      '[{"round": 1, "name": "Session", "start": "2026-04-12T15:00:00", "end": "2026-04-12T17:00:00"}]'::jsonb,
      'Deep dive into AI/ML fundamentals with industry expert. Learn about neural networks, NLP, and computer vision in this intensive session.',
      'session',
      'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800&q=80',
      false, 0, 1, 1, 'Online - Google Meet', 'online', 200,
      ARRAY['Open to all departments', 'Laptop required', 'Recording will be shared'],
      null,
      true
    );
  END IF;

  -- ================================================================
  -- Event Registrations (triggers create participate rows + increment count)
  -- ================================================================
  IF student1_id IS NOT NULL AND admin1_id IS NOT NULL THEN
    -- Rahul registers for HackFusion & Flutter Workshop
    INSERT INTO public.event_registrations (event_id, user_id)
    VALUES (event1_id, student1_id), (event5_id, student1_id)
    ON CONFLICT DO NOTHING;
  END IF;

  IF student2_id IS NOT NULL AND admin1_id IS NOT NULL THEN
    -- Priya registers for Cultural & Dance events
    INSERT INTO public.event_registrations (event_id, user_id)
    VALUES (event2_id, student2_id), (event6_id, student2_id)
    ON CONFLICT DO NOTHING;
  END IF;

  IF student3_id IS NOT NULL AND admin1_id IS NOT NULL THEN
    -- Arjun registers for Cricket & Gaming
    INSERT INTO public.event_registrations (event_id, user_id)
    VALUES (event3_id, student3_id), (event4_id, student3_id)
    ON CONFLICT DO NOTHING;
  END IF;

  IF student4_id IS NOT NULL AND admin1_id IS NOT NULL THEN
    -- Sneha registers for Workshop & AI Session
    INSERT INTO public.event_registrations (event_id, user_id)
    VALUES (event5_id, student4_id), (event8_id, student4_id)
    ON CONFLICT DO NOTHING;
  END IF;

  IF student5_id IS NOT NULL AND admin1_id IS NOT NULL THEN
    -- Dev registers for Gaming & Art
    INSERT INTO public.event_registrations (event_id, user_id)
    VALUES (event4_id, student5_id), (event7_id, student5_id)
    ON CONFLICT DO NOTHING;
  END IF;

  -- ================================================================
  -- Teams (for team events)
  -- ================================================================
  IF student1_id IS NOT NULL AND student4_id IS NOT NULL THEN
    team1_id := uuid_generate_v4();
    INSERT INTO public.teams (team_id, team_name, event_id, mentor_id, created_by)
    VALUES (team1_id, 'Code Warriors', event1_id, admin2_id, student1_id);

    INSERT INTO public.team_members (team_id, user_id, role)
    VALUES 
      (team1_id, student1_id, 'leader'),
      (team1_id, student4_id, 'member')
    ON CONFLICT DO NOTHING;
  END IF;

  IF student3_id IS NOT NULL AND student5_id IS NOT NULL THEN
    team2_id := uuid_generate_v4();
    INSERT INTO public.teams (team_id, team_name, event_id, created_by)
    VALUES (team2_id, 'Pixel Pushers', event4_id, student3_id);

    INSERT INTO public.team_members (team_id, user_id, role)
    VALUES 
      (team2_id, student3_id, 'leader'),
      (team2_id, student5_id, 'member')
    ON CONFLICT DO NOTHING;
  END IF;

  -- ================================================================
  -- Mentee Requests
  -- ================================================================
  IF admin2_id IS NOT NULL AND student1_id IS NOT NULL THEN
    INSERT INTO public.mentees (mentor_id, entity_type, entity_id, accepted)
    VALUES (admin2_id, 'user', student1_id, true);
  END IF;

  IF admin5_id IS NOT NULL AND student2_id IS NOT NULL THEN
    INSERT INTO public.mentees (mentor_id, entity_type, entity_id, accepted)
    VALUES (admin5_id, 'user', student2_id, false);
  END IF;

  -- ================================================================
  -- Sponsorships
  -- ================================================================
  IF admin3_id IS NOT NULL THEN
    INSERT INTO public.sponsorships (club_id, event_id, sponsor_admin_id, sponsorship_type, amount, accepted, about_sponsorship)
    VALUES 
      (club1_id, event1_id, admin3_id, 'monetary', 25000, true, 'Prize pool sponsorship for HackFusion 2026'),
      (club1_id, event5_id, admin3_id, 'beverage', 5000, true, 'Refreshments for Flutter Bootcamp');
  END IF;

  -- ================================================================
  -- Attendance (for a past-like scenario — simulate attended events)
  -- ================================================================
  -- We skip attendance seed data to keep things clean for testing

  -- ================================================================
  -- Certificates (for completed events)
  -- ================================================================
  -- Certificates would be issued after events end, skip for now

  RAISE NOTICE 'Seed data inserted successfully!';
END $$;
