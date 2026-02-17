-- ============================================================
-- UniBuzz: Clubs Schema Updates + 18 Real Club Data
-- Run this AFTER initial_schema, sample_data, and mentor_data
-- ============================================================

-- ============================================================
-- STEP 1: Schema Alterations for clubs table
-- ============================================================

-- Add logo_url column for club images
ALTER TABLE public.clubs
  ADD COLUMN IF NOT EXISTS logo_url text;

-- Add achievements column
ALTER TABLE public.clubs
  ADD COLUMN IF NOT EXISTS achievements text[];

-- Add member_count for display
ALTER TABLE public.clubs
  ADD COLUMN IF NOT EXISTS member_count int DEFAULT 0;

-- ============================================================
-- STEP 2: Remove old sample clubs & insert real 18 clubs
-- ============================================================

-- Clear out generic sample clubs from previous migration
DELETE FROM public.clubs
WHERE club_id IN (
  '1a2b3c4d-0001-0000-0000-000000000001',
  '1a2b3c4d-0002-0000-0000-000000000002',
  '1a2b3c4d-0003-0000-0000-000000000003',
  '1a2b3c4d-0004-0000-0000-000000000004',
  '1a2b3c4d-0005-0000-0000-000000000005',
  '1a2b3c4d-0006-0000-0000-000000000006',
  '1a2b3c4d-0007-0000-0000-000000000007',
  '1a2b3c4d-0008-0000-0000-000000000008',
  '1a2b3c4d-0009-0000-0000-000000000009',
  '1a2b3c4d-0010-0000-0000-000000000010',
  '1a2b3c4d-0011-0000-0000-000000000011',
  '1a2b3c4d-0012-0000-0000-000000000012',
  '1a2b3c4d-0013-0000-0000-000000000013',
  '1a2b3c4d-0014-0000-0000-000000000014',
  '1a2b3c4d-0015-0000-0000-000000000015',
  '1a2b3c4d-0016-0000-0000-000000000016',
  '1a2b3c4d-0017-0000-0000-000000000017',
  '1a2b3c4d-0018-0000-0000-000000000018'
);

