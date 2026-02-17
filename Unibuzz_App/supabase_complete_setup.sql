-- =====================================================================
-- UniBuzz: COMPLETE Supabase SQL Setup
-- Password-based auth, event-driven data flow
-- Run this ENTIRE file in Supabase SQL Editor (fresh project)
-- =====================================================================

-- ================================================================
-- 0) DROP everything for a clean slate (safe for fresh projects)
-- ================================================================
drop view   if exists public.v_events_summary cascade;
drop table  if exists public.attendance_records cascade;
drop table  if exists public.attendance_events cascade;
drop table  if exists public.sponsorships cascade;
drop table  if exists public.mentees cascade;
drop table  if exists public.sponsor_profiles cascade;
drop table  if exists public.mentor_profiles cascade;
drop table  if exists public.organizer_profiles cascade;
drop table  if exists public.certificates cascade;
drop table  if exists public.team_members cascade;
drop table  if exists public.teams cascade;
drop table  if exists public.event_registrations cascade;
drop table  if exists public.participate cascade;
drop table  if exists public.events cascade;
drop table  if exists public.club_members cascade;
drop table  if exists public.clubs cascade;
drop table  if exists public.notifications cascade;
drop table  if exists public.admins cascade;
drop table  if exists public.users cascade;

drop type if exists public.department_enum cascade;
drop type if exists public.admin_type_enum cascade;
drop type if exists public.event_type_enum cascade;
drop type if exists public.mode_enum cascade;
drop type if exists public.sponsorship_type_enum cascade;
drop type if exists public.participate_status_enum cascade;
drop type if exists public.notification_type_enum cascade;

-- ================================================================
-- 0.5) Required extensions
-- ================================================================
create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- ================================================================
-- 1) ENUMS
-- ================================================================
create type public.department_enum as enum (
  'CSE', 'CSE_AI_ML', 'ENTC', 'MECH', 'CIVIL', 'IT', 'CSE_REGIONAL'
);

create type public.admin_type_enum as enum (
  'organizer', 'mentor', 'sponsor'
);

create type public.event_type_enum as enum (
  'technical', 'cultural', 'sports', 'gaming', 'workshop',
  'musical', 'dance', 'art', 'fest', 'session'
);

create type public.mode_enum as enum ('online', 'offline');

create type public.sponsorship_type_enum as enum (
  'monetary', 'beverage', 'coupons', 'in_kind', 'media'
);

create type public.participate_status_enum as enum (
  'attended', 'upcoming', 'missed'
);

create type public.notification_type_enum as enum (
  'new_event', 'ending_soon', 'reminder', 'registration', 'attendance', 'certificate'
);

-- ================================================================
-- 2) TABLES
-- ================================================================

-- 2a) users (student profiles — APP side)
create table public.users (
  user_id          uuid        not null primary key references auth.users(id) on delete cascade,
  name             text        not null,
  prn              text        unique,
  phone_no         text,
  college_email    text        unique,
  personal_email   text,
  dob              date,
  department       department_enum,
  division         text,
  current_semester int         check (current_semester >= 1 and current_semester <= 12),
  passout_year     int,
  interests        text[]      default array[]::text[],
  current_year     text,
  gender           text,
  avatar_url       text,
  is_active        boolean     default true,
  created_at       timestamptz default now(),
  updated_at       timestamptz default now()
);

-- 2b) admins (WEBSITE side — organizers, mentors, sponsors)
create table public.admins (
  admin_id      uuid            not null primary key references auth.users(id) on delete cascade,
  name          text            not null,
  prn           text,
  email         text            not null,
  college_email text,
  admin_type    admin_type_enum not null,
  phone_no      text,
  gender        text,
  verified      boolean         default true,
  created_at    timestamptz     default now(),
  updated_at    timestamptz     default now()
);

