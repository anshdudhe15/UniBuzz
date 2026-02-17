-- ================================
-- UniBuzz: Complete Supabase SQL (Fresh Project)
-- Schema + enums + triggers + indexes + RLS policies
-- Paste this entire file into Supabase SQL Editor and run
-- ================================

-- ================================================================
-- 0) Required extensions
-- ================================================================
create extension if not exists "uuid-ossp";

-- ================================================================
-- 1) ENUMS (idempotent — skip if already exists)
-- ================================================================
do $$ begin
  create type public.department_enum as enum (
    'CSE','CSE_AI_ML','ENTC','MECH','CIVIL','IT','CSE_REGIONAL'
  );
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.admin_type_enum as enum (
    'organizer','mentor','sponsor'
  );
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.event_type_enum as enum (
    'technical','cultural','sports','gaming','workshop','musical','dance','art','fest','session'
  );
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.mode_enum as enum ('online','offline');
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.sponsorship_type_enum as enum (
    'monetary','beverage','coupons','in_kind','media'
  );
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.participate_status_enum as enum (
    'attended','upcoming','missed'
  );
exception when duplicate_object then null;
end $$;

-- ================================================================
-- 2) TABLES — created in dependency order
-- ================================================================

-- ---------------------------------------------------------------
-- 2a) users (student profiles — APP side)
-- ---------------------------------------------------------------
create table if not exists public.users (
  user_id    uuid        not null primary key references auth.users(id) on delete cascade,
  name       text,
  prn        text        unique,
  phone_no   text,
  college_email   text,
  personal_email  text,
  dob        date,
  department department_enum,
  division   text,
  current_semester int check (current_semester >= 1 and current_semester <= 12),
  passout_year     int,
  interests  text[]      default array[]::text[],
  current_year text,                              -- auto-generated: FY / SY / TY / Final
  gender     text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- ---------------------------------------------------------------
-- 2b) admins (WEBSITE side)
-- ---------------------------------------------------------------
create table if not exists public.admins (
  admin_id     uuid            not null primary key references auth.users(id) on delete cascade,
  name         text,
  prn          text,
  email        text,
  college_email text,
  admin_type   admin_type_enum not null,
  phone_no     text,
  gender       text,
  verified     boolean         default false,
  created_at   timestamptz     default now(),
  updated_at   timestamptz     default now()
);

-- ---------------------------------------------------------------
-- 2c) clubs & club_members
-- ---------------------------------------------------------------
create table if not exists public.clubs (
  club_id          uuid        primary key default uuid_generate_v4(),
  name             text        not null,
  host_admin_id    uuid        references public.admins(admin_id) on delete set null,
  department       department_enum,
  pass_code        text,
  mentor_id        uuid        references public.admins(admin_id) on delete set null,
  about_club       text,
  approved_by_mentor boolean   default false,
  created_at       timestamptz default now()
);

create table if not exists public.club_members (
  club_id   uuid not null references public.clubs(club_id)   on delete cascade,
  admin_id  uuid not null references public.admins(admin_id) on delete cascade,
  role      text,
  joined_at timestamptz default now(),
  primary key (club_id, admin_id)
);

-- ---------------------------------------------------------------
-- 2d) events (core link between app & website)
-- ---------------------------------------------------------------
create table if not exists public.events (
  event_id         uuid          primary key default uuid_generate_v4(),
  club_id          uuid          references public.clubs(club_id)   on delete set null,
  name             text          not null,
  created_by_admin uuid          references public.admins(admin_id) on delete set null,
  rounds_count     int           default 1,
  rounds_json      jsonb,        -- [{round: 1, start: …, end: …}, …]
  description      text,
  event_type       event_type_enum,
  poster_url       text,
  is_paid          boolean       default false,
  fee_amount       numeric(10,2) default 0,
  min_members      int           default 1,
  max_members      int           default 1,
  event_place      text,
  mode             mode_enum     default 'offline',
  participants_count int         default 0,
  created_at       timestamptz   default now(),
  updated_at       timestamptz   default now(),

  constraint chk_members_minmax check (max_members >= min_members)
);

