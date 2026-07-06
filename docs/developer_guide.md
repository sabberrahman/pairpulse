# Developer Guide

## Product scope
PairPulse connects exactly 2 users. They exchange periodic prompt notifications and activity updates with:
- Custom prompt text.
- Custom interval (15 to 240 minutes).
- 4-5 quick reply presets.
- Free text updates.

## Stack
- Flutter + Provider.
- Firebase Auth (Google + email/password + anonymous couple-code entry).
- Guest preview mode without account creation.
- Cloud Firestore (users, pairs, activity feed, settings).
- Firebase Cloud Messaging + local notifications for rich interaction.
- Cloud Functions scheduled job for prompt automation.

## Project structure
- `lib/main.dart`: bootstraps Firebase, providers, notification service.
- `lib/repositories/`: Firestore/Auth integration.
- `lib/providers/pair_provider.dart`: app state and use-case orchestration.
- `lib/screens/`: `sign_in`, `connect`, `pair_home` flow.
- `lib/widgets/activity_card.dart`: timeline cell UI.
- `firebase/functions/index.js`: scheduled prompt function.
- `firebase/firestore.rules`: security rules baseline.

## Firestore schema
- `users/{uid}`:
  - `displayName`, `email`, `photoUrl`
  - `partnerCode` (6-char invite code)
  - `partnerId` (nullable)
  - `pairId` (nullable)
  - `fcmToken`

- `pairs/{pairId}`:
  - `members: [uid1, uid2]`
  - `settings.promptText`
  - `settings.promptMinutes`
  - `settings.quickReplies[]`
  - `nextPromptAt`

- `pairs/{pairId}/activity/{activityId}`:
  - `senderId`, `senderName`, `message`, `type`, `createdAt`

## Core flow
1. User can preview the app in guest mode before creating an account.
2. User can continue with Google, email/password, or join immediately with a couple code.
3. Couple-code entry creates an anonymous Firebase session, prepares a user doc, and connects to the partner code directly.
4. Repository validates both users are unpaired and links them in one transaction.
5. Pair stream loads settings and activity feed.
6. Scheduled Cloud Function sends periodic prompt notifications and writes prompt event.
7. User replies via quick chips or raw text box.

## Design notes
- The app now uses a warmer editorial mobile system with `Fraunces` display type, `IBM Plex Sans` body text, textured gradients, and rounded card surfaces.
- Noti actions include quick replies + direct text input on Android.

## Platform notes
- Full live functionality is intended for Android, iOS, and web.
- Native Linux currently runs in preview-only mode because the Firebase/Auth plugins used by this project are not registered for Linux.

## Extension ideas
- Add media replies (photo/audio).
- Add pair streaks + activity analytics.
- Add in-app notification center with read/unread state.
- Add reconnect cooldown and archive history.
