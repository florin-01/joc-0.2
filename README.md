# Tap Dodger 0.2 - Competitive prototype

## Included
- Neon arcade visual direction.
- Daily challenge seed derived from UTC date.
- Same pseudo-random obstacle sequence for devices using the same build/date.
- Local personal best, games played, daily best using SharedPreferences.
- Demo leaderboard UI (not connected to a server).
- Ads are temporarily disabled in this friend-testing build to isolate the Android build issue.
- AdMob will be reintroduced after the base APK is verified and the plugin is upgraded for the current Flutter/Gradle toolchain.
- Ads do not grant score or gameplay advantages.

## Run locally
1. Install Flutter stable (Dart 3.3+).
2. Unzip this project.
3. From the project folder run:
   flutter pub get
   flutter run

## Build notes
- Run `flutter create .` in the project folder if platform folders are absent.
- Ads are intentionally disabled for this test APK. Do not treat this build as monetization-ready.

## Not production-ready yet
- The leaderboard is sample UI only. It is not a global leaderboard.
- A deterministic client-side seed is not anti-cheat. A production competitive game needs a server-authoritative challenge, score validation, rate limits and abuse detection.
- The current score is based on elapsed time. It is suitable for a prototype, not a secure competitive ranking.
- Daily challenge uses UTC date to avoid different challenge dates across time zones.
- No login, cloud sync, rewarded ads, purchases, or production consent flow yet.
