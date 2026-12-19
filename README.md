# FarmAssist — Restored UI + Authentication + AI Chat

This version restores the earlier FarmAssist interface (Manage, Monitor, Detect, Profile) and keeps the requested additions:

- Supabase email/password sign-in and registration pages.
- Password reset flow.
- FarmAssist AI chat page, opened from the Manage dashboard.
- Original dashboard, planting/harvesting activity workflows, statistics, disease image picker, monitor, news and profile screens.
- Profile displays the signed-in user's name/email and provides sign-out.

## Configure

1. Copy `.env.example` to `.env` (a placeholder `.env` is included so Flutter can bundle the asset).
2. Set `SUPABASE_URL` to the project URL, for example `https://YOUR_PROJECT_REF.supabase.co`.
3. Set `SUPABASE_ANON_KEY` to the Supabase anon/publishable key (`sb_publishable_...`). Do not put that key in the URL field. Never use a Supabase `service_role` key in Flutter.
4. Configure the AI provider fields to enable the chatbot.
5. Run:

```bash
flutter create . --platforms=android,ios,web,linux
flutter pub get
flutter analyze
flutter test
flutter run -d linux
```

## Important security note

A `.env` file included as a Flutter asset is bundled into the application and is not secret. The Supabase publishable key is intended for client use, with correct Row Level Security policies. A private AI provider API key must not be shipped in a Flutter Web/mobile/desktop client for production. For production, move AI requests behind a secured backend or Supabase Edge Function and keep the provider key there.

## Email confirmation

If Supabase email confirmation is enabled, users must confirm their email before password sign-in. Configure SMTP for reliable delivery; the default Supabase email service has strict rate limits. Do not repeatedly submit sign-up requests while rate-limited.

## Current integration boundaries

The restored management/activity screens remain the earlier local prototype. The authentication is connected to Supabase, but activity records are still stored locally with SharedPreferences. Weather, live IoT telemetry, news feeds, and actual disease inference are not live integrations in this version. The AI chat requires valid provider configuration.
