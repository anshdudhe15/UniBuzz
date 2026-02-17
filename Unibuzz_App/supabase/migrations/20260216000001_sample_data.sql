-- ================================
-- UniBuzz: Complete Sample Data from Flutter App
-- Run this AFTER the initial schema
-- ================================

-- Note: Replace UUIDs with actual admin/user IDs from your auth.users table
-- You can get these by running: SELECT id, email FROM auth.users;

-- ================================================================
-- 1) Sample Clubs
-- ================================================================
INSERT INTO public.clubs (club_id, name, department, about_club, approved_by_mentor, created_at)
VALUES
  ('1a2b3c4d-0001-0000-0000-000000000001', 'Tech Club', 'CSE', 'Innovation through code. We organize hackathons, workshops, and tech talks.', true, now()),
  ('1a2b3c4d-0002-0000-0000-000000000002', 'Robotics Club', 'ENTC', 'Build, battle, and innovate with robots. RoboWars, line followers, and more.', true, now()),
  ('1a2b3c4d-0003-0000-0000-000000000003', 'Cultural Committee', 'IT', 'Celebrating art, music, and dance. We bring the cultural festivities to life.', true, now()),
  ('1a2b3c4d-0004-0000-0000-000000000004', 'AI Society', 'CSE_AI_ML', 'Exploring AI/ML through projects, research, and competitions.', true, now()),
  ('1a2b3c4d-0005-0000-0000-000000000005', 'Music Club', 'IT', 'From acoustics to DJ nights, we create the soundtrack of campus life.', true, now()),
  ('1a2b3c4d-0006-0000-0000-000000000006', 'Sports Committee', 'MECH', 'Fitness, tournaments, and sportsmanship. Let''s play!', true, now()),
  ('1a2b3c4d-0007-0000-0000-000000000007', 'Google DSC', 'CSE', 'Empowering students with Google technologies. Workshops, hackathons, and study jams. GDSC is a community of students passionate about Google technologies.', true, now()),
  ('1a2b3c4d-0008-0000-0000-000000000008', 'Blockchain Society', 'IT', 'Exploring decentralized tech and Web3. Build DApps, smart contracts, and DeFi protocols.', true, now()),
  ('1a2b3c4d-0009-0000-0000-000000000009', 'Gaming Club', 'CSE', 'Esports tournaments, BGMI, FIFA, and gaming nights.', true, now()),
  ('1a2b3c4d-0010-0000-0000-000000000010', 'Drama Club', 'IT', 'Theatre, standup comedy, and performing arts.', true, now()),
  ('1a2b3c4d-0011-0000-0000-000000000011', 'Chess Club', 'CSE', 'Strategic thinking through chess. Regular tournaments and coaching.', true, now()),
  ('1a2b3c4d-0012-0000-0000-000000000012', 'AWS Club', 'CSE', 'Cloud computing enthusiasts. AWS workshops and certifications.', true, now()),
  ('1a2b3c4d-0013-0000-0000-000000000013', 'Toastmasters Club', 'MECH', 'Public speaking and leadership development.', true, now()),
  ('1a2b3c4d-0014-0000-0000-000000000014', 'Coding Club', 'CSE', 'CP contests, DSA sessions, and interview prep. Codeforces, LeetCode practice.', true, now()),
  ('1a2b3c4d-0015-0000-0000-000000000015', 'E-Cell', 'IT', 'Entrepreneurship Cell - For aspiring founders. Pitch events, startup mentorship, and investor connects.', true, now()),
  ('1a2b3c4d-0016-0000-0000-000000000016', 'Photography Club', 'ENTC', 'Capture moments. Photowalks, film screenings, and editing workshops.', true, now()),
  ('1a2b3c4d-0017-0000-0000-000000000017', 'NSS', 'CIVIL', 'National Service Scheme. Blood drives, village visits, and awareness campaigns. Community service focused.', true, now()),
  ('1a2b3c4d-0018-0000-0000-000000000018', 'Science Society', 'CSE_AI_ML', 'Physics, Chemistry, and scientific exploration. Guest lectures and experiments.', true, now())