-- ---------------------------------------------------------------
-- 2e) participate (user ↔ event status)
-- ---------------------------------------------------------------
create table if not exists public.participate (
  participate_id uuid primary key default uuid_generate_v4(),
  user_id        uuid not null references public.users(user_id)   on delete cascade,
  event_id       uuid not null references public.events(event_id) on delete cascade,
  event_name     text not null,
  status         participate_status_enum not null default 'upcoming',
  achieved       boolean default false,
  registered_at  timestamptz default now(),
  created_at     timestamptz default now(),
  updated_at     timestamptz default now(),
  unique (user_id, event_id)
);

-- ---------------------------------------------------------------
-- 2f) certificates
-- ---------------------------------------------------------------
create table if not exists public.certificates (
  certificate_id uuid primary key default uuid_generate_v4(),
  user_id        uuid not null references public.users(user_id)   on delete cascade,
  event_id       uuid not null references public.events(event_id) on delete cascade,
  event_name     text,
  issued_at      timestamptz default now()
);

-- ---------------------------------------------------------------
-- 2g) teams & team_members
-- ---------------------------------------------------------------
create table if not exists public.teams (
  team_id    uuid        primary key default uuid_generate_v4(),
  team_name  text        not null,
  mentor_id  uuid        references public.admins(admin_id) on delete set null,
  created_by uuid        references public.users(user_id)   on delete set null,
  created_at timestamptz default now()
);

create table if not exists public.team_members (
  team_id   uuid not null references public.teams(team_id) on delete cascade,
  user_id   uuid not null references public.users(user_id) on delete cascade,
  role      text,
  joined_at timestamptz default now(),
  primary key (team_id, user_id)
);

-- ---------------------------------------------------------------
-- 2h) event_registrations (unique user per event)
-- ---------------------------------------------------------------
create table if not exists public.event_registrations (
  registration_id uuid primary key default uuid_generate_v4(),
  event_id        uuid not null references public.events(event_id) on delete cascade,
  user_id         uuid not null references public.users(user_id)   on delete cascade,
  registered_at   timestamptz default now(),
  created_at      timestamptz default now(),
  updated_at      timestamptz default now(),
  unique (event_id, user_id)
);

-- ---------------------------------------------------------------
-- 2i) admin extension tables
-- ---------------------------------------------------------------
create table if not exists public.organizer_profiles (
  admin_id     uuid primary key references public.admins(admin_id) on delete cascade,
  club_id      uuid references public.clubs(club_id) on delete set null,
  department   department_enum,
  role_in_club text,
  team         text,
  pass_code    text,
  approved     boolean default false
);

create table if not exists public.mentor_profiles (
  admin_id         uuid primary key references public.admins(admin_id) on delete cascade,
  department       department_enum,
  specialization   text,
  qualification    text,
  years_experience int,
  about            text,
  achievements     text
);

create table if not exists public.sponsor_profiles (
  admin_id      uuid primary key references public.admins(admin_id) on delete cascade,
  company_name  text,
  sponsor_code  text unique not null,
  about_company text,
  website_link  text
);

-- ---------------------------------------------------------------
-- 2j) mentoring (mentees)
-- ---------------------------------------------------------------
create table if not exists public.mentees (
  mentee_id    uuid primary key default uuid_generate_v4(),
  mentor_id    uuid not null references public.admins(admin_id) on delete cascade,
  entity_type  text not null check (entity_type in ('user', 'club')),
  entity_id    uuid not null,
  team_id      uuid references public.teams(team_id) on delete set null,
  accepted     boolean default false,
  requested_at timestamptz default now()
);

-- ---------------------------------------------------------------
-- 2k) sponsorships
-- ---------------------------------------------------------------
create table if not exists public.sponsorships (
  sponsorship_id    uuid primary key default uuid_generate_v4(),
  club_id           uuid references public.clubs(club_id)   on delete cascade,
  sponsor_admin_id  uuid references public.admins(admin_id) on delete cascade,
  sponsorship_type  sponsorship_type_enum,
  accepted          boolean default false,
  about_sponsorship text,
  created_at        timestamptz default now()
);

-- ---------------------------------------------------------------
-- 2l) attendance system
-- ---------------------------------------------------------------
create table if not exists public.attendance_events (
  attendance_id   uuid primary key default uuid_generate_v4(),
  club_id         uuid references public.clubs(club_id)   on delete set null,
  event_id        uuid references public.events(event_id) on delete cascade,
  attendance_date date not null,
  attendance_time time,
  created_at      timestamptz default now()
);

