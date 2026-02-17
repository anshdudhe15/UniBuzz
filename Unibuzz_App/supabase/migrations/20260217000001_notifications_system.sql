-- ================================================================
-- NOTIFICATIONS SYSTEM
-- Create notifications table with triggers for automatic notifications
-- Based on user event registrations and activities
-- ================================================================

-- ================================================================
-- 1) NOTIFICATION TYPE ENUM
-- ================================================================
do $$ begin
  create type public.notification_type_enum as enum (
    'event_registered',
    'event_reminder_24h',
    'event_reminder_1h',
    'event_starting',
    'event_cancelled',
    'event_rescheduled',
    'certificate_issued',
    'team_invite',
    'event_update',
    'attendance_marked'
  );
exception when duplicate_object then null;
end $$;

-- ================================================================
-- 2) NOTIFICATIONS TABLE
-- ================================================================
create table if not exists public.notifications (
  notification_id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.users(user_id) on delete cascade,
  event_id uuid references public.events(event_id) on delete cascade,
  notification_type notification_type_enum not null,
  title text not null,
  message text not null,
  is_read boolean default false,
  created_at timestamp with time zone default now(),
  metadata jsonb default '{}'::jsonb
);

-- Index for fast queries
create index if not exists idx_notifications_user_id on public.notifications(user_id);
create index if not exists idx_notifications_created_at on public.notifications(created_at desc);
create index if not exists idx_notifications_is_read on public.notifications(is_read);
create index if not exists idx_notifications_event_id on public.notifications(event_id);

-- ================================================================
-- 3) RLS POLICIES
-- ================================================================
alter table public.notifications enable row level security;

-- Users can only see their own notifications
create policy "Users can view own notifications"
  on public.notifications for select
  using (auth.uid() = user_id);

-- Users can update their own notifications (mark as read)
create policy "Users can update own notifications"
  on public.notifications for update
  using (auth.uid() = user_id);

-- System can insert notifications
create policy "Service role can insert notifications"
  on public.notifications for insert
  with check (true);

-- ================================================================
-- 4) HELPER FUNCTION: Create Notification
-- ================================================================
create or replace function public.create_notification(
  p_user_id uuid,
  p_event_id uuid,
  p_type notification_type_enum,
  p_title text,
  p_message text,
  p_metadata jsonb default '{}'::jsonb
) returns uuid as $$
declare
  v_notification_id uuid;
begin
  insert into public.notifications (user_id, event_id, notification_type, title, message, metadata)
  values (p_user_id, p_event_id, p_type, p_title, p_message, p_metadata)
  returning notification_id into v_notification_id;
  
  return v_notification_id;
end;
$$ language plpgsql security definer;

-- ================================================================
-- 5) TRIGGER: Event Registration Notification
-- ================================================================
create or replace function public.notify_event_registration()
returns trigger as $$
declare
  v_event record;
  v_user record;
begin
  -- Get event details
  select e.name, e.event_type, e.start_time, e.location
  into v_event
  from public.events e
  where e.event_id = new.event_id;

  -- Get user details
  select u.full_name
  into v_user
  from public.users u
  where u.user_id = new.user_id;

  -- Create notification
  perform public.create_notification(
    new.user_id,
    new.event_id,
    'event_registered',
    '🎉 Registration Confirmed!',
    format('You''re registered for %s. Event starts on %s at %s.',
      v_event.name,
      to_char(v_event.start_time, 'Mon DD, YYYY'),
      v_event.location
    ),
    jsonb_build_object(
      'event_type', v_event.event_type,
      'registration_id', new.registration_id
    )
  );

  return new;
end;
$$ language plpgsql security definer;

-- Attach trigger to event_registrations table
drop trigger if exists trigger_notify_event_registration on public.event_registrations;
create trigger trigger_notify_event_registration
  after insert on public.event_registrations
  for each row
  execute function public.notify_event_registration();

-- ================================================================
-- 6) TRIGGER: Certificate Issued Notification
-- ================================================================
create or replace function public.notify_certificate_issued()
returns trigger as $$
declare
  v_event record;
