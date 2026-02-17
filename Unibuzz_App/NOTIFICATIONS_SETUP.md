# UniBuzz Notifications System

## Overview
The notifications system provides real-time, dynamic notifications to users based on their event registrations and activities. Notifications are automatically generated for:

- ✅ Event registrations
- ⏰ Event reminders (24 hours, 1 hour, and "now")
- 🏆 Certificate issuance
- 📅 Event updates (reschedules, location changes)
- ✓ Attendance marking
- 👥 Team invites

## Database Setup

1. **Run the migration**: The notification system is set up in the migration file:
   ```
   supabase/migrations/20260217000001_notifications_system.sql
   ```

2. **Apply the migration** to your Supabase project:
   - Go to Supabase Dashboard → SQL Editor
   - Copy and paste the contents of `20260217000001_notifications_system.sql`
   - Execute the SQL
   
   Or use the Supabase CLI:
   ```bash
   supabase db push
   ```

## Automatic Notifications

The following notifications are **automatically created** via database triggers:

### 1. Event Registration (✅ Instant)
When a user registers for an event, they immediately receive:
- **Title**: "🎉 Registration Confirmed!"
- **Message**: Details about the event, time, and location
- **Type**: `event_registered`

### 2. Certificate Issuance (🏆 Instant)
When a certificate is issued to a user:
- **Title**: "🏆 Certificate Ready!"
- **Message**: Notification that their certificate is available
- **Type**: `certificate_issued`

### 3. Event Updates (📅 Instant)
When an event's time, location, or mode changes:
- **Title**: "📅 Event Rescheduled" / "📍 Location Changed" / "💻 Event Mode Changed"
- **Message**: Details of what changed
- **Type**: `event_rescheduled` or `event_update`

### 4. Attendance Marking (✓ Instant)
When a user's attendance is marked:
- **Title**: "✅ Attendance Confirmed"
- **Message**: Confirmation that attendance was recorded
- **Type**: `attendance_marked`

## Event Reminders (Requires Scheduler)

Event reminders are NOT automatic by default. They require calling the `generate_event_reminders()` function periodically.

### Reminder Types:
1. **24 hours before** event start
   - Title: "⏰ Event Tomorrow!"
   - Type: `event_reminder_24h`

2. **1 hour before** event start
   - Title: "🚀 Event Starting Soon!"
   - Type: `event_reminder_1h`

3. **At event start time** (within 15 minutes)
   - Title: "🎯 Event is Live!"
   - Type: `event_starting`

### Setting Up the Scheduler

You have several options to call `generate_event_reminders()` periodically:

#### Option 1: Supabase pg_cron (Recommended if using Supabase)

```sql
-- Enable pg_cron extension
create extension if not exists pg_cron;

-- Schedule to run every 30 minutes
select cron.schedule(
  'generate-event-reminders',
  '*/30 * * * *',  -- Every 30 minutes
  $$select public.generate_event_reminders();$$
);
```

To check scheduled jobs:
```sql
select * from cron.job;
```

To remove the job:
```sql
select cron.unschedule('generate-event-reminders');
```

#### Option 2: External Cron Job

If you have a server or can run cron jobs, create a script that calls the function:

**reminder_scheduler.sh**:
```bash
#!/bin/bash
curl -X POST 'https://your-project.supabase.co/rest/v1/rpc/generate_event_reminders' \
  -H "apikey: YOUR_SUPABASE_ANON_KEY" \
  -H "Authorization: Bearer YOUR_SUPABASE_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/json" \
  -d '{}'
```

Add to crontab (run every 30 minutes):
```bash
*/30 * * * * /path/to/reminder_scheduler.sh
```

#### Option 3: GitHub Actions (Free)

Create `.github/workflows/event-reminders.yml`:
```yaml
name: Generate Event Reminders

on:
  schedule:
    - cron: '*/30 * * * *'  # Every 30 minutes
  workflow_dispatch:  # Allow manual trigger

jobs:
  generate-reminders:
    runs-on: ubuntu-latest
    steps:
      - name: Call Supabase Function
        run: |
          curl -X POST '${{ secrets.SUPABASE_URL }}/rest/v1/rpc/generate_event_reminders' \
            -H "apikey: ${{ secrets.SUPABASE_ANON_KEY }}" \
            -H "Authorization: Bearer ${{ secrets.SUPABASE_SERVICE_KEY }}" \
            -H "Content-Type: application/json" \
            -d '{}'
```

