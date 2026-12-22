# Tap Dodger 0.2 - Competitive prototype

## Included
- Neon arcade visual direction.
- Daily challenge seed derived from UTC date.
- Same pseudo-random obstacle sequence for devices using the same build/date.
- Local personal best, games played, daily best using SharedPreferences.
- Demo leaderboard UI (not connected to a server).
- Google Mobile Ads interstitial integration using Google's official test unit IDs.
- Interstitial is attempted after every third completed run.
- Ads do not grant score or gameplay advantages.

## Run locally
1. Install Flutter stable (Dart 3.3+).
2. Unzip this project.
3. From the project folder run:
   flutter pub get
   flutter run

## Important setup before Android/iOS builds
- Run `flutter create .` in the project folder if platform folders are absent.
- Add the Google Mobile Ads App ID (not ad unit ID) to AndroidManifest.xml:
  `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="YOUR_ANDROID_APP_ID"/>`
- Add `GADApplicationIdentifier` to iOS Runner/Info.plist using your iOS App ID.
- Keep Google's test ad unit IDs during development. Replace with production IDs only after app registration and policy review.
- Complete Google Play / App Store privacy disclosures and consent requirements before serving production ads.

## Not production-ready yet
- The leaderboard is sample UI only. It is not a global leaderboard.
- A deterministic client-side seed is not anti-cheat. A production competitive game needs a server-authoritative challenge, score validation, rate limits and abuse detection.
- The current score is based on elapsed time. It is suitable for a prototype, not a secure competitive ranking.
- Daily challenge uses UTC date to avoid different challenge dates across time zones.
- No login, cloud sync, rewarded ads, purchases, or production consent flow yet.