begin
  -- Get event details
  select e.name, e.event_type
  into v_event
  from public.events e
  where e.event_id = new.event_id;

  -- Create notification
  perform public.create_notification(
    new.user_id,
    new.event_id,
    'certificate_issued',
    '🏆 Certificate Ready!',
    format('Your certificate for %s is now available. Tap to view and download.',
      v_event.name
    ),
    jsonb_build_object(
      'certificate_id', new.certificate_id,
      'certificate_url', new.certificate_url
    )
  );

  return new;
end;
$$ language plpgsql security definer;

-- Attach trigger to certificates table
drop trigger if exists trigger_notify_certificate_issued on public.certificates;
create trigger trigger_notify_certificate_issued
  after insert on public.certificates
  for each row
  execute function public.notify_certificate_issued();

-- ================================================================
-- 7) TRIGGER: Event Update Notification
-- ================================================================
create or replace function public.notify_event_updates()
returns trigger as $$
declare
  v_user_id uuid;
begin
  -- Only notify if important fields changed
  if (old.start_time is distinct from new.start_time) or
     (old.location is distinct from new.location) or
     (old.mode is distinct from new.mode) then
    
    -- Notify all registered users
    for v_user_id in
      select distinct user_id
      from public.event_registrations
      where event_id = new.event_id
    loop
      if old.start_time is distinct from new.start_time then
        perform public.create_notification(
          v_user_id,
          new.event_id,
          'event_rescheduled',
          '📅 Event Rescheduled',
          format('%s has been rescheduled to %s. Please check updated details.',
            new.name,
            to_char(new.start_time, 'Mon DD, YYYY at HH24:MI')
          ),
          jsonb_build_object(
            'old_time', old.start_time,
            'new_time', new.start_time
          )
        );
      elsif old.location is distinct from new.location then
        perform public.create_notification(
          v_user_id,
          new.event_id,
          'event_update',
          '📍 Location Changed',
          format('%s location has been updated to %s.',
            new.name,
            new.location
          ),
          jsonb_build_object(
            'old_location', old.location,
            'new_location', new.location
          )
        );
      elsif old.mode is distinct from new.mode then
        perform public.create_notification(
          v_user_id,
          new.event_id,
          'event_update',
          '💻 Event Mode Changed',
          format('%s is now %s. Check updated details.',
            new.name,
            new.mode
          ),
          jsonb_build_object(
            'old_mode', old.mode,
            'new_mode', new.mode
          )
        );
      end if;
    end loop;
  end if;

  return new;
end;
$$ language plpgsql security definer;

-- Attach trigger to events table
drop trigger if exists trigger_notify_event_updates on public.events;
create trigger trigger_notify_event_updates
  after update on public.events
  for each row
  execute function public.notify_event_updates();

-- ================================================================
-- 8) TRIGGER: Attendance Marked Notification
-- ================================================================
create or replace function public.notify_attendance_marked()
returns trigger as $$
declare
  v_event record;
begin
  -- Get event details
  select e.name
  into v_event
  from public.events e
  where e.event_id = new.event_id;

  -- Create notification
  perform public.create_notification(
    new.user_id,
    new.event_id,
    'attendance_marked',
    '✅ Attendance Confirmed',
    format('Your attendance for %s has been marked. Certificate will be issued soon!',
      v_event.name
    ),
    jsonb_build_object(
      'attendance_id', new.attendance_id,
      'marked_at', new.marked_at
    )
  );

  return new;
end;
$$ language plpgsql security definer;

-- Attach trigger to attendance_records table
drop trigger if exists trigger_notify_attendance_marked on public.attendance_records;
create trigger trigger_notify_attendance_marked
  after insert on public.attendance_records
  for each row
  execute function public.notify_attendance_marked();

-- ================================================================
-- 9) FUNCTION: Generate Event Reminders (to be called by cron/scheduler)
-- ================================================================
create or replace function public.generate_event_reminders()
returns integer as $$
declare
  v_count integer := 0;
  v_reg record;
  v_event record;