ON CONFLICT (club_id) DO NOTHING;

-- ================================================================
-- 2) Sample Events
-- ================================================================
INSERT INTO public.events (
  event_id, club_id, name, description, event_type, poster_url, 
  is_paid, fee_amount, min_members, max_members, event_place, mode, 
  rounds_count, rounds_json, created_at, updated_at
)
VALUES
  -- Tech Events
  (
    '2a2b3c4d-0001-0000-0000-000000000001',
    '1a2b3c4d-0001-0000-0000-000000000001',
    'Hackathon 24',
    'Code all night, win big prizes. 24-hour hackathon with tracks in AI/ML, Web3, HealthTech, and FinTech.',
    'technical',
    'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600&q=80',
    true,
    200,
    2,
    4,
    'CS Block Lab 301',
    'offline',
    2,
    '[{"round": 1, "start": "2026-02-17T09:00:00Z", "end": "2026-02-17T21:00:00Z"}, {"round": 2, "start": "2026-02-18T09:00:00Z", "end": "2026-02-18T18:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0002-0000-0000-000000000002',
    '1a2b3c4d-0004-0000-0000-000000000004',
    'AI/ML Buildathon',
    'Build intelligent applications using GenAI, LLMs, and computer vision in 12 hours.',
    'workshop',
    'https://images.unsplash.com/photo-1555949963-ff9fe0c870eb?w=600&q=80',
    true,
    150,
    2,
    3,
    'Seminar Hall A',
    'offline',
    1,
    '[{"round": 1, "start": "2026-03-05T09:00:00Z", "end": "2026-03-05T21:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0003-0000-0000-000000000003',
    '1a2b3c4d-0002-0000-0000-000000000002',
    'RoboWars',
    'Battle of the bots in the main arena. Build your robot and compete for glory!',
    'technical',
    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=600&q=80',
    true,
    300,
    2,
    5,
    'Main Arena',
    'offline',
    3,
    '[{"round": 1, "start": "2026-02-20T10:00:00Z", "end": "2026-02-20T12:00:00Z"}, {"round": 2, "start": "2026-02-20T14:00:00Z", "end": "2026-02-20T16:00:00Z"}, {"round": 3, "start": "2026-02-20T17:00:00Z", "end": "2026-02-20T19:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- Cultural Events
  (
    '2a2b3c4d-0004-0000-0000-000000000004',
    '1a2b3c4d-0005-0000-0000-000000000005',
    'Neon Night',
    'The biggest DJ night of the semester. Dance under neon lights with top DJs.',
    'musical',
    'https://images.unsplash.com/photo-1545128485-c400e7702796?w=600&q=80',
    true,
    149,
    1,
    1,
    'Open Air Theatre',
    'offline',
    1,
    '[{"round": 1, "start": "2026-02-16T20:00:00Z", "end": "2026-02-17T02:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0005-0000-0000-000000000005',
    '1a2b3c4d-0003-0000-0000-000000000003',
    'Nritya - Dance Competition',
    'Solo and group dance competition across western, classical, and freestyle categories.',
    'dance',
    'https://images.unsplash.com/photo-1547153760-18fc86324498?w=600&q=80',
    true,
    100,
    1,
    8,
    'Main Auditorium',
    'offline',
    2,
    '[{"round": 1, "start": "2026-03-01T14:00:00Z", "end": "2026-03-01T17:00:00Z"}, {"round": 2, "start": "2026-03-01T18:00:00Z", "end": "2026-03-01T21:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0006-0000-0000-000000000006',
    '1a2b3c4d-0003-0000-0000-000000000003',
    'Battle of Bands',
    'Rock the stage! Show your musical talent in this electrifying band competition.',
    'musical',
    'https://images.unsplash.com/photo-1524368535928-5b5e00ddc76b?w=600&q=80',
    true,
    500,
    3,
    6,
    'Open Air Theatre',
    'offline',
    2,
    '[{"round": 1, "start": "2026-03-08T16:00:00Z", "end": "2026-03-08T19:00:00Z"}, {"round": 2, "start": "2026-03-08T20:00:00Z", "end": "2026-03-08T23:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- Sports Events
  (
    '2a2b3c4d-0007-0000-0000-000000000007',
    '1a2b3c4d-0006-0000-0000-000000000006',
    'Cricket Premier League',
    'Inter-department cricket tournament. Form your team and compete for the trophy!',
    'sports',
    'https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=600&q=80',
    true,
    800,
    11,
    15,
    'Sports Ground',
    'offline',
    4,
    '[{"round": 1, "start": "2026-02-25T08:00:00Z", "end": "2026-02-25T18:00:00Z"}, {"round": 2, "start": "2026-02-26T08:00:00Z", "end": "2026-02-26T18:00:00Z"}, {"round": 3, "start": "2026-02-27T08:00:00Z", "end": "2026-02-27T18:00:00Z"}, {"round": 4, "start": "2026-02-28T10:00:00Z", "end": "2026-02-28T18:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0008-0000-0000-000000000008',
    '1a2b3c4d-0006-0000-0000-000000000006',
    'Marathon - Run for Health',
    'A 10K marathon promoting fitness and wellness. Run for a cause!',
    'sports',
    'https://images.unsplash.com/photo-1452626038306-9aae5e071dd3?w=600&q=80',
    false,
    0,
    1,
    1,
    'Campus Roads',
    'offline',
    1,
    '[{"round": 1, "start": "2026-03-15T06:00:00Z", "end": "2026-03-15T10:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- Workshops
  (
    '2a2b3c4d-0009-0000-0000-000000000009',
    '1a2b3c4d-0001-0000-0000-000000000001',
    'React & Next.js Masterclass',
    'Learn modern web development from industry experts. Build full-stack applications.',
    'workshop',
    'https://images.unsplash.com/photo-1633356122544-f134324a6cee?w=600&q=80',
    true,
    199,
    1,
    1,
    'Online (Zoom)',
    'online',
    3,
    '[{"round": 1, "start": "2026-02-22T10:00:00Z", "end": "2026-02-22T13:00:00Z"}, {"round": 2, "start": "2026-02-23T10:00:00Z", "end": "2026-02-23T13:00:00Z"}, {"round": 3, "start": "2026-02-24T10:00:00Z", "end": "2026-02-24T13:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0010-0000-0000-000000000010',
    '1a2b3c4d-0004-0000-0000-000000000004',
    'Introduction to Large Language Models',
    'Dive into the world of GPT, LLaMA, and transformer architectures. Hands-on with APIs.',
    'session',
    'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=600&q=80',
    false,
    0,
    1,
    1,
    'Seminar Hall B',
    'offline',
    1,
    '[{"round": 1, "start": "2026-02-28T14:00:00Z", "end": "2026-02-28T17:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- Gaming
  (
    '2a2b3c4d-0011-0000-0000-000000000011',
    '1a2b3c4d-0001-0000-0000-000000000001',
    'BGMI Tournament',
    'Battle Royale showdown! Form squads and compete for the chicken dinner.',
    'gaming',
    'https://images.unsplash.com/photo-1542751371-adc38448a05e?w=600&q=80',
    true,
    100,
    4,
    4,
    'Online',
    'online',
    3,
    '[{"round": 1, "start": "2026-02-19T18:00:00Z", "end": "2026-02-19T20:00:00Z"}, {"round": 2, "start": "2026-02-20T18:00:00Z", "end": "2026-02-20T20:00:00Z"}, {"round": 3, "start": "2026-02-21T18:00:00Z", "end": "2026-02-21T21:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0012-0000-0000-000000000012',
    '1a2b3c4d-0009-0000-0000-000000000009',
    'FIFA 24 Championship',
    'Virtual football madness! 1v1 knockout tournament. Only the best will survive.',
    'gaming',
    'https://images.unsplash.com/photo-1555599358-653b8cc45c08?w=600&q=80',
    true,
    50,
    1,
    1,
    'Gaming Zone - Student Center',
    'offline',
    4,
    '[{"round": 1, "start": "2026-03-02T15:00:00Z", "end": "2026-03-02T17:00:00Z"}, {"round": 2, "start": "2026-03-02T17:30:00Z", "end": "2026-03-02T19:00:00Z"}, {"round": 3, "start": "2026-03-02T19:30:00Z", "end": "2026-03-02T20:30:00Z"}, {"round": 4, "start": "2026-03-02T21:00:00Z", "end": "2026-03-02T22:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- More Hackathons
  (
    '2a2b3c4d-0013-0000-0000-000000000013',
    '1a2b3c4d-0001-0000-0000-000000000001',
    'Smart India Hackathon 2026',
    'India''s largest national hackathon. Build solutions for real government problem statements.',
    'technical',
    'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?w=600&q=80',
    false,
    0,
    6,
    6,
    'Online + Nodal Center',
    'offline',
    1,
    '[{"round": 1, "start": "2026-03-10T09:00:00Z", "end": "2026-03-11T21:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0014-0000-0000-000000000014',
    '1a2b3c4d-0008-0000-0000-000000000008',
    'HackNova - Web3 Edition',
    '24-hour blockchain and Web3 themed hackathon with top mentors from the industry.',
    'technical',
    'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600&q=80',
    true,
    200,
    2,
    4,
    'CS Lab 301-304',
    'offline',
    1,
    '[{"round": 1, "start": "2026-02-28T10:00:00Z", "end": "2026-03-01T10:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0015-0000-0000-000000000015',
    '1a2b3c4d-0014-0000-0000-000000000014',
    'CodeSprint - DSA Contest',
    'Competitive programming contest. Solve 8 problems in 3 hours. Codeforces-style.',
    'technical',
    'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=600&q=80',
    false,
    0,
    1,
    1,
    'Online (HackerRank)',
    'online',
    1,
    '[{"round": 1, "start": "2026-02-22T19:00:00Z", "end": "2026-02-22T22:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- More Cultural Events
  (
    '2a2b3c4d-0016-0000-0000-000000000016',
    '1a2b3c4d-0003-0000-0000-000000000003',
    'Cultural Fest Opening',
    'Join us for the grand opening ceremony with special guests and performances.',
    'cultural',
    'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800&q=80',
    false,
    0,
    1,
    1,
    'Open Air Theatre',
    'offline',
    1,
    '[{"round": 1, "start": "2026-02-15T18:00:00Z", "end": "2026-02-15T21:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0017-0000-0000-000000000017',
    '1a2b3c4d-0010-0000-0000-000000000010',
    'Standup Comedy Night',
    'Laugh your hearts out with the best college comedians.',
    'cultural',
    'https://images.unsplash.com/photo-1585699324551-f6c309eedeca?w=800&q=80',
    true,
    199,
    1,
    1,
    'Main Auditorium',
    'offline',
    1,
    '[{"round": 1, "start": "2026-02-14T19:00:00Z", "end": "2026-02-14T21:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- More Sports
  (
    '2a2b3c4d-0018-0000-0000-000000000018',
    '1a2b3c4d-0006-0000-0000-000000000006',
    'Basketball Finals',
    'Inter-college championship match.',
    'sports',
    'https://images.unsplash.com/photo-1519861531473-920026393112?w=800&q=80',
    false,
    0,
    5,
    12,
    'Indoor Stadium',
    'offline',
    1,
    '[{"round": 1, "start": "2026-02-16T16:00:00Z", "end": "2026-02-16T18:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0019-0000-0000-000000000019',
    '1a2b3c4d-0011-0000-0000-000000000011',
    'Chess Tournament',
    'Checkmate your way to victory.',
    'gaming',
    'https://images.unsplash.com/photo-1529699211952-734e80c4d42b?w=800&q=80',
    true,
    50,
    1,
    1,
    'Recreation Room',
    'offline',
    7,
    '[{"round": 1, "start": "2026-02-18T10:00:00Z", "end": "2026-02-18T18:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- Guest Lectures & Sessions
  (
    '2a2b3c4d-0020-0000-0000-000000000020',
    '1a2b3c4d-0018-0000-0000-000000000018',
    'Guest Lecture: Quantum Mechanics',
    'Deep dive into quantum mechanics by Prof. Robert Wilson.',
    'session',
    'https://images.unsplash.com/photo-1635070041078-e363dbe005cb?w=800&q=80',
    false,
    0,
    1,
    1,
    'Lecture Hall 1',
    'offline',
    1,
    '[{"round": 1, "start": "2026-02-20T11:00:00Z", "end": "2026-02-20T13:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- More Workshops
  (
    '2a2b3c4d-0021-0000-0000-000000000021',
    '1a2b3c4d-0007-0000-0000-000000000007',
    'Flutter App Development Bootcamp',
    'Go from zero to deploying your first Flutter app in 2 days!',
    'workshop',
    'https://images.unsplash.com/photo-1512941937669-90a1b58e7e9c?w=600&q=80',
    true,
    199,
    1,
    1,
    'CS Lab 201',
    'offline',
    2,
    '[{"round": 1, "start": "2026-02-26T10:00:00Z", "end": "2026-02-26T17:00:00Z"}, {"round": 2, "start": "2026-02-27T10:00:00Z", "end": "2026-02-27T17:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0022-0000-0000-000000000022',
    '1a2b3c4d-0012-0000-0000-000000000012',
    'Cloud Computing with AWS',
    'Hands-on AWS workshop covering EC2, S3, Lambda, and deployment pipelines.',
    'workshop',
    'https://images.unsplash.com/photo-1451187580459-43490279c0fa?w=600&q=80',
    true,
    99,
    1,
    1,
    'CS Lab 401',
    'offline',
    1,
    '[{"round": 1, "start": "2026-03-01T10:00:00Z", "end": "2026-03-01T17:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0023-0000-0000-000000000023',
    '1a2b3c4d-0013-0000-0000-000000000013',
    'Public Speaking Bootcamp',
    'Overcome stage fright. Learn storytelling, body language, and vocal techniques.',
    'workshop',
    'https://images.unsplash.com/photo-1475721027785-f74eccf877e2?w=600&q=80',
    false,
    0,
    1,
    1,
    'Mini Auditorium',
    'offline',
    1,
    '[{"round": 1, "start": "2026-02-28T15:00:00Z", "end": "2026-02-28T18:00:00Z"}]'::jsonb,
    now(),
    now()
  ),
  
  -- Tech Fests
  (
    '2a2b3c4d-0024-0000-0000-000000000024',
    '1a2b3c4d-0001-0000-0000-000000000001',
    'TechVista 2026',
    'The flagship annual tech fest. 30+ events, workshops, hackathons, and celebrity talks.',
    'fest',
    'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=600&q=80',
    true,
    500,
    1,
    1,
    'Entire Campus',
    'offline',
    1,
    '[{"round": 1, "start": "2026-03-20T00:00:00Z", "end": "2026-03-22T23:59:59Z"}]'::jsonb,
    now(),
    now()
  ),
  (
    '2a2b3c4d-0025-0000-0000-000000000025',
    '1a2b3c4d-0003-0000-0000-000000000003',
    'Sanskriti - Cultural Fest',
    'A 3-day celebration of art, music, dance, drama, and everything creative.',
    'fest',
    'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=600&q=80',
    true,
    300,
    1,
    1,
    'Entire Campus',
    'offline',
    1,
    '[{"round": 1, "start": "2026-04-05T00:00:00Z", "end": "2026-04-07T23:59:59Z"}]'::jsonb,
    now(),
    now()
  )
ON CONFLICT (event_id) DO NOTHING;

-- ================================================================
-- 3) Pro Tip: Add your own user data after signup
-- ================================================================
-- After you create users through the app, you can add sample participations:
-- 
-- INSERT INTO public.event_registrations (event_id, user_id)
-- VALUES ('2a2b3c4d-0001-0000-0000-000000000001', '<your-user-id>');
--
-- INSERT INTO public.participate (user_id, event_id, event_name, status)
-- VALUES ('<your-user-id>', '2a2b3c4d-0001-0000-0000-000000000001', 'Hackathon 24', 'upcoming');

-- ================================================================
-- 4) Sample Mentors (Admin + Mentor Profile)
-- ================================================================
-- IMPORTANT: Mentors must first be created in auth.users table via Supabase Auth Dashboard
-- Steps to add mentors:
-- 1. Go to Supabase Dashboard > Authentication > Users > Add User
-- 2. Create user with email (e.g., ananya.sharma@university.edu) and password
-- 3. Copy the generated UUID from auth.users
-- 4. Run the INSERT statements below, replacing the UUIDs with actual auth user IDs
-- 5. Add mentor_profiles using the same admin_id

-- Mentor Data from Flutter App Mock Data:
-- Dr. Ananya Sharma - AI/ML Researcher - 15+ years
-- Prof. Rohan Mehta - Full-Stack Architect - 12+ years  
-- Dr. Priya Deshmukh - Cybersecurity Expert - 10+ years
-- Mr. Vikram Joshi - Product Manager - 9+ years
-- Dr. Sneha Kulkarni - Data Scientist - 11+ years
-- Prof. Arjun Nair - Robotics Engineer - 8+ years

-- EXAMPLE: After creating auth users, uncomment and replace UUIDs:
/*
-- Get auth user IDs first:
-- SELECT id, email FROM auth.users WHERE email LIKE '%@university.edu';

-- Sample admins (mentors) - REPLACE UUIDs with actual auth.users IDs
INSERT INTO public.admins (admin_id, name, email, admin_type, verified, created_at)
VALUES
  ('<auth-user-id-1>', 'Dr. Ananya Sharma', 'ananya.sharma@university.edu', 'mentor', true, now()),
  ('<auth-user-id-2>', 'Prof. Rohan Mehta', 'rohan.mehta@university.edu', 'mentor', true, now()),
  ('<auth-user-id-3>', 'Dr. Priya Deshmukh', 'priya.deshmukh@university.edu', 'mentor', true, now()),
  ('<auth-user-id-4>', 'Mr. Vikram Joshi', 'vikram.joshi@university.edu', 'mentor', true, now()),
  ('<auth-user-id-5>', 'Dr. Sneha Kulkarni', 'sneha.kulkarni@university.edu', 'mentor', true, now()),
  ('<auth-user-id-6>', 'Prof. Arjun Nair', 'arjun.nair@university.edu', 'mentor', true, now())
ON CONFLICT (admin_id) DO NOTHING;

-- Mentor profiles - REPLACE admin_id values with actual auth user IDs
INSERT INTO public.mentor_profiles (mentor_id, admin_id, specialization, qualification, years_experience, about, achievements, image_url, created_at)
VALUES
  (
    gen_random_uuid(),
    '<auth-user-id-1>',
    'Artificial Intelligence, Deep Learning, NLP, Computer Vision',
    'Ph.D. in AI/ML Research',
    15,
    'Dr. Ananya Sharma is a pioneering AI researcher with 15+ years of experience in machine learning and deep learning. She has published over 40 research papers in top-tier journals and has mentored 200+ students in their tech careers. Her work on neural network optimization has been cited over 3,000 times globally.',
    ARRAY['Best Paper Award — NeurIPS 2024', 'Google Research Scholar 2023', 'Patent holder — Adaptive Learning Systems', 'TEDx Speaker — Future of AI in Education'],
    'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&q=80',
    now()
  ),
  (
    gen_random_uuid(),
    '<auth-user-id-2>',
    'System Design, Cloud Architecture, React/Next.js, Node.js',
    'M.Tech in Computer Science',
    12,
    'Prof. Rohan Mehta is a full-stack wizard who transitioned from building scalable systems at Amazon to shaping the next generation of developers. He specializes in cloud-native architectures and has helped 50+ student teams ship production-grade products during hackathons.',
    ARRAY['Ex-Amazon SDE III', 'AWS Certified Solutions Architect — Professional', 'Built systems serving 10M+ users', 'HackMIT Grand Judge 2024'],
    'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=400&q=80',
    now()
  ),
  (
    gen_random_uuid(),
    '<auth-user-id-3>',
    'Cybersecurity, Ethical Hacking, Network Security, Cryptography',
    'Ph.D. in Cybersecurity',
    10,
    'Dr. Priya Deshmukh is a cybersecurity researcher and ethical hacking evangelist. She has worked with CERT-In and consulted for Fortune 500 companies on vulnerability assessments. Her workshops on penetration testing are legendary among students.',
    ARRAY['CERT-In Advisory Board Member', 'Discovered 12 CVEs in major systems', 'DEF CON Speaker 2023', 'Cyberguardian Award 2024'],
    'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=400&q=80',
    now()
  ),
  (
    gen_random_uuid(),
    '<auth-user-id-4>',
    'Product Management, UX Strategy, Growth Hacking, Startup Ops',
    'MBA & B.Tech',
    9,
    'Vikram Joshi brings real-world product thinking to academia. As an ex-Google PM, he has shipped features used by billions. He now mentors students on building products people love — from ideation to launch. His "Zero to One" workshop series is a campus favorite.',
    ARRAY['Ex-Google Product Manager', 'Launched 3 products with 100M+ users', 'Y Combinator Visiting Mentor', 'Forbes 30 Under 30 — 2021'],
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&q=80',
    now()
  ),
  (
    gen_random_uuid(),
    '<auth-user-id-5>',
    'Data Science, Statistical Modeling, Python/R, Big Data',
    'Ph.D. in Data Science',
    11,
    'Dr. Sneha Kulkarni is a data science powerhouse who has built predictive models for healthcare, finance, and e-commerce. She is passionate about making data science accessible and has created open-source curriculum used by 50+ universities.',
    ARRAY['Kaggle Grandmaster', 'Open-source contributor — 10K+ GitHub stars', 'Published 25+ research papers', 'Best Educator Award — University 2024'],
    'https://images.unsplash.com/photo-1594744803329-e58b31de8bf5?w=400&q=80',
    now()
  ),
  (
    gen_random_uuid(),
    '<auth-user-id-6>',
    'Robotics, IoT, Embedded Systems, Control Theory',
    'Ph.D. in Mechanical & Robotics',
    8,
    'Prof. Arjun Nair blends mechanical engineering with cutting-edge robotics. He led the university RoboWars team to 3 national championships and now mentors students building autonomous systems. His lab has produced 5 patents in the last 2 years.',
    ARRAY['3× National RoboWars Champion', '5 patents in autonomous systems', 'DRDO Research Collaboration', 'Best Innovation Award — TechFest 2024'],
    'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400&q=80',
    now()
  )
ON CONFLICT (mentor_id) DO NOTHING;
*/

-- ================================================================
-- End of sample data
-- ================================================================
