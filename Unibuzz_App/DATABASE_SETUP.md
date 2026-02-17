# UniBuzz - Setup Real Database Data

## ✅ Completed Changes

### 1. Database Sample Data
Created: [supabase/migrations/20260216000001_sample_data.sql](supabase/migrations/20260216000001_sample_data.sql)

This file contains sample data for:
- **6 Clubs**: Tech Club, Robotics Club, Cultural Committee, AI Society, Music Club, Sports Committee
- **12 Events**: Including Hackathon 24, Neon Night, RoboWars, AI/ML Buildathon, Dance Competition, BGMI Tournament, FIFA Championship, Cricket League, Marathon, and more
- Events span across all categories: technical, cultural, sports, gaming, workshops, music, and dance

### 2. New Models Created
- `lib/features/events/models/event_model.dart` - Event data model with helpers
- `lib/features/events/models/club_model.dart` - Club data model
- `lib/features/profile/models/user_model.dart` - User profile model (already created)

### 3. New Services Created
- `lib/features/events/services/event_service.dart` - Complete event CRUD operations
- `lib/features/profile/services/user_service.dart` - User profile operations (already created)

### 4. Fixed Authentication & Profile
- Updated `lib/features/auth/services/auth_service.dart` to save full profile data on signup
- Updated `lib/features/profile/presentation/pages/profile_page.dart` to fetch and display real user data
- Added RLS policy `users_insert_service` to allow auth trigger inserts

---

## 🚀 How to Setup

### Step 1: Run the Sample Data SQL

1. Go to your Supabase project dashboard
2. Click **SQL Editor** (left sidebar)
3. Open the file: `supabase/migrations/20260216000001_sample_data.sql`
4. **Copy all contents** and paste into the SQL editor
5. Click **Run** to insert all sample data

### Step 2: Verify Data Inserted

Run this query to check:
```sql
SELECT name, event_type FROM public.events;
SELECT name, department FROM public.clubs;
```

You should see 12 events and 6 clubs.

---

## 📱 App Changes Required

### Pages Still Using Mock Data (Need Updates):

1. **Home Page** - `lib/features/home/presentation/pages/home_page.dart`
   - Uses `MockHomeData.urgentEvents` and `MockHomeData.feedEvents`
   - **Fix**: Replace with `EventService().getAllEvents()` and `getUpcomingEvents()`

2. **Search Page** - `lib/features/search/presentation/pages/search_page.dart`
   - Uses `MockHomeData` for all events
   - **Fix**: Replace with `EventService().searchEvents(query)`

3. **Event Category Pages** - All pages in `lib/features/events/presentation/pages/`
   - `hackathons_page.dart` - Uses `MockCategoryData.hackathons`
   - `cultural_page.dart` - Uses `MockCategoryData.cultural`
   - `sports_page.dart` - Uses `MockCategoryData.sports`
   - `gaming_page.dart` - Uses `MockCategoryData.gaming`
   - `workshops_page.dart` - Uses `MockCategoryData.workshops`
   - **Fix**: Replace with `EventService().getEventsByType('technical')` etc.

4. **Discover Page** - `lib/features/discover/presentation/pages/discover_page.dart`
   - May use mock data for recommendations
   - **Fix**: Use `EventService().getAllEvents()`

5. **Mentor Page** - `lib/features/mentor/presentation/pages/mentor_page.dart`
   - Uses `MockMentorData.mentors`
   - **Needs**: Create `MentorService` to fetch from `public.admins` and `public.mentor_profiles`

---

## 🔧 Quick Example: Replace Mock Data

### Before (Mock Data):
```dart
import '../../data/mock_home_data.dart';

final events = MockHomeData.urgentEvents;
```

### After (Real Data):
```dart
import '../../services/event_service.dart';

final EventService _eventService = EventService();
List<EventModel> _events = [];

Future<void> _loadEvents() async {
  final events = await _eventService.getUpcomingEvents(limit: 10);
  setState(() => _events = events);
}
```

---

## 📋 Next Steps

1. ✅ Profile page - **Already using real data**
2. ✅ Auth & signup - **Already saving real data**
3. ⏳ Update home page to fetch events from database
4. ⏳ Update search to use real event search
5. ⏳ Update all category pages (hackathons, cultural, etc.)
6. ⏳ Create mentor service and update mentor page
7. ⏳ Update discover page with recommendations

---

## 🎯 Event Service Methods Available

```dart
final eventService = EventService();

// Get all events
await eventService.getAllEvents();

// Get events by type
await eventService.getEventsByType('technical');
await eventService.getEventsByType('cultural');
await eventService.getEventsByType('sports');
await eventService.getEventsByType('gaming');

// Search events
await eventService.searchEvents('hackathon');

// Register for event
await eventService.registerForEvent(eventId);

// Check if user registered
await eventService.isUserRegistered(eventId);

// Get user's events
await eventService.getUserRegisteredEvents();

// Get all clubs
await eventService.getAllClubs();
```

---

## 💡 Tips

- All mock data files can be kept as fallback for now
- Gradually replace each page to use real data
- Test each page after conversion
- Use `debugPrint()` to see what data is being fetched
- If no data shows up, check Supabase logs for RLS errors

---

**Status**: Core infrastructure complete. Sample data ready. Just need to connect UI widgets to services!