Add secrets in GitHub repo settings:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_KEY`

#### Option 4: Cloud Functions

**AWS Lambda, Google Cloud Functions, or similar**:
1. Create a function that calls the Supabase RPC endpoint
2. Schedule it using the cloud provider's scheduler (EventBridge, Cloud Scheduler, etc.)
3. Set to run every 30 minutes

## Testing Notifications

### 1. Test Event Registration Notification
```sql
-- Register a user for an event (replace UUIDs with real values)
insert into public.event_registrations (user_id, event_id, registration_type)
values ('your-user-id', 'some-event-id', 'solo');

-- Check if notification was created
select * from public.notifications
where user_id = 'your-user-id'
order by created_at desc
limit 1;
```

### 2. Test Reminder Generation Manually
```sql
-- Call the function directly
select public.generate_event_reminders();

-- This returns the count of reminders generated
```

### 3. View All Notifications for a User
```sql
select 
  notification_id,
  notification_type,
  title,
  message,
  is_read,
  created_at
from public.notifications
where user_id = 'your-user-id'
order by created_at desc;
```

## Real-time Subscriptions

The app automatically subscribes to new notifications in real-time using Supabase Realtime. When a new notification is inserted, the user will see it immediately without refreshing.

This is handled by `NotificationService.subscribeToNotifications()` in the app.

## Notification Icons & Colors

Each notification type has a unique icon and color:

| Type | Icon | Color |
|------|------|-------|
| Event Registered | ✓ Check Circle | Neon Pink |
| 24h Reminder | 🔔 Bell | Neon Cyan |
| 1h Reminder | ⏰ Alarm | Neon Cyan |
| Event Starting | ▶ Play | Accent (Lime) |
| Certificate | 🏆 Trophy | Gold |
| Event Update | ℹ Info | Blue |
| Attendance | ✓ Registered | Green |

## Database Tables

### `notifications` table structure:
```sql
notification_id (uuid, PK)
user_id (uuid, FK → users)
event_id (uuid, FK → events, nullable)
notification_type (enum)
title (text)
message (text)
is_read (boolean, default false)
created_at (timestamp)
metadata (jsonb, for extra data)
```

## Security (RLS Policies)

- Users can only **view** their own notifications
- Users can only **update** (mark as read) their own notifications
- Only the **service role** can insert new notifications (via triggers/functions)

## Troubleshooting

### Reminders not generating?
1. Check if the scheduler is running (pg_cron job, GitHub Action, etc.)
2. Manually call `select public.generate_event_reminders();` to test
3. Verify events have `start_time` in the future
4. Check if users are registered for upcoming events

### Notifications not showing in app?
1. Check if notifications exist in database: `select * from notifications`
2. Verify RLS policies allow the user to see their notifications
3. Check app logs for any Supabase connection errors
4. Ensure user is authenticated

### Duplicate notifications?
The system automatically prevents duplicates by checking if a reminder already exists before creating a new one.

## Monitoring

To monitor notification generation:

```sql
-- Count notifications by type
select notification_type, count(*)
from public.notifications
group by notification_type
order by count(*) desc;

-- Recent notifications (last hour)
select 
  notification_type,
  title,
  count(*) as count
from public.notifications
where created_at > now() - interval '1 hour'
group by notification_type, title
order by count desc;

-- Unread notification count per user
select 
  u.full_name,
  count(*) as unread_count
from public.notifications n
join public.users u on u.user_id = n.user_id
where n.is_read = false
group by u.user_id, u.full_name
order by unread_count desc
limit 10;
```

## Next Steps

1. ✅ Run the migration to create the notifications table
2. ✅ Existing registrations will get a welcome notification
3. ⚙️ Set up a scheduler for reminders (choose from options above)
4. 📱 Test the notifications in the app
5. 📊 Monitor notification generation

The system is now ready to provide dynamic, personalized notifications to all users!