-- 2c) clubs
create table public.clubs (
  club_id            uuid        primary key default uuid_generate_v4(),
  name               text        not null,
  host_admin_id      uuid        references public.admins(admin_id) on delete set null,
  department         department_enum,
  pass_code          text,
  mentor_id          uuid        references public.admins(admin_id) on delete set null,
  about_club         text,
  logo_url           text,
  approved_by_mentor boolean     default false,
  member_count       int         default 0,
  created_at         timestamptz default now()
);

create table public.club_members (
  club_id   uuid not null references public.clubs(club_id)   on delete cascade,
  admin_id  uuid not null references public.admins(admin_id) on delete cascade,
  role      text default 'member',
  joined_at timestamptz default now(),
  primary key (club_id, admin_id)
);

-- 2d) events
create table public.events (
  event_id           uuid          primary key default uuid_generate_v4(),
  club_id            uuid          references public.clubs(club_id) on delete set null,
  name               text          not null,
  created_by_admin   uuid          references public.admins(admin_id) on delete set null,
  rounds_count       int           default 1,
  rounds_json        jsonb,
  description        text,
  event_type         event_type_enum,
  poster_url         text,
  is_paid            boolean       default false,
  fee_amount         numeric(10,2) default 0,
  min_members        int           default 1,
  max_members        int           default 1,
  event_place        text,
  mode               mode_enum     default 'offline',
  participants_count int           default 0,
  max_capacity       int           default 100,
  rules              text[],
  prizes             jsonb,
  is_active          boolean       default true,
  created_at         timestamptz   default now(),
  updated_at         timestamptz   default now(),
  constraint chk_members_minmax check (max_members >= min_members)
);

-- 2e) participate (user <-> event status tracking)
create table public.participate (
  participate_id uuid primary key default uuid_generate_v4(),
  user_id        uuid not null references public.users(user_id) on delete cascade,
  event_id       uuid not null references public.events(event_id) on delete cascade,
  event_name     text not null,
  role           text default 'participant',
  status         participate_status_enum not null default 'upcoming',
  achieved       boolean default false,
  registered_at  timestamptz default now(),
  unique (user_id, event_id)
);

-- 2f) certificates
create table public.certificates (
  certificate_id   uuid primary key default uuid_generate_v4(),
  user_id          uuid not null references public.users(user_id) on delete cascade,
  event_id         uuid not null references public.events(event_id) on delete cascade,
  event_name       text,
  certificate_type text default 'participation',
  certificate_url  text,
  issued_at        timestamptz default now()
);

-- 2g) teams & team_members
create table public.teams (
  team_id    uuid        primary key default uuid_generate_v4(),
  team_name  text        not null,
  event_id   uuid        references public.events(event_id) on delete cascade,
  mentor_id  uuid        references public.admins(admin_id) on delete set null,
  created_by uuid        references public.users(user_id) on delete set null,
  created_at timestamptz default now()
);

create table public.team_members (
  team_id   uuid not null references public.teams(team_id) on delete cascade,
  user_id   uuid not null references public.users(user_id) on delete cascade,
  role      text default 'member',
  joined_at timestamptz default now(),
  primary key (team_id, user_id)
);

-- 2h) event_registrations
create table public.event_registrations (
  registration_id uuid primary key default uuid_generate_v4(),
  event_id        uuid not null references public.events(event_id) on delete cascade,
  user_id         uuid not null references public.users(user_id) on delete cascade,
  team_id         uuid references public.teams(team_id) on delete set null,
  payment_status  text default 'free',
  registered_at   timestamptz default now(),
  unique (event_id, user_id)
);

-- 2i) admin extension tables
create table public.organizer_profiles (
  admin_id     uuid primary key references public.admins(admin_id) on delete cascade,
  club_id      uuid references public.clubs(club_id) on delete set null,
  department   department_enum,
  role_in_club text,
  team         text,
  pass_code    text,
  approved     boolean default true
);

