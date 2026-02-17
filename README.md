# UniBuzz

A unified campus events platform with a Flutter student app and a React (Vite) organizer web dashboard, backed by Supabase.

## Repository layout

- `Unibuzz_App/` - Flutter mobile app for students
- `Unibuzz_Website/` - React + Vite web dashboard for organizers

## Tech stack

- Mobile: Flutter, Dart, Supabase
- Web: React 18, Vite, Tailwind CSS, Framer Motion
- Backend: Supabase (Postgres + RLS + Storage)

## Prerequisites

- Flutter SDK (Dart 3.9+)
- Node.js 18+ and npm
- Supabase project (URL + anon key)

## Setup: Supabase

There are two sets of Supabase SQL assets in this repo (app and website). Use the app migrations for the current mobile data model:

1) Open Supabase SQL Editor.
2) Run the migrations in order from:
   - `Unibuzz_App/supabase/migrations/`
3) Optional seed data:
   - `Unibuzz_App/supabase/migrations/20260216000001_sample_data.sql`

Notifications system:
- Migration file: `Unibuzz_App/supabase/migrations/20260217000001_notifications_system.sql`
- Scheduler: run `public.generate_event_reminders()` every 30 minutes using pg_cron, GitHub Actions, or a server cron.

More details:
- `Unibuzz_App/DATABASE_SETUP.md`
- `Unibuzz_App/NOTIFICATIONS_SETUP.md`
- `Unibuzz_App/MIGRATION_COMPLETE.md`
- `Unibuzz_Website/SUPABASE_README.md`

## Setup: Flutter app (Unibuzz_App)

```bash
cd Unibuzz_App
flutter pub get
flutter run
```

App configuration:
- Update Supabase keys in the app constants (see `lib/core/constants/supabase_constants.dart`).

## Setup: Web dashboard (Unibuzz_Website)

```bash
cd Unibuzz_Website
npm install
npm run dev
```

Environment variables (create `.env` in `Unibuzz_Website/`):

```dotenv
VITE_SUPABASE_URL=your_supabase_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
```

## Scripts (Web)

- `npm run dev` - start dev server
- `npm run build` - production build
- `npm run preview` - preview build
- `npm run lint` - lint

## Notes

- The mobile app already uses real database data for events, mentors, clubs, and profiles.
- If you are migrating from mock data, see `Unibuzz_App/MIGRATION_COMPLETE.md`.

## License

Add your preferred license here.