create table if not exists public.attendance_records (
  attendance_record_id uuid primary key default uuid_generate_v4(),
  attendance_id        uuid not null references public.attendance_events(attendance_id) on delete cascade,
  user_id              uuid references public.users(user_id) on delete set null,
  prn                  text,
  email                text,
  department           department_enum,
  division             text,
  attended             boolean default false,
  marked_at            timestamptz default now()
);

-- ================================================================
-- 3) TRIGGERS & FUNCTIONS
-- ================================================================

-- 3a) Auto-calculate current_year from semester ------------------
create or replace function public.set_current_year()
returns trigger as $$
declare
  sem int;
  cy  text;
begin
  sem := coalesce(new.current_semester, 0);
  if    sem >= 1 and sem <= 2 then cy := 'FY';
  elsif sem >= 3 and sem <= 4 then cy := 'SY';
  elsif sem >= 5 and sem <= 6 then cy := 'TY';
  elsif sem >= 7              then cy := 'Final';
  else  cy := null;
  end if;
  new.current_year := cy;
  new.updated_at   := now();
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists trg_set_current_year on public.users;
create trigger trg_set_current_year
  before insert or update on public.users
  for each row execute procedure public.set_current_year();

-- 3b) Validate mentee entity_id references a real user or club --
create or replace function public.validate_mentee_entity()
returns trigger as $$
begin
  if new.entity_type = 'user' then
    if not exists (select 1 from public.users u where u.user_id = new.entity_id) then
      raise exception 'entity_id does not reference a valid user';
    end if;
  elsif new.entity_type = 'club' then
    if not exists (select 1 from public.clubs c where c.club_id = new.entity_id) then
      raise exception 'entity_id does not reference a valid club';
    end if;
  else
    raise exception 'invalid entity_type: %', new.entity_type;
  end if;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists trg_validate_mentee_entity on public.mentees;
create trigger trg_validate_mentee_entity
  before insert or update on public.mentees
  for each row execute procedure public.validate_mentee_entity();

-- 3c) Increment / decrement participants_count on events ---------
create or replace function public.increment_event_participants()
returns trigger as $$
begin
  update public.events
     set participants_count = participants_count + 1,
         updated_at = now()
   where event_id = new.event_id;
  return new;
end;
$$ language plpgsql security definer;

create or replace function public.decrement_event_participants()
returns trigger as $$
begin
  update public.events
     set participants_count = greatest(participants_count - 1, 0),
         updated_at = now()
   where event_id = old.event_id;
  return old;
end;
$$ language plpgsql security definer;

drop trigger if exists trg_inc_participants on public.event_registrations;
create trigger trg_inc_participants
  after insert on public.event_registrations
  for each row execute procedure public.increment_event_participants();

drop trigger if exists trg_dec_participants on public.event_registrations;
create trigger trg_dec_participants
  after delete on public.event_registrations
  for each row execute procedure public.decrement_event_participants();

-- 3d) Auto-create participate row on registration ----------------
create or replace function public.create_participate_on_registration()
returns trigger as $$
begin
  if not exists (
    select 1 from public.participate p
     where p.user_id = new.user_id and p.event_id = new.event_id
  ) then
    insert into public.participate (user_id, event_id, event_name, status, registered_at)
    values (
      new.user_id,
      new.event_id,
      (select e.name from public.events e where e.event_id = new.event_id),
      'upcoming',
      now()
    );
  end if;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists trg_create_participate on public.event_registrations;
create trigger trg_create_participate
  after insert on public.event_registrations
  for each row execute procedure public.create_participate_on_registration();

-- 3e) Check event capacity before registration -------------------
create or replace function public.check_event_capacity()
returns trigger as $$
declare
  current_count int;
  max_allowed   int;
begin
  select participants_count, max_members
    into current_count, max_allowed
    from public.events
   where event_id = new.event_id;

  if max_allowed is not null and max_allowed > 0 then
    if current_count >= max_allowed then
      raise exception 'Event capacity reached (% / %)', current_count, max_allowed;
    end if;
  end if;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists trg_check_event_capacity on public.event_registrations;