create table public.mentor_profiles (
  admin_id         uuid primary key references public.admins(admin_id) on delete cascade,
  department       department_enum,
  specialization   text,
  qualification    text,
  years_experience int,
  about            text,
  achievements     text,
  image_url        text
);

create table public.sponsor_profiles (
  admin_id      uuid primary key references public.admins(admin_id) on delete cascade,
  company_name  text,
  sponsor_code  text unique not null,
  about_company text,
  website_link  text,
  logo_url      text
);

-- 2j) mentees
create table public.mentees (
  mentee_id    uuid primary key default uuid_generate_v4(),
  mentor_id    uuid not null references public.admins(admin_id) on delete cascade,
  entity_type  text not null check (entity_type in ('user', 'club', 'team')),
  entity_id    uuid not null,
  team_id      uuid references public.teams(team_id) on delete set null,
  accepted     boolean default false,
  requested_at timestamptz default now()
);

-- 2k) sponsorships
create table public.sponsorships (
  sponsorship_id    uuid primary key default uuid_generate_v4(),
  club_id           uuid references public.clubs(club_id) on delete cascade,
  event_id          uuid references public.events(event_id) on delete set null,
  sponsor_admin_id  uuid references public.admins(admin_id) on delete cascade,
  sponsorship_type  sponsorship_type_enum,
  amount            numeric(10,2) default 0,
  accepted          boolean default false,
  about_sponsorship text,
  created_at        timestamptz default now()
);

-- 2l) attendance system
create table public.attendance_events (
  attendance_id   uuid primary key default uuid_generate_v4(),
  club_id         uuid references public.clubs(club_id) on delete set null,
  event_id        uuid references public.events(event_id) on delete cascade,
  round_number    int default 1,
  attendance_date date not null,
  attendance_time time,
  created_at      timestamptz default now()
);

create table public.attendance_records (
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

-- 2m) notifications
create table public.notifications (
  notification_id uuid primary key default uuid_generate_v4(),
  user_id         uuid not null references public.users(user_id) on delete cascade,
  title           text not null,
  message         text not null,
  type            notification_type_enum default 'new_event',
  event_id        uuid references public.events(event_id) on delete set null,
  is_read         boolean default false,
  created_at      timestamptz default now()
);

-- ================================================================
-- 3) TRIGGERS & FUNCTIONS
-- ================================================================

-- 3a) Auto-calculate current_year from semester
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

create trigger trg_set_current_year
  before insert or update on public.users
  for each row execute procedure public.set_current_year();

-- 3b) Auth trigger — create user profile on signup with metadata
create or replace function public.handle_auth_user_created()
returns trigger as $$
begin
  insert into public.users (
    user_id,
    name,
    prn,
    phone_no,
    college_email,
    personal_email,
    department,
    division,
    current_semester,
    passout_year,
    interests,
    gender,
    created_at
  )
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', ''),
    new.raw_user_meta_data->>'prn',
    coalesce(new.phone, new.raw_user_meta_data->>'phone_no'),
    new.email,
    new.raw_user_meta_data->>'personal_email',
    case when new.raw_user_meta_data->>'department' is not null
      then (new.raw_user_meta_data->>'department')::department_enum
      else null
    end,
    new.raw_user_meta_data->>'division',
    case when new.raw_user_meta_data->>'current_semester' is not null
      then (new.raw_user_meta_data->>'current_semester')::int
      else null
    end,
    case when new.raw_user_meta_data->>'passout_year' is not null
      then (new.raw_user_meta_data->>'passout_year')::int
      else null
    end,
    case when new.raw_user_meta_data->>'interests' is not null
      then string_to_array(new.raw_user_meta_data->>'interests', ',')
      else array[]::text[]
    end,
    new.raw_user_meta_data->>'gender',
    now()
  )
  on conflict (user_id) do update set
    name = excluded.name,
    prn = coalesce(excluded.prn, public.users.prn),
    phone_no = coalesce(excluded.phone_no, public.users.phone_no),
    college_email = coalesce(excluded.college_email, public.users.college_email),
    personal_email = coalesce(excluded.personal_email, public.users.personal_email),
    department = coalesce(excluded.department, public.users.department),
    division = coalesce(excluded.division, public.users.division),
    current_semester = coalesce(excluded.current_semester, public.users.current_semester),
    passout_year = coalesce(excluded.passout_year, public.users.passout_year),
    interests = case when array_length(excluded.interests, 1) > 0 then excluded.interests else public.users.interests end,
    gender = coalesce(excluded.gender, public.users.gender),
    updated_at = now();
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_auth_user_created();

