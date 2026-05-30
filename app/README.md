# Notes & Test App (MVP)

Flutter app skeleton for:
- Login (mobile/email UI) + profile form (name/city/college/batch)
- Notes folders (free + paid locked)
- Test/MCQ module (correct = green, wrong = red)
- Video lectures: placeholder (pending)
- AI features: placeholder (pending)

## Run

```bash
cd app
flutter pub get
flutter run
```

## Current behavior (demo)

- Login is **local demo** (SharedPreferences).
- Paid notes unlock is **demo switch** (SharedPreferences).
- Notes/Quizzes are **seed data** in code.

## Next steps (production)

### Login with mobile/email (real)

Recommended: **Firebase Auth**
- Phone OTP login
- Email/password (or email link)
- Store profile in Firestore

### Paid notes security + payment gateway (Play Store compliant)

For **digital content** (paid notes), Play Store requires **Google Play Billing** (not Razorpay/UPI inside the app for unlocking content).

Implement:
- `in_app_purchase` products (subscription or one-time)
- Server-side receipt verification (Cloud Functions / your backend)
- Store entitlement in Firestore (per user)
- Protect content with **Firestore/Storage Security Rules** (no client-only locking)

### Video lectures

Add later:
- Streaming (YouTube unlisted / HLS / MP4)
- Same entitlement checks as paid notes

### AI features

Add later:
- Upload notes text/PDF → backend → generate MCQs/short points/diagrams/charts
- Keep prompts + results per user in Firestore

## Play Store release checklist (high level)

- App signing + versioning
- Privacy policy + data safety form
- Firebase + Play Billing tested in internal testing track
- Proguard/R8 + release build (`flutter build appbundle`)

