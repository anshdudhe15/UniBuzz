-- ============================================================
-- UniBuzz: Mentor Schema Updates + Demo Mentor Data
-- Run this AFTER initial_schema and sample_data migrations
-- ============================================================

-- ============================================================
-- STEP 1: Schema Alterations for mentor_profiles
-- ============================================================

-- Add image_url column
ALTER TABLE public.mentor_profiles
  ADD COLUMN IF NOT EXISTS image_url text;

-- Add created_at column
ALTER TABLE public.mentor_profiles
  ADD COLUMN IF NOT EXISTS created_at timestamptz DEFAULT now();

-- Change achievements from text → text[] (array)
-- If existing data is plain text, cast it safely
ALTER TABLE public.mentor_profiles
  ALTER COLUMN achievements TYPE text[]
  USING CASE
    WHEN achievements IS NULL THEN NULL
    WHEN achievements LIKE '{%' THEN achievements::text[]
    ELSE ARRAY[achievements]
  END;

-- Add a read-all policy so any authenticated user can view mentors
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'mentor_profiles' AND policyname = 'mentor_profiles_read_all'
  ) THEN
    CREATE POLICY "mentor_profiles_read_all"
      ON public.mentor_profiles
      FOR SELECT
      USING (true);
  END IF;
END $$;

-- CRITICAL: The initial schema only lets admins read the admins table.
-- We need a public SELECT policy so regular users can see mentor records.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'admins' AND policyname = 'admins_read_public'
  ) THEN
    CREATE POLICY "admins_read_public"
      ON public.admins
      FOR SELECT
      USING (true);
  END IF;
END $$;

-- ============================================================
-- STEP 2: Create auth users for mentors
-- These are demo/seed users with a known password: Mentor@123
-- ============================================================

-- Fixed UUIDs for reproducibility
DO $$
DECLARE
  mentor1_id uuid := 'a0000000-0000-0000-0000-000000000001';
  mentor2_id uuid := 'a0000000-0000-0000-0000-000000000002';
  mentor3_id uuid := 'a0000000-0000-0000-0000-000000000003';
  mentor4_id uuid := 'a0000000-0000-0000-0000-000000000004';
  mentor5_id uuid := 'a0000000-0000-0000-0000-000000000005';
  mentor6_id uuid := 'a0000000-0000-0000-0000-000000000006';