-- 3c) Increment / decrement participants_count on events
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

create trigger trg_inc_participants
  after insert on public.event_registrations
  for each row execute procedure public.increment_event_participants();

create trigger trg_dec_participants
  after delete on public.event_registrations
  for each row execute procedure public.decrement_event_participants();

-- 3d) Auto-create participate row on registration
create or replace function public.create_participate_on_registration()
returns trigger as $$
begin
  insert into public.participate (user_id, event_id, event_name, status, registered_at)
  values (
    new.user_id,
    new.event_id,
    (select e.name from public.events e where e.event_id = new.event_id),
    'upcoming',
    now()
  )
  on conflict (user_id, event_id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

create trigger trg_create_participate
  after insert on public.event_registrations
  for each row execute procedure public.create_participate_on_registration();

-- 3e) Remove participate row on unregistration
create or replace function public.remove_participate_on_unregistration()
returns trigger as $$
begin
  delete from public.participate
  where user_id = old.user_id and event_id = old.event_id and status = 'upcoming';
  return old;
end;
$$ language plpgsql security definer;

create trigger trg_remove_participate
  after delete on public.event_registrations
  for each row execute procedure public.remove_participate_on_unregistration();

-- 3f) Check event capacity before registration
create or replace function public.check_event_capacity()
returns trigger as $$
declare
  current_count int;
  max_cap       int;
begin
  select participants_count, max_capacity
    into current_count, max_cap
    from public.events
   where event_id = new.event_id;

  if max_cap is not null and max_cap > 0 then
    if current_count >= max_cap then
      raise exception 'Event capacity reached (% / %)', current_count, max_cap;
    end if;
  end if;
  return new;
end;
$$ language plpgsql security definer;

create trigger trg_check_event_capacity
  before insert on public.event_registrations
  for each row execute procedure public.check_event_capacity();

-- 3g) Create notification when new event is created
create or replace function public.notify_new_event()
returns trigger as $$
begin
  -- Create notifications for all active users with matching interests
  insert into public.notifications (user_id, title, message, type, event_id)
  select
    u.user_id,
    'New Event: ' || new.name,
    coalesce(new.description, 'A new event has been published!'),
    'new_event',
    new.event_id
  from public.users u
  where u.is_active = true;
  return new;
end;
$$ language plpgsql security definer;

create trigger trg_notify_new_event
  after insert on public.events
  for each row execute procedure public.notify_new_event();

-- 3h) Create notification on event registration
create or replace function public.notify_registration()
returns trigger as $$
declare
  ev_name text;
begin
  select name into ev_name from public.events where event_id = new.event_id;
  insert into public.notifications (user_id, title, message, type, event_id)
  values (
    new.user_id,
    'Registration Confirmed',
    'You have successfully registered for ' || coalesce(ev_name, 'an event'),
    'registration',
    new.event_id
  );
  return new;
end;
$$ language plpgsql security definer;

create trigger trg_notify_registration
  after insert on public.event_registrations
  for each row execute procedure public.notify_registration();

-- 3i) Update participate status from attendance records
create or replace function public.update_participate_from_attendance()
returns trigger as $$
declare
  ev_id uuid;
begin
  select event_id into ev_id
  from public.attendance_events
  where attendance_id = new.attendance_id;

  if ev_id is not null and new.user_id is not null then
    update public.participate
    set status = case when new.attended then 'attended' else 'missed' end,
        registered_at = now()
    where user_id = new.user_id and event_id = ev_id;
  end if;
  return new;