-- Insert the 18 real clubs
INSERT INTO public.clubs (
  club_id, name, department, about_club, achievements,
  logo_url, member_count, approved_by_mentor, created_at
)
VALUES
  -- 1. AiMSA (AI & ML Student Association)
  (
    'c1000000-0000-0000-0000-000000000001',
    'AiMSA',
    'CSE_AI_ML',
    'The AI & ML Student Association — where neural networks meet campus culture. AiMSA drives AI research workshops, ML competitions, and cutting-edge seminars to prepare students for the future of tech.',
    ARRAY['Best AI Club Award — TechFest 2025', 'Published 12 research papers', 'Winners — National ML Hackathon', 'Organized India''s first campus GenAI Summit'],
    'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=400&q=80',
    145, true, now()
  ),
  -- 2. ACM Student Chapter
  (
    'c1000000-0000-0000-0000-000000000002',
    'ACM Student Chapter',
    'CSE',
    'The Association for Computing Machinery student chapter — the OG of computer science clubs. ACM hosts competitive programming contests, DSA boot camps, coding marathons, and connects students with industry leaders.',
    ARRAY['ACM ICPC Regionalists — 3 consecutive years', 'Best Student Chapter Award 2024', '500+ problems solved collectively on Codeforces', 'Hosted Inter-College Code Wars'],
    'https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=400&q=80',
    220, true, now()
  ),
  -- 3. CESA (Computer Engineering Student Association)
  (
    'c1000000-0000-0000-0000-000000000003',
    'CESA',
    'CSE',
    'The Computer Engineering Student Association is the backbone of CS culture on campus. CESA organizes the annual tech fest, workshops on system design, and bridges the gap between academia and industry.',
    ARRAY['Organized TechNova Fest — 5000+ footfall', 'Industry tie-ups with Microsoft & Google', 'Best Department Association 2025', 'Launched campus coding leaderboard'],
    'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?w=400&q=80',
    310, true, now()
  ),
  -- 4. CRESA (Computer Regional Engineering Student Association)
  (
    'c1000000-0000-0000-0000-000000000004',
    'CRESA',
    'CSE_REGIONAL',
    'CRESA represents the regional language division of computer engineering students. Focused on inclusive tech education, bridging language barriers, and making coding accessible to everyone.',
    ARRAY['Marathi Coding Workshop — 200+ attendees', 'Regional Tech Fest organizer', 'Built campus multilingual chatbot', 'Community outreach to 15 schools'],
    'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=400&q=80',
    165, true, now()
  ),
  -- 5. ITSA (IT Student Association)
  (
    'c1000000-0000-0000-0000-000000000005',
    'ITSA',
    'IT',
    'ITSA is where IT students unite to learn, build, and ship. From web development bootcamps to cloud computing workshops, ITSA keeps students ahead of the curve.',
    ARRAY['AWS Cloud Day organizer', 'Won SIH 2025 — Smart India Hackathon', 'Open-source contributions — 50+ PRs merged', 'Best Technical Event — InfoConnect'],
    'https://images.unsplash.com/photo-1519389950473-47ba0277781c?w=400&q=80',
    195, true, now()
  ),
  -- 6. ETSA (Electronics & Telecom Student Association)
  (
    'c1000000-0000-0000-0000-000000000006',
    'ETSA',
    'ENTC',
    'ETSA brings electronics and telecommunications to life through IoT projects, embedded systems workshops, circuit design competitions, and ham radio sessions.',
    ARRAY['National Robotics Championship — Runners Up', 'IoT Smart Campus Project', 'DRDO Collaboration — Signal Processing', '10 Patents filed by members'],
    'https://images.unsplash.com/photo-1518770660439-4636190af475?w=400&q=80',
    180, true, now()
  ),
  -- 7. MLSC (Microsoft Learn Student Chapter)
  (
    'c1000000-0000-0000-0000-000000000007',
    'MLSC',
    'CSE_AI_ML',
    'Microsoft Learn Student Chapter — empowering students with Azure, .NET, and the Microsoft ecosystem. MLSC runs expert sessions, hackathons with Microsoft mentors, and certification drives.',
    ARRAY['Microsoft Imagine Cup Finalists 2025', '200+ Azure certifications driven', 'Hosted Azure AI Bootcamp — 400 attendees', 'Best MLSC Chapter — Western Region'],
    'https://images.unsplash.com/photo-1633419461186-7d40a38105ec?w=400&q=80',
    170, true, now()
  ),
  -- 8. GDGC (Google Developer Groups on Campus)
  (
    'c1000000-0000-0000-0000-000000000008',
    'GDGC',
    'CSE',
    'Google Developer Groups on Campus — the official Google student community. Flutter, Firebase, TensorFlow, Android — GDGC covers it all with study jams, codelabs, and hackathons.',
    ARRAY['Google Solution Challenge Finalists', 'Organized DevFest — 1000+ participants', '100+ Google Cloud certifications', 'Flutter Forward Extended — Host Campus'],
    'https://images.unsplash.com/photo-1573164713714-d95e436ab8d6?w=400&q=80',
    250, true, now()
  ),
  -- 9. INNS (International Neural Network Society — Student Chapter)
  (
    'c1000000-0000-0000-0000-000000000009',
    'INNS',
    'CSE_AI_ML',
    'The International Neural Network Society student chapter is for deep learning enthusiasts. INNS organizes neural network workshops, paper reading groups, and AI research symposiums.',
    ARRAY['Published at IEEE Neural Networks Conference', 'Built campus face recognition system', 'Deep Learning Summer School — 3 editions', 'Research collaboration with IIT Bombay'],
    'https://images.unsplash.com/photo-1620712943543-bcc4688e7485?w=400&q=80',
    90, true, now()
  ),
  -- 10. AAAI (Association for Advancement of AI — Student Chapter)
  (
    'c1000000-0000-0000-0000-000000000010',
    'AAAI',
    'CSE_AI_ML',
    'AAAI Student Chapter explores the cutting edge of artificial intelligence — from reinforcement learning to AI ethics. Research papers, guest lectures from global AI leaders, and project showcases.',
    ARRAY['AAAI Conference Paper Accepted', 'AI Ethics Debate — National level', 'Built AI-powered campus assistant', 'Organized AI For Good Hackathon'],
    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=400&q=80',
    85, true, now()
  ),
  -- 11. IEEE Student Chapter
  (
    'c1000000-0000-0000-0000-000000000011',
    'IEEE Student Chapter',
    'ENTC',
    'The world''s largest technical professional organization''s student branch. IEEE hosts research symposiums, paper presentations, industrial visits, and connects students to a global tech network.',
    ARRAY['IEEE Xtreme — Top 100 India', 'Best IEEE Student Branch — Maharashtra', '25+ research papers presented', 'Organized IEEE CONECCT regional conference'],
    'https://images.unsplash.com/photo-1581092918056-0c4c3acd3789?w=400&q=80',
    200, true, now()
  ),
  -- 12. Art Circle
  (
    'c1000000-0000-0000-0000-000000000012',
    'Art Circle',
    'IT',
    'Where creativity meets campus vibes. Art Circle organizes painting workshops, digital art contests, graffiti walls, sketching marathons, and everything that lets your creative side shine.',
    ARRAY['Campus Mural Project — 200 sq ft', 'Inter-College Art Fest Champions', 'Digital Art Exhibition — 50+ artworks', 'Collaborated with National Gallery of Art'],
    'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=400&q=80',
    120, true, now()
  ),
  -- 13. Team Maverick India
  (
    'c1000000-0000-0000-0000-000000000013',
    'Team Maverick India',
    'MECH',
    'Team Maverick India — the engineering team that designs, builds, and races vehicles. From SAE BAJA to go-karts, this team pushes mechanical engineering to its limits.',
    ARRAY['SAE BAJA India — Top 15', 'Designed & built 3 off-road vehicles', 'Best Engineering Design Award', 'Sponsored by Tata Motors & Mahindra'],
    'https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=400&q=80',
    55, true, now()
  ),
  -- 14. Team Automatons
  (
    'c1000000-0000-0000-0000-000000000014',
    'Team Automatons',
    'ENTC',
    'Team Automatons builds autonomous robots that think, navigate, and compete. From RoboWars to maze solvers, this team lives and breathes robotics.',
    ARRAY['National RoboWars Champions 2024', 'Built autonomous delivery bot', 'Techfest IIT Bombay Finalists', '5 patents in autonomous systems'],
    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=400&q=80',
    65, true, now()
  ),
  -- 15. Team Kratos
  (
    'c1000000-0000-0000-0000-000000000015',
    'Team Kratos',
    'MECH',
    'Team Kratos — the heavy-metal warriors of campus. Building combat robots and competing in national-level robot fighting championships. Destruction meets engineering precision.',
    ARRAY['RoboWars National Finalist', 'Built 30kg combat robot', 'Techno-Cultural Fest showcase winner', 'Featured in Engineering Today magazine'],
    'https://images.unsplash.com/photo-1561557944-6e7860d1a7eb?w=400&q=80',
    45, true, now()
  ),
  -- 16. Team Red Baron
  (
    'c1000000-0000-0000-0000-000000000016',
    'Team Red Baron',
    'MECH',
    'Aero-modelling and drone racing crew. Team Red Baron designs fixed-wing aircraft, multicopters, and competes in national aeromodelling competitions.',
    ARRAY['SAE Aero Design — International', 'Built solar-powered UAV', 'Drone Racing Champions — TechFest', 'Collaboration with ISRO outreach'],
    'https://images.unsplash.com/photo-1473968512647-3e447244af8f?w=400&q=80',
    40, true, now()
  ),
  -- 17. Solarium
  (
    'c1000000-0000-0000-0000-000000000017',
    'Solarium',
    'IT',
    'Solarium is the creative arts and culture club that brings the campus alive. Music, dance, drama, film-making — if it''s creative, Solarium owns it.',
    ARRAY['Inter-College Cultural Fest Champions', 'Produced 5 short films', 'Annual Solarium Night — 2000+ attendance', 'Street Play Gold — National Youth Festival'],
    'https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?w=400&q=80',
    175, true, now()
  ),
  -- 18. Team Ambush
  (
    'c1000000-0000-0000-0000-000000000018',
    'Team Ambush',
    'CSE',
    'Team Ambush dominates the esports and gaming arena. BGMI, Valorant, FIFA, CS2 — if it''s competitive gaming, Team Ambush is on the leaderboard.',
    ARRAY['BGMI Campus Championship Winners', 'Valorant Regionals — Top 5', 'Organized LAN Party — 300 gamers', 'Official esports partner — Red Bull Campus'],
    'https://images.unsplash.com/photo-1542751371-adc38448a05e?w=400&q=80',
    130, true, now()
  )
ON CONFLICT (club_id) DO NOTHING;

-- ============================================================
-- End of clubs data migration
-- ============================================================