begin
  -- 24-hour reminders
  for v_reg in
    select er.user_id, er.event_id, e.name, e.event_type, e.start_time, e.location
    from public.event_registrations er
    join public.events e on e.event_id = er.event_id
    where e.start_time between now() + interval '23 hours' and now() + interval '25 hours'
      and not exists (
        select 1 from public.notifications n
        where n.user_id = er.user_id
          and n.event_id = er.event_id
          and n.notification_type = 'event_reminder_24h'
      )
  loop
    perform public.create_notification(
      v_reg.user_id,
      v_reg.event_id,
      'event_reminder_24h',
      '⏰ Event Tomorrow!',
      format('%s starts tomorrow at %s. Location: %s. Get ready!',
        v_reg.name,
        to_char(v_reg.start_time, 'HH24:MI'),
        v_reg.location
      ),
      jsonb_build_object(
        'event_type', v_reg.event_type,
        'reminder_type', '24h'
      )
    );
    v_count := v_count + 1;
  end loop;

  -- 1-hour reminders
  for v_reg in
    select er.user_id, er.event_id, e.name, e.event_type, e.start_time, e.location
    from public.event_registrations er
    join public.events e on e.event_id = er.event_id
    where e.start_time between now() + interval '45 minutes' and now() + interval '75 minutes'
      and not exists (
        select 1 from public.notifications n
        where n.user_id = er.user_id
          and n.event_id = er.event_id
          and n.notification_type = 'event_reminder_1h'
      )
  loop
    perform public.create_notification(
      v_reg.user_id,
      v_reg.event_id,
      'event_reminder_1h',
      '🚀 Event Starting Soon!',
      format('%s starts in 1 hour at %s. Location: %s. Don''t be late!',
        v_reg.name,
        v_reg.location,
        to_char(v_reg.start_time, 'HH24:MI')
      ),
      jsonb_build_object(
        'event_type', v_reg.event_type,
        'reminder_type', '1h'
      )
    );
    v_count := v_count + 1;
  end loop;

  -- Event starting now (within 15 minutes)
  for v_reg in
    select er.user_id, er.event_id, e.name, e.event_type, e.location
    from public.event_registrations er
    join public.events e on e.event_id = er.event_id
    where e.start_time between now() - interval '5 minutes' and now() + interval '15 minutes'
      and not exists (
        select 1 from public.notifications n
        where n.user_id = er.user_id
          and n.event_id = er.event_id
          and n.notification_type = 'event_starting'
      )
  loop
    perform public.create_notification(
      v_reg.user_id,
      v_reg.event_id,
      'event_starting',
      '🎯 Event is Live!',
      format('%s is starting now at %s. Join now!',
        v_reg.name,
        v_reg.location
      ),
      jsonb_build_object(
        'event_type', v_reg.event_type,
        'reminder_type', 'now'
      )
    );
    v_count := v_count + 1;
  end loop;

  return v_count;
end;
$$ language plpgsql security definer;

-- ================================================================
-- 10) INITIAL WELCOME NOTIFICATIONS FOR EXISTING USERS
-- ================================================================
-- Create welcome notifications for all existing registered events
do $$
declare
  v_reg record;
  v_event record;
begin
  for v_reg in
    select er.user_id, er.event_id, er.registration_id
    from public.event_registrations er
    limit 1000  -- Process in batches if needed
  loop
    -- Get event details
    select e.name, e.event_type, e.start_time, e.location
    into v_event
    from public.events e
    where e.event_id = v_reg.event_id;

    -- Only create if event is in the future
    if v_event.start_time > now() then
      -- Create registration confirmation if not exists
      perform public.create_notification(
        v_reg.user_id,
        v_reg.event_id,
        'event_registered',
        '🎉 You''re Registered!',
        format('You''re registered for %s. Event on %s at %s.',
          v_event.name,
          to_char(v_event.start_time, 'Mon DD'),
          v_event.location
        ),
        jsonb_build_object(
          'event_type', v_event.event_type,
          'registration_id', v_reg.registration_id
        )
      );
    end if;
  end loop;
end $$;

-- ================================================================
-- 11) GRANT PERMISSIONS
-- ================================================================
grant select, insert, update on public.notifications to authenticated;
grant execute on function public.create_notification to authenticated;
grant execute on function public.generate_event_reminders to service_role;

-- ================================================================
-- NOTES:
-- - Call generate_event_reminders() from a scheduler (e.g., pg_cron or external)
--   every 30 minutes to generate timely reminders
-- - Notifications are automatically created on:
--   * Event registration
--   * Certificate issuance
--   * Event updates (time/location/mode changes)
--   * Attendance marking
-- - Users can only see and update their own notifications via RLS
-- ================================================================
