# VYBE — Move. Earn. Level Up.

VYBE is a Flutter fitness and lifestyle app concept for walking and running.

## Current foundation
- Welcome, sign-up and login screens
- Supabase email/password authentication
- Session-aware authentication gate and logout
- Home dashboard with XP, level, steps, distance, token and streak summaries
- Activity, Challenges, Leaderboard and Profile tabs
- Dark purple VYBE design system

## Setup

1. Install Flutter and Android Studio.
2. Clone this repository.
3. In the repository folder, generate the Android/iOS platform folders:
   `flutter create --platforms=android,ios .`
4. Install dependencies:
   `flutter pub get`
5. Create a Supabase project and enable Email auth.
6. Run with your Supabase project URL and publishable key:

```powershell
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

Never commit Supabase secret/service-role keys. The publishable key is intended for client apps; protect data with Supabase Row Level Security.

## Run

```powershell
flutter run
```

GPS route recording, step sensor integration, real activity data, challenge validation, token ledger, profile persistence and live leaderboards are planned next. The current dashboard values and rankings are demo UI, not verified activity data.