create trigger trg_check_event_capacity
  before insert on public.event_registrations
  for each row execute procedure public.check_event_capacity();

-- 3f) Auth trigger — create minimal user profile on signup -------
create or replace function public.handle_auth_user_created()
returns trigger as $$
begin
  insert into public.users (user_id, phone_no, college_email, personal_email, created_at)
  values (new.id, new.phone, new.email, null, now())
  on conflict (user_id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_auth_user_created();

-- ================================================================
-- 4) INDEXES
-- ================================================================
create index if not exists idx_users_prn               on public.users(prn);
create index if not exists idx_users_college_email     on public.users(college_email);
create index if not exists idx_events_type             on public.events(event_type);
create index if not exists idx_events_club             on public.events(club_id);
create index if not exists idx_event_reg_user          on public.event_registrations(user_id);
create index if not exists idx_event_reg_created_at    on public.event_registrations(created_at desc);
create index if not exists idx_participate_user        on public.participate(user_id);
create index if not exists idx_participate_event       on public.participate(event_id);
create index if not exists idx_participate_created_at  on public.participate(created_at desc);
create index if not exists idx_attendance_event        on public.attendance_events(event_id);
create index if not exists idx_attendance_records_user on public.attendance_records(user_id);
create index if not exists idx_clubs_mentor            on public.clubs(mentor_id);
create index if not exists idx_teams_mentor            on public.teams(mentor_id);
create index if not exists idx_mentees_mentor          on public.mentees(mentor_id);
create index if not exists idx_sponsorships_club       on public.sponsorships(club_id);

-- ================================================================
-- 5) ROW LEVEL SECURITY — enable on all tables
-- ================================================================
alter table public.users               enable row level security;
alter table public.participate         enable row level security;
alter table public.certificates        enable row level security;
alter table public.teams               enable row level security;
alter table public.team_members        enable row level security;
alter table public.admins              enable row level security;
alter table public.events              enable row level security;
alter table public.event_registrations enable row level security;
alter table public.clubs               enable row level security;
alter table public.club_members        enable row level security;
alter table public.attendance_events   enable row level security;
alter table public.attendance_records  enable row level security;
alter table public.sponsorships        enable row level security;
alter table public.mentees             enable row level security;
alter table public.organizer_profiles  enable row level security;
alter table public.mentor_profiles     enable row level security;
alter table public.sponsor_profiles    enable row level security;

-- ================================================================
-- 5a) Helper: is_admin() check
-- ================================================================
create or replace function public.is_admin(p_admin_type text default null)
returns boolean as $$
begin
  if auth.uid() is null then return false; end if;
  if p_admin_type is null then
    return exists (
      select 1 from public.admins a
       where a.admin_id = auth.uid() and a.verified = true
    );
  else
    return exists (
      select 1 from public.admins a
       where a.admin_id  = auth.uid()
         and a.admin_type = p_admin_type::admin_type_enum
         and a.verified   = true
    );
  end if;
end;
$$ language plpgsql stable security definer;

-- ================================================================
-- 5b) RLS Policies
-- ================================================================

-- USERS -------
drop policy if exists "users_select_own"          on public.users;
drop policy if exists "users_update_own"          on public.users;
drop policy if exists "users_insert_authenticated" on public.users;
drop policy if exists "users_insert_service"       on public.users;
create policy "users_select_own"          on public.users for select using (auth.uid() = user_id or public.is_admin());
create policy "users_update_own"          on public.users for update using (auth.uid() = user_id);
create policy "users_insert_authenticated" on public.users for insert with check (auth.uid() = user_id);
create policy "users_insert_service"       on public.users for insert with check (auth.uid() IS NULL);

-- PARTICIPATE -------
drop policy if exists "participate_select"      on public.participate;
drop policy if exists "participate_insert_self" on public.participate;
drop policy if exists "participate_update_self" on public.participate;
create policy "participate_select"      on public.participate for select using (auth.uid() = user_id or public.is_admin());
create policy "participate_insert_self" on public.participate for insert with check (auth.uid() = user_id);
create policy "participate_update_self" on public.participate for update using  (auth.uid() = user_id or public.is_admin());

