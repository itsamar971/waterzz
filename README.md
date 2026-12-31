# 💧 Waterzz — Water Tanker Booking

Customers book water tankers, drivers accept and deliver them, and admins manage everything from a web dashboard.

| Part | Folder | Tech |
|---|---|---|
| User app (APK) | `apps/user` | Flutter, Supabase, Google Maps |
| Driver app (APK) | `apps/driver` | Flutter + Kotlin (background location service) |
| Admin dashboard (web) | `admin` | React, Vite, Tailwind, TypeScript |
| Backend | `supabase` | Supabase Postgres, Google login, Row Level Security, Realtime |

## Features
- **Customers:** Google sign-in, browse available tankers, book with address, litres and time, view history, cancel pending bookings.
- **Drivers:** Google sign-in (assigned by admin), online/offline switch, accept or reject, move bookings through on the way → arrived → delivered, earnings, background location sharing.
- **Admins:** overview stats, bookings with status changes and CSV export, tanker management (add, price, status), user roles and blocking, delivered-bookings reports by date range.
- **Security:** Row Level Security in the database. Prices are calculated on the server. Users cannot change their own role or blocked flag.

## Setup
1. Set up Supabase: see [`supabase/README.md`](supabase/README.md).
2. **Admin dashboard**
   ```bash
   cd admin
   cp .env.example .env.local     # fill in the URL and anon key
   npm install
   npm run dev
   ```
3. **User and driver apps** (need Flutter and the Android SDK)
   ```bash
   cd apps/user        # or apps/driver
   flutter build apk \
     --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY \
     --release
   ```
   Put the Google Maps Android key in `~/.gradle/gradle.properties` as `MAPS_API_KEY=...`.
   The APK is written to `build/app/outputs/flutter-apk/`.

## Security rules for keys
- Only the Supabase **anon** key goes into apps and the dashboard.
- The **service-role** key and any `.env` files are never committed (see `.gitignore`).
- Restrict the Google Maps keys: Android key to the package name and signing fingerprint, web key to the dashboard domain.

## Credits
See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md). The app layouts are inspired by **Campfire** by Drew Heavner (GPL-3.0): https://github.com/r0adkll/Campfire

## Not in v1
Online payments (cash on delivery only), push notifications, multi-language support.
