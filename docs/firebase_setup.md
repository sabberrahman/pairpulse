# Firebase Setup Guide (From Zero)

## 1. Create Firebase project
1. Open Firebase Console and create a project (for example: `pairpulse-prod`).
2. Enable Google Analytics optionally (recommended).

## 2. Enable products
1. Authentication -> Sign-in method -> enable `Google`.
2. Authentication -> Sign-in method -> enable `Email/Password`.
3. Authentication -> Sign-in method -> enable `Anonymous`.
4. Firestore Database -> create in production mode.
5. Cloud Messaging -> keep enabled (default).
6. Cloud Functions -> enable Blaze plan for scheduled functions.

## 3. Install Firebase CLI + FlutterFire CLI
```bash
npm install -g firebase-tools
flutter pub global activate flutterfire_cli
```

## 4. Login and configure app
```bash
firebase login
cd "/home/company/Documents/github projects/apps/demo_test"
flutterfire configure
```
- Select your Firebase project.
- Select platforms you need (`android`, `ios`, `web` at minimum).
- This updates `lib/firebase_options.dart` with real values.

## 5. Platform-specific steps

### Android
1. In Firebase Console add Android app id (from `android/app/build.gradle.kts` `applicationId`).
2. Download `google-services.json` into `android/app/google-services.json`.
3. Confirm plugin is set (FlutterFire usually auto-updates Gradle files).

### iOS
1. Add iOS app id in Firebase Console.
2. Download `GoogleService-Info.plist` into `ios/Runner/GoogleService-Info.plist`.
3. Open `ios/Runner.xcworkspace`, enable Push Notifications + Background Modes -> Remote notifications.

## 6. Firestore rules
Deploy the included rules file:
```bash
firebase deploy --only firestore:rules
```
Rules file path: `firebase/firestore.rules`.

## 7. Deploy scheduled prompt Cloud Function
```bash
cd firebase/functions
npm install
cd ../..
firebase deploy --only functions
```
Function file: `firebase/functions/index.js`.

## 8. FCM testing
1. Run app on two devices, sign in with two accounts.
2. Pair them using partner code.
3. Send manual prompt with `Send Prompt` FAB.
4. In Firebase Console -> Cloud Messaging, send a test message and include data payload:
```json
{ "pairId": "<PAIR_ID>", "title": "Prompt", "body": "What are you doing?" }
```

## 9. Common issues
- `firebase_options.dart` still has placeholders: run `flutterfire configure` again.
- Google Sign-In fails on Android: add SHA-1/SHA-256 fingerprints in Firebase project settings.
- Google Sign-In fails on web with client ID assertion: this app uses Firebase popup sign-in on web, so ensure Firebase web app is configured and `flutterfire configure` generated real web options.
- No push on iOS: verify APNs key/certificate + capabilities are enabled.