end;
$$ language plpgsql security definer;

create trigger trg_update_participate_attendance
  after insert or update on public.attendance_records
  for each row execute procedure public.update_participate_from_attendance();

-- 3j) Create notification on certificate issued
create or replace function public.notify_certificate()
returns trigger as $$
begin
  insert into public.notifications (user_id, title, message, type, event_id)
  values (
    new.user_id,
    'Certificate Issued!',
    'Your certificate for ' || coalesce(new.event_name, 'an event') || ' is ready.',
    'certificate',
    new.event_id
  );
  return new;
end;
$$ language plpgsql security definer;

create trigger trg_notify_certificate
  after insert on public.certificates
  for each row execute procedure public.notify_certificate();

-- 3k) Validate mentee entity_id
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
  elsif new.entity_type = 'team' then
    if not exists (select 1 from public.teams t where t.team_id = new.entity_id) then
      raise exception 'entity_id does not reference a valid team';
    end if;
  else
    raise exception 'invalid entity_type: %', new.entity_type;
  end if;
  return new;
end;
$$ language plpgsql security definer;

create trigger trg_validate_mentee_entity
  before insert or update on public.mentees
  for each row execute procedure public.validate_mentee_entity();

-- ================================================================
-- 4) INDEXES
-- ================================================================
create index idx_users_prn               on public.users(prn);
create index idx_users_college_email     on public.users(college_email);
create index idx_users_interests         on public.users using gin(interests);
create index idx_events_type             on public.events(event_type);
create index idx_events_club             on public.events(club_id);
create index idx_events_active           on public.events(is_active);
create index idx_event_reg_user          on public.event_registrations(user_id);
create index idx_event_reg_event         on public.event_registrations(event_id);
create index idx_participate_user        on public.participate(user_id);
create index idx_participate_event       on public.participate(event_id);
create index idx_participate_status      on public.participate(status);
create index idx_attendance_event        on public.attendance_events(event_id);
create index idx_attendance_records_user on public.attendance_records(user_id);
create index idx_clubs_mentor            on public.clubs(mentor_id);
create index idx_teams_mentor            on public.teams(mentor_id);
create index idx_teams_event             on public.teams(event_id);
create index idx_mentees_mentor          on public.mentees(mentor_id);
create index idx_sponsorships_club       on public.sponsorships(club_id);
create index idx_notifications_user      on public.notifications(user_id);
create index idx_notifications_unread    on public.notifications(user_id, is_read);
create index idx_certificates_user       on public.certificates(user_id);

-- ================================================================
-- 5) ROW LEVEL SECURITY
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
alter table public.notifications       enable row level security;

-- ================================================================
-- 5a) Helper: is_admin() check
-- ================================================================
create or replace function public.is_admin(p_admin_type text default null)
returns boolean as $$
begin
  if auth.uid() is null then return false; end if;
  if p_admin_type is null then
    return exists (
      select 1 from public.admins a where a.admin_id = auth.uid()
    );
  else
    return exists (
      select 1 from public.admins a
       where a.admin_id  = auth.uid()
         and a.admin_type = p_admin_type::admin_type_enum
    );
  end if;
end;
$$ language plpgsql stable security definer;

-- ================================================================
-- 5b) RLS Policies — PERMISSIVE for app data flow
-- ================================================================

-- USERS: users can see all users (for team search), update own
create policy "users_select_all"
  on public.users for select
  to authenticated
  using (true);

create policy "users_insert_own"
  on public.users for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "users_update_own"
  on public.users for update
  to authenticated
  using (auth.uid() = user_id);

create policy "users_insert_trigger"
  on public.users for insert
  to service_role
  with check (true);

-- ADMINS: viewable by all authenticated, managed by own + admin
create policy "admins_select_all"
  on public.admins for select
  to authenticated
  using (true);

