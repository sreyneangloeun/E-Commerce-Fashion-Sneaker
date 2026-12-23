# Google Sign-In setup (Android)

The app uses `google_sign_in` 7.x (Credential Manager). Firebase is **not** required.
Package name: `com.example.e_commerce` (android/app/build.gradle.kts → applicationId).
Change it to your own id before publishing, and use the same id below.

1. Get your SHA-1 and SHA-256 (debug key):
   `cd android && gradlew signingReport`
   (release APKs built with `flutter build apk --release` are currently signed with the DEBUG key,
   so the debug SHA-1 is the one you need for testing.)
2. Google Cloud Console → APIs & Services → OAuth consent screen: configure it
   (External, add yourself as a test user while in Testing mode).
3. Credentials → Create credentials → OAuth client ID:
   - Type **Android**: package name + SHA-1 from step 1.
   - Type **Web application**: no redirect needed. Copy its **Client ID**.
4. Build with the Web client ID (a public id, not a secret):
   `flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com`
   `flutter build apk --release --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>.apps.googleusercontent.com`
5. The phone needs Google Play services and a Google account.

Without the define, tapping the button shows a dialog explaining what is missing.
Never put a client *secret* or service-account JSON in the app.
