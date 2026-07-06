# PairPulse (Flutter + Firebase)

PairPulse is a 2-person app where connected partners receive periodic prompts (like "What are you doing?") and reply quickly via preset chips or custom text.

## Implemented now
- Google sign-in with Firebase Auth.
- Couple-code entry with anonymous Firebase auth (no Google required).
- Email/password sign-in and sign-up.
- Guest preview mode (no account required).
- One-to-one partner connection via invite code.
- Shared timeline feed in Firestore.
- Custom prompt text + interval + quick replies.
- Local rich notifications (quick actions + text input on Android).
- FCM token sync for push targeting.
- Scheduled Firebase Cloud Function sample for periodic prompts.

## Run locally
1. Install dependencies:
```bash
flutter pub get
```
2. Configure Firebase (important):
```bash
flutterfire configure
```
3. Enable auth providers in Firebase Console:
- Authentication -> Sign-in method -> `Google`
- Authentication -> Sign-in method -> `Email/Password`
- Authentication -> Sign-in method -> `Anonymous`
4. Run app:
```bash
flutter run
```

## Docs
- Firebase setup: `docs/firebase_setup.md`
- Developer guide: `docs/developer_guide.md`
- Firestore rules: `firebase/firestore.rules`
- Scheduled function: `firebase/functions/index.js`