create policy "admins_insert_self"
  on public.admins for insert
  to authenticated
  with check (auth.uid() = admin_id);

create policy "admins_update_self"
  on public.admins for update
  to authenticated
  using (auth.uid() = admin_id);

-- EVENTS: visible to all, managed by organizers
create policy "events_select_public"
  on public.events for select
  to authenticated
  using (true);

create policy "events_insert_admin"
  on public.events for insert
  to authenticated
  with check (public.is_admin('organizer'));

create policy "events_update_admin"
  on public.events for update
  to authenticated
  using (public.is_admin('organizer'));

create policy "events_delete_admin"
  on public.events for delete
  to authenticated
  using (public.is_admin('organizer'));

-- Allow anon to read events (public feed)
create policy "events_select_anon"
  on public.events for select
  to anon
  using (true);

-- EVENT_REGISTRATIONS
create policy "event_reg_select"
  on public.event_registrations for select
  to authenticated
  using (auth.uid() = user_id or public.is_admin());

create policy "event_reg_insert_self"
  on public.event_registrations for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "event_reg_delete_self"
  on public.event_registrations for delete
  to authenticated
  using (auth.uid() = user_id);

-- PARTICIPATE
create policy "participate_select"
  on public.participate for select
  to authenticated
  using (auth.uid() = user_id or public.is_admin());

create policy "participate_insert"
  on public.participate for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "participate_update"
  on public.participate for update
  to authenticated
  using (auth.uid() = user_id or public.is_admin());

create policy "participate_delete"
  on public.participate for delete
  to authenticated
  using (auth.uid() = user_id or public.is_admin());

-- CERTIFICATES
create policy "certificates_select"
  on public.certificates for select
  to authenticated
  using (auth.uid() = user_id or public.is_admin());

create policy "certificates_insert_admin"
  on public.certificates for insert
  to authenticated
  with check (public.is_admin());

-- TEAMS
create policy "teams_select_all"
  on public.teams for select
  to authenticated
  using (true);

create policy "teams_insert_user"
  on public.teams for insert
  to authenticated
  with check (auth.uid() = created_by);

create policy "teams_update"
  on public.teams for update
  to authenticated
  using (auth.uid() = created_by or public.is_admin());

create policy "teams_delete"
  on public.teams for delete
  to authenticated
  using (auth.uid() = created_by or public.is_admin());

-- TEAM_MEMBERS
create policy "team_members_select"
  on public.team_members for select
  to authenticated
  using (true);

create policy "team_members_insert"
  on public.team_members for insert
  to authenticated
  with check (
    auth.uid() = user_id
    or auth.uid() in (select t.created_by from public.teams t where t.team_id = team_members.team_id)
  );

create policy "team_members_delete"
  on public.team_members for delete
  to authenticated
  using (
    auth.uid() = user_id
    or auth.uid() in (select t.created_by from public.teams t where t.team_id = team_members.team_id)
    or public.is_admin()
  );

-- CLUBS
create policy "clubs_select_all"
  on public.clubs for select
  to authenticated
  using (true);

create policy "clubs_select_anon"
  on public.clubs for select
  to anon
  using (true);

create policy "clubs_insert_admin"
  on public.clubs for insert
  to authenticated
  with check (public.is_admin('organizer'));

create policy "clubs_update_admin"
  on public.clubs for update
  to authenticated
  using (public.is_admin());

-- CLUB_MEMBERS
create policy "club_members_select"
  on public.club_members for select
  to authenticated
  using (true);

create policy "club_members_manage"
  on public.club_members for all
  to authenticated
  using (public.is_admin());

-- ATTENDANCE_EVENTS
create policy "attendance_events_select"
  on public.attendance_events for select
  to authenticated
  using (public.is_admin() or exists (
    select 1 from public.event_registrations er
    where er.event_id = attendance_events.event_id and er.user_id = auth.uid()
  ));