-- CERTIFICATES -------
drop policy if exists "certificates_select"       on public.certificates;
drop policy if exists "certificates_insert_admin" on public.certificates;
create policy "certificates_select"       on public.certificates for select using (auth.uid() = user_id or public.is_admin());
create policy "certificates_insert_admin" on public.certificates for insert with check (public.is_admin());

-- TEAMS -------
drop policy if exists "teams_select"      on public.teams;
drop policy if exists "teams_insert_user" on public.teams;
create policy "teams_select"      on public.teams for select using (public.is_admin() or auth.uid() = created_by);
create policy "teams_insert_user" on public.teams for insert with check (auth.uid() = created_by);

-- TEAM_MEMBERS -------
drop policy if exists "team_members_manage" on public.team_members;
create policy "team_members_manage" on public.team_members for all using (
  public.is_admin()
  or auth.uid() in (select t.created_by from public.teams t where t.team_id = team_members.team_id)
);

-- ADMINS -------
drop policy if exists "admins_select"      on public.admins;
drop policy if exists "admins_insert_self" on public.admins;
drop policy if exists "admins_update_self" on public.admins;
create policy "admins_select"      on public.admins for select using (public.is_admin());
create policy "admins_insert_self" on public.admins for insert with check (auth.uid() = admin_id);
create policy "admins_update_self" on public.admins for update using  (auth.uid() = admin_id);

-- EVENTS -------
drop policy if exists "events_select_public"  on public.events;
drop policy if exists "events_manage_admins"  on public.events;
create policy "events_select_public"  on public.events for select using (true);
create policy "events_manage_admins"  on public.events for all   using (public.is_admin('organizer'));

-- EVENT_REGISTRATIONS -------
drop policy if exists "event_reg_select"      on public.event_registrations;
drop policy if exists "event_reg_insert_self" on public.event_registrations;
create policy "event_reg_select"      on public.event_registrations for select using (auth.uid() = user_id or public.is_admin());
create policy "event_reg_insert_self" on public.event_registrations for insert with check (auth.uid() = user_id);

-- CLUBS -------
drop policy if exists "clubs_select"        on public.clubs;
drop policy if exists "club_members_manage" on public.club_members;
create policy "clubs_select"        on public.clubs for select using (true);
create policy "club_members_manage" on public.club_members for all using (public.is_admin());

-- ATTENDANCE -------
drop policy if exists "attendance_events_manage"  on public.attendance_events;
drop policy if exists "attendance_records_select" on public.attendance_records;
create policy "attendance_events_manage"  on public.attendance_events  for all    using (public.is_admin('organizer') or public.is_admin('mentor'));
create policy "attendance_records_select" on public.attendance_records for select using (auth.uid() = user_id or public.is_admin());

-- SPONSORSHIPS -------
drop policy if exists "sponsorships_manage" on public.sponsorships;
create policy "sponsorships_manage" on public.sponsorships for all using (public.is_admin('organizer') or public.is_admin('sponsor'));

-- MENTEES -------
drop policy if exists "mentees_manage" on public.mentees;
create policy "mentees_manage" on public.mentees for all using (public.is_admin('mentor') or public.is_admin('organizer'));

-- ORGANIZER / MENTOR / SPONSOR PROFILES -------
drop policy if exists "organizer_profiles_manage" on public.organizer_profiles;
drop policy if exists "mentor_profiles_manage"    on public.mentor_profiles;
drop policy if exists "sponsor_profiles_manage"   on public.sponsor_profiles;
create policy "organizer_profiles_manage" on public.organizer_profiles for all using (auth.uid() = admin_id or public.is_admin());
create policy "mentor_profiles_manage"    on public.mentor_profiles    for all using (auth.uid() = admin_id or public.is_admin());
create policy "sponsor_profiles_manage"   on public.sponsor_profiles   for all using (auth.uid() = admin_id or public.is_admin());

-- ================================================================
-- 6) CONVENIENCE VIEW
-- ================================================================
create or replace view public.v_events_summary as
select
  e.*,
  e.participants_count as registered_count,
  (e.max_members is null or e.participants_count < e.max_members) as seats_available
from public.events e;

-- ================================================================
-- End of UniBuzz SQL schema
-- ================================================================
