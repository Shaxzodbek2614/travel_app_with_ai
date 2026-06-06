# Wanderlust Travel App

Modern Flutter travel app with Supabase authentication, destination browsing,
search, favorites, profile, theme switching, offline destination cache, and a
local booking flow.

## Tech Stack

- Flutter / Dart
- Riverpod for state management
- GoRouter for navigation
- Supabase for auth and database
- SharedPreferences for local theme, recent searches, and cache

## Current Features

- Email/password authentication
- Google sign-in integration hook
- Home screen with popular and recommended destinations
- Destination search with recent searches
- Destination details with travel tips and coordinates
- Favorites with optimistic updates
- Profile screen with theme toggle and stats
- Booking screen with dates, travelers, packages, total calculation, and
  Supabase persistence

## Setup

1. Install dependencies:

   ```bash
   flutter pub get
   ```

2. Create a Supabase project and run:

   ```bash
   supabase_schema.sql
   ```

   in the Supabase SQL editor.

3. Run the app with your real credentials:

   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=your_supabase_url \
     --dart-define=SUPABASE_ANON_KEY=your_supabase_anon_key \
     --dart-define=GOOGLE_WEB_CLIENT_ID=your_google_web_client_id
   ```

   `GOOGLE_WEB_CLIENT_ID` is only required when Google sign-in is enabled.

4. For local checks:

   ```bash
   flutter analyze
   flutter test
   ```

## Verification

These checks currently pass:

```bash
flutter analyze
flutter test
```

## Notes

The app is structurally ready, but it needs real Supabase credentials before
authentication, destinations, favorites, profile data, and bookings can work
against a live backend.