create policy "attendance_events_manage"
  on public.attendance_events for all
  to authenticated
  using (public.is_admin('organizer') or public.is_admin('mentor'));

-- ATTENDANCE_RECORDS
create policy "attendance_records_select"
  on public.attendance_records for select
  to authenticated
  using (auth.uid() = user_id or public.is_admin());

create policy "attendance_records_manage"
  on public.attendance_records for all
  to authenticated
  using (public.is_admin('organizer') or public.is_admin('mentor'));

-- SPONSORSHIPS
create policy "sponsorships_select"
  on public.sponsorships for select
  to authenticated
  using (true);

create policy "sponsorships_manage"
  on public.sponsorships for all
  to authenticated
  using (public.is_admin('organizer') or public.is_admin('sponsor'));

-- MENTEES
create policy "mentees_select"
  on public.mentees for select
  to authenticated
  using (public.is_admin('mentor') or entity_id = auth.uid());

create policy "mentees_insert"
  on public.mentees for insert
  to authenticated
  with check (true);

create policy "mentees_update_mentor"
  on public.mentees for update
  to authenticated
  using (public.is_admin('mentor'));

-- ORGANIZER/MENTOR/SPONSOR PROFILES
create policy "organizer_profiles_select"
  on public.organizer_profiles for select
  to authenticated
  using (true);

create policy "organizer_profiles_manage"
  on public.organizer_profiles for all
  to authenticated
  using (auth.uid() = admin_id or public.is_admin());

create policy "mentor_profiles_select"
  on public.mentor_profiles for select
  to authenticated
  using (true);

create policy "mentor_profiles_manage"
  on public.mentor_profiles for all
  to authenticated
  using (auth.uid() = admin_id or public.is_admin());

create policy "sponsor_profiles_select"
  on public.sponsor_profiles for select
  to authenticated
  using (true);

create policy "sponsor_profiles_manage"
  on public.sponsor_profiles for all
  to authenticated
  using (auth.uid() = admin_id or public.is_admin());

-- NOTIFICATIONS
create policy "notifications_select_own"
  on public.notifications for select
  to authenticated
  using (auth.uid() = user_id);

create policy "notifications_update_own"
  on public.notifications for update
  to authenticated
  using (auth.uid() = user_id);

create policy "notifications_insert"
  on public.notifications for insert
  to authenticated
  with check (true);

create policy "notifications_insert_service"
  on public.notifications for insert
  to service_role
  with check (true);

-- ================================================================
-- 6) CONVENIENCE VIEWS
-- ================================================================
create or replace view public.v_events_summary as
select
  e.*,
  c.name as club_name,
  e.participants_count as registered_count,
  (e.max_capacity is null or e.participants_count < e.max_capacity) as seats_available
from public.events e
left join public.clubs c on c.club_id = e.club_id;

create or replace view public.v_user_dashboard as
select
  u.user_id,
  u.name,
  u.prn,
  u.department,
  u.current_year,
  u.interests,
  count(distinct p.participate_id) filter (where p.status = 'upcoming') as upcoming_events,
  count(distinct p.participate_id) filter (where p.status = 'attended') as attended_events,
  count(distinct p.participate_id) filter (where p.status = 'missed') as missed_events,
  count(distinct cert.certificate_id) as certificates_count
from public.users u
left join public.participate p on p.user_id = u.user_id
left join public.certificates cert on cert.user_id = u.user_id
group by u.user_id, u.name, u.prn, u.department, u.current_year, u.interests;

-- ================================================================
-- 7) REALTIME — Enable for key tables
-- ================================================================
alter publication supabase_realtime add table public.events;
alter publication supabase_realtime add table public.event_registrations;
alter publication supabase_realtime add table public.notifications;
alter publication supabase_realtime add table public.participate;
alter publication supabase_realtime add table public.attendance_records;

-- ================================================================
-- End of UniBuzz Complete SQL Schema
-- ================================================================