BEGIN

  -- --------------------------------------------------------
  -- 2a) Insert auth.users
  -- --------------------------------------------------------
  INSERT INTO auth.users (
    instance_id, id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, confirmation_token, recovery_token
  )
  VALUES
    ('00000000-0000-0000-0000-000000000000', mentor1_id, 'authenticated', 'authenticated',
     'ananya.sharma@university.edu', crypt('Mentor@123', gen_salt('bf')),
     now(), '{"provider":"email","providers":["email"]}', '{"name":"Dr. Ananya Sharma"}',
     now(), now(), '', ''),
    ('00000000-0000-0000-0000-000000000000', mentor2_id, 'authenticated', 'authenticated',
     'rohan.mehta@university.edu', crypt('Mentor@123', gen_salt('bf')),
     now(), '{"provider":"email","providers":["email"]}', '{"name":"Prof. Rohan Mehta"}',
     now(), now(), '', ''),
    ('00000000-0000-0000-0000-000000000000', mentor3_id, 'authenticated', 'authenticated',
     'priya.deshmukh@university.edu', crypt('Mentor@123', gen_salt('bf')),
     now(), '{"provider":"email","providers":["email"]}', '{"name":"Dr. Priya Deshmukh"}',
     now(), now(), '', ''),
    ('00000000-0000-0000-0000-000000000000', mentor4_id, 'authenticated', 'authenticated',
     'vikram.joshi@university.edu', crypt('Mentor@123', gen_salt('bf')),
     now(), '{"provider":"email","providers":["email"]}', '{"name":"Mr. Vikram Joshi"}',
     now(), now(), '', ''),
    ('00000000-0000-0000-0000-000000000000', mentor5_id, 'authenticated', 'authenticated',
     'sneha.kulkarni@university.edu', crypt('Mentor@123', gen_salt('bf')),
     now(), '{"provider":"email","providers":["email"]}', '{"name":"Dr. Sneha Kulkarni"}',
     now(), now(), '', ''),
    ('00000000-0000-0000-0000-000000000000', mentor6_id, 'authenticated', 'authenticated',
     'arjun.nair@university.edu', crypt('Mentor@123', gen_salt('bf')),
     now(), '{"provider":"email","providers":["email"]}', '{"name":"Prof. Arjun Nair"}',
     now(), now(), '', '')
  ON CONFLICT (id) DO NOTHING;

  -- --------------------------------------------------------
  -- 2b) Insert auth.identities (required for Supabase Auth)
  -- --------------------------------------------------------
  INSERT INTO auth.identities (
    id, user_id, identity_data, provider, provider_id, last_sign_in_at, created_at, updated_at
  )
  VALUES
    (gen_random_uuid(), mentor1_id,
     jsonb_build_object('sub', mentor1_id::text, 'email', 'ananya.sharma@university.edu'),
     'email', mentor1_id::text, now(), now(), now()),
    (gen_random_uuid(), mentor2_id,
     jsonb_build_object('sub', mentor2_id::text, 'email', 'rohan.mehta@university.edu'),
     'email', mentor2_id::text, now(), now(), now()),
    (gen_random_uuid(), mentor3_id,
     jsonb_build_object('sub', mentor3_id::text, 'email', 'priya.deshmukh@university.edu'),
     'email', mentor3_id::text, now(), now(), now()),
    (gen_random_uuid(), mentor4_id,
     jsonb_build_object('sub', mentor4_id::text, 'email', 'vikram.joshi@university.edu'),
     'email', mentor4_id::text, now(), now(), now()),
    (gen_random_uuid(), mentor5_id,
     jsonb_build_object('sub', mentor5_id::text, 'email', 'sneha.kulkarni@university.edu'),
     'email', mentor5_id::text, now(), now(), now()),
    (gen_random_uuid(), mentor6_id,
     jsonb_build_object('sub', mentor6_id::text, 'email', 'arjun.nair@university.edu'),
     'email', mentor6_id::text, now(), now(), now())
  ON CONFLICT DO NOTHING;

  -- --------------------------------------------------------
  -- 2c) Insert admins (mentor type)
  -- --------------------------------------------------------
  INSERT INTO public.admins (admin_id, name, email, admin_type, verified, created_at)
  VALUES
    (mentor1_id, 'Dr. Ananya Sharma',  'ananya.sharma@university.edu',  'mentor', true, now()),
    (mentor2_id, 'Prof. Rohan Mehta',  'rohan.mehta@university.edu',    'mentor', true, now()),
    (mentor3_id, 'Dr. Priya Deshmukh', 'priya.deshmukh@university.edu', 'mentor', true, now()),
    (mentor4_id, 'Mr. Vikram Joshi',   'vikram.joshi@university.edu',   'mentor', true, now()),
    (mentor5_id, 'Dr. Sneha Kulkarni', 'sneha.kulkarni@university.edu', 'mentor', true, now()),
    (mentor6_id, 'Prof. Arjun Nair',   'arjun.nair@university.edu',     'mentor', true, now())
  ON CONFLICT (admin_id) DO NOTHING;

  -- --------------------------------------------------------
  -- 2d) Insert mentor_profiles
  -- --------------------------------------------------------
  INSERT INTO public.mentor_profiles (
    admin_id, department, specialization, qualification,
    years_experience, about, achievements, image_url, created_at
  )
  VALUES
    -- Dr. Ananya Sharma — AI/ML Researcher
    (
      mentor1_id,
      'CSE_AI_ML',
      'Artificial Intelligence, Deep Learning, NLP, Computer Vision',
      'Ph.D. in AI/ML Research',
      15,
      'Dr. Ananya Sharma is a pioneering AI researcher with 15+ years of experience in machine learning and deep learning. She has published over 40 research papers in top-tier journals and has mentored 200+ students in their tech careers. Her work on neural network optimization has been cited over 3,000 times globally.',
      ARRAY['Best Paper Award — NeurIPS 2024', 'Google Research Scholar 2023', 'Patent holder — Adaptive Learning Systems', 'TEDx Speaker — Future of AI in Education'],
      'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&q=80',
      now()
    ),
    -- Prof. Rohan Mehta — Full-Stack Architect
    (
      mentor2_id,
      'CSE',
      'System Design, Cloud Architecture, React/Next.js, Node.js',
      'M.Tech in Computer Science',
      12,
      'Prof. Rohan Mehta is a full-stack wizard who transitioned from building scalable systems at Amazon to shaping the next generation of developers. He specializes in cloud-native architectures and has helped 50+ student teams ship production-grade products during hackathons.',
      ARRAY['Ex-Amazon SDE III', 'AWS Certified Solutions Architect — Professional', 'Built systems serving 10M+ users', 'HackMIT Grand Judge 2024'],
      'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=400&q=80',
      now()
    ),
    -- Dr. Priya Deshmukh — Cybersecurity Expert
    (
      mentor3_id,
      'CSE',
      'Cybersecurity, Ethical Hacking, Network Security, Cryptography',
      'Ph.D. in Cybersecurity',
      10,
      'Dr. Priya Deshmukh is a cybersecurity researcher and ethical hacking evangelist. She has worked with CERT-In and consulted for Fortune 500 companies on vulnerability assessments. Her workshops on penetration testing are legendary among students.',
      ARRAY['CERT-In Advisory Board Member', 'Discovered 12 CVEs in major systems', 'DEF CON Speaker 2023', 'Cyberguardian Award 2024'],
      'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=400&q=80',
      now()
    ),
    -- Mr. Vikram Joshi — Product Manager
    (
      mentor4_id,
      'IT',
      'Product Management, UX Strategy, Growth Hacking, Startup Ops',
      'MBA & B.Tech',
      9,
      'Vikram Joshi brings real-world product thinking to academia. As an ex-Google PM, he has shipped features used by billions. He now mentors students on building products people love — from ideation to launch. His "Zero to One" workshop series is a campus favorite.',
      ARRAY['Ex-Google Product Manager', 'Launched 3 products with 100M+ users', 'Y Combinator Visiting Mentor', 'Forbes 30 Under 30 — 2021'],
      'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&q=80',
      now()
    ),
    -- Dr. Sneha Kulkarni — Data Scientist
    (
      mentor5_id,
      'CSE_AI_ML',
      'Data Science, Statistical Modeling, Python/R, Big Data',
      'Ph.D. in Data Science',
      11,
      'Dr. Sneha Kulkarni is a data science powerhouse who has built predictive models for healthcare, finance, and e-commerce. She is passionate about making data science accessible and has created open-source curriculum used by 50+ universities.',
      ARRAY['Kaggle Grandmaster', 'Open-source contributor — 10K+ GitHub stars', 'Published 25+ research papers', 'Best Educator Award — University 2024'],
      'https://images.unsplash.com/photo-1594744803329-e58b31de8bf5?w=400&q=80',
      now()
    ),
    -- Prof. Arjun Nair — Robotics Engineer
    (
      mentor6_id,
      'ENTC',
      'Robotics, IoT, Embedded Systems, Control Theory',
      'Ph.D. in Mechanical & Robotics',
      8,
      'Prof. Arjun Nair blends mechanical engineering with cutting-edge robotics. He led the university RoboWars team to 3 national championships and now mentors students building autonomous systems. His lab has produced 5 patents in the last 2 years.',
      ARRAY['3× National RoboWars Champion', '5 patents in autonomous systems', 'DRDO Research Collaboration', 'Best Innovation Award — TechFest 2024'],
      'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=400&q=80',
      now()
    )
  ON CONFLICT (admin_id) DO NOTHING;

END $$;

-- ============================================================
-- End of mentor data migration
-- ============================================================
