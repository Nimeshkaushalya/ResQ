# ResQ — Project Log & Master Tracker

> **Purpose:** Single source of truth for what has been done, what is missing, known weak points, and the step-by-step roadmap for **ResQ** (`resq-flutter`). Keep this file committed in Git so it is never lost and can be shared with any AI or collaborator to resume work immediately.

---

## 1. Current Repository & Workspace Status (Last Verified: 2026-12-09)

- **Workspace Path:** `C:\Projects\resq-flutter` (moved from `OneDrive\Desktop\resq-flutter` on 2026-12-09 for safety)
- **Current Git Branch:** `main` (merged `auth-update-04-07` into `main` and pushed to `origin/main`)
- **Latest Code Commit:** `01088b7` — *Fix offline AI normalization and clean up codebase comments* (`2026-05-17 13:45:52 +0530` by `Nimeshkaushalya`)
- **Comparison with `main` / `dev`:** `auth-update-04-07` is **4 commits ahead** of `main` (`e9a8119`, `2026-04-25`).
- **Working Tree Status:** `lib/`, `ios/`, `web/`, and `test/` were restored from `HEAD` (`01088b7`) in `C:\Projects\resq-flutter`. Only `PROJECT_LOG.md` is untracked (`??`) and ready to commit.
- **External Drive Check (`E:\zoro 1`):**
  - `E:\zoro 1\yt\resq-flutter`: Identical copy to current workspace (`auth-update-04-07`, `01088b7`, same missing `lib/`/`ios/`/`web/`/`test/`).
  - `E:\zoro 1\2433855_code\2433855-thesis\2433855-Artefact\ResQ`: Older April 25, 2026 thesis snapshot (has `lib/` on disk).

---

## 2. PC Environment Status (After PC Reset)

| Tool | Status | Notes |
| :--- | :--- | :--- |
| **Git** | Installed (`2.56.0.windows.4`) | Ready |
| **VS Code** | Installed | Ready |
| **Node.js** | Installed (`v26.13.1`) | Ready (for Firebase CLI & Web Portal) |
| **Java (Temurin OpenJDK)** | Installed (`21.0.13.1`) | Ready (for Android Gradle builds) |
| **Flutter SDK** | Installed (`3.47.9` / `3.50.2`, Dart `3.14.2`) | Installed to `C:\src\flutter` and added to User PATH |
| **Android Studio + SDK** | Installed (`2026.2.3.6`, SDK `36.0.0`) | `cmdline-tools` & licenses verified via `flutter doctor` |
| **Firebase CLI** | Installed | Installed globally via `npm.cmd install -g firebase-tools` |
| **VS Code Flutter Ext** | Installed (`dart-code.flutter` `v3.146.0`) | Ready |

---

## 3. Complete App Capabilities & Architecture (As Built in `01088b7`)

**ResQ** is an AI-powered emergency response and first-aid Flutter app connecting **Citizens**, **Emergency Responders**, and **Administrators** in real time via Firebase.

### A. User Roles & Capabilities
1. **Citizens (Victims)**
   - **One-Tap / Hold-for-SOS (`home_screen.dart`):** Press-and-hold SOS button fetches GPS coordinates + reverse-geocoded street address (`LocationService`), creates a `pending` emergency (`RESQ-XXXXXX`), and attempts an SMS fallback (`url_launcher`) to the user's saved emergency contact.
   - **Detailed Incident Reporting (`report_screen.dart`, `my_reports_screen.dart`):** Submit emergency type, description, photos/videos (Cloudinary), optional preferred responder, and AI summary; track status (`pending` → `accepted` → `on_the_way` → `arrived` → `resolved` / `cancelled`) and rate responders post-incident.
   - **Live Responder & Nearby Maps (`live_responders_map_screen.dart`, `nearby_map_screen.dart`):** View active responders on OpenStreetMap (`flutter_map`) and search nearby emergency places (`PlacesService`).
   - **Hybrid AI First Aid (`first_aid_screen.dart`, `photo_analysis_screen.dart`, `first_aid_guide_screen.dart`, `first_aid_detail_screen.dart`):**
     - **Online AI (`GeminiService`, `AiChatService`):** Conversational first-aid chat, responder incident triage summaries, and injury photo analysis (`gemini-flash-latest`).
     - **Offline AI (`OfflineAIService`):** On-device TensorFlow Lite (`assets/ml/model.tflite` + `labels.txt`) 224×224 injury classifier mapped to offline first-aid steps.
     - **Voice-Enabled First-Aid Guides (`SpeechService`, `first_aid_guide_data.dart`):** Searchable offline first-aid reference guides with speech-to-text.
   - **Real-Time Chat & Notifications (`chat_screen.dart`, `notifications_screen.dart`):** Text + photo/video chat with assigned responder; push/local alerts via FCM (`NotificationService`).
   - **Profile, Theme & Language (`profile_screen.dart`, `settings_screen.dart`, `theme_provider.dart`):** Light/dark theme, localization helpers, medical profile, and emergency contacts.

2. **Emergency Responders (`lib/screens/responder/`)**
   - **Verification Gate (`pending_approval_screen.dart`, `rejected_screen.dart`):** Responders submit NIC + service category (`responder_types.dart`) + certificate and await admin approval.
   - **Live Availability & GPS Broadcasting (`responder_home_screen.dart`, `ResponderLocationService`):** Toggle online/available status; streams GPS updates every 50m to `users/{uid}.currentLocation`.
   - **Emergency Feed & Dispatch (`emergency_requests_screen.dart`, `request_detail_screen.dart`, `my_accepted_requests_screen.dart`):** View incoming requests with distance (`responder_with_distance.dart`), accept requests, view victim medical profile, update response lifecycle (`on_the_way` → `arrived` → `resolved`), and chat with victims.

3. **Administrators (`lib/screens/admin/`)**
   - **Admin Dashboard (`admin_main_scaffold.dart`, `admin_dashboard_screen.dart`):** Platform overview, online responders (`online_responders_screen.dart`), all users (`all_users_screen.dart`), and emergency logs (`emergency_logs_screen.dart`).
   - **Account Verification (`pending_approvals_screen.dart`, `user_verification_detail_screen.dart`):** Inspect submitted NIC/certificates and approve or reject accounts.
   - **AI Metrics (`ai_metrics_screen.dart`, `AiMetricsService`, `ai_evaluation_record.dart`):** Track and evaluate AI triage/classification accuracy.

### B. Firebase Collections & External Services
- **Firestore Collections:** `users` (profiles, roles, `verificationStatus`, `fcmToken`, `currentLocation`, `rating`, `totalResolved`), `emergencies` (`orderId`, `status`, coordinates, `mediaUrls`, `aiAnalysis`, `responderId`, `rating`), `chats` + `chats/{id}/messages`.
- **External Integrations:** Firebase Auth (Email/Password + Google Sign-In), Cloud Firestore (offline persistence enabled), Firebase Cloud Messaging + `flutter_local_notifications`, Google Generative AI (`GEMINI_API_KEY` in `.env`), Cloudinary (`cloudinary_public`), OpenStreetMap (`flutter_map`).

### C. Key Files Map
- **Entry & Auth:** `lib/main.dart`, `lib/screens/auth_wrapper.dart`, `lib/screens/login_screen.dart`, `lib/screens/signup_screen.dart`, `lib/screens/complete_profile_screen.dart`
- **Services (`lib/services/`):** `auth_service.dart`, `emergency_service.dart`, `gemini_service.dart`, `offline_ai_service.dart`, `ai_chat_service.dart`, `ai_metrics_service.dart`, `chat_service.dart`, `cloudinary_service.dart`, `connectivity_service.dart`, `location_service.dart`, `responder_location_service.dart`, `notification_service.dart`, `places_service.dart`, `speech_service.dart`, `theme_provider.dart`
- **Models & Data:** `lib/types.dart`, `lib/models/{chat,chat_message,ai_evaluation_record,responder_with_distance}.dart`, `lib/data/{first_aid_guide_data,responder_types}.dart`

---

## 4. Known Weak Points & Missing Pieces

### Security & Privacy
- [ ] **`.env` bundled in app assets** (`pubspec.yaml` includes `.env` -> `GEMINI_API_KEY` extractable from APK). Move Gemini calls to Cloud Functions.
- [ ] **Confidential docs on public Cloudinary** (`CloudinaryService` uses public `resq_preset`). Move NICs, licenses, and certificates to **private Firebase Storage** with Cloud Function short-lived **Signed URLs** and audit logging.
- [ ] **Hardcoded config** (`dk8s78zih` / `resq_preset` in `cloudinary_service.dart`, `serverClientId` in `auth_service.dart`).
- [ ] **Client-side role/status trust:** Enforce RBAC via **Firebase Custom Claims** + **Firestore Security Rules** so clients cannot self-approve.

### Auth & Onboarding Bugs
- [ ] **Citizens blocked on `pending`:** `SignupScreen` & `CompleteProfileScreen` set `verificationStatus: 'pending'` for citizens too, blocking SOS access. Citizens should be active immediately; only responders/doctors/police require verification.
- [ ] **Duplicate Google onboarding:** Both `LoginScreen._showRoleSelectionDialog` and `CompleteProfileScreen` exist; `AuthWrapper` gets stuck on `"Connecting to ResQ..."` if `users/{uid}` doesn't exist yet.
- [ ] **Inconsistent document schema:** `SignupScreen` saves `documents.certificate` (string) while `CompleteProfileScreen` saves `documents.certificates` (list).
- [ ] **Incomplete `signOut()`:** Does not sign out of `GoogleSignIn` or stop `ResponderLocationService`.

### Reliability, Concurrency & Offline Edge Cases
- [ ] **Race condition on accept:** `RequestDetailScreen._acceptRequest` uses `.update()` instead of a Firestore transaction (two responders can overwrite each other).
- [ ] **Offline SOS hang:** Firestore `persistenceEnabled: true` causes `.add()` to wait indefinitely offline instead of throwing into the `catch` block for SMS fallback.
- [ ] **Manual SMS fallback:** `url_launcher` (`sms:`) only opens the composer draft; does not auto-send.
- [ ] **Silent SOS failure if GPS is null:** `HomeScreen._triggerSOS` does nothing if `getCurrentLocation()` returns `null`.
- [ ] **Duplicate rating bug:** `EmergencyService.rateResponder` allows rating the same emergency multiple times.
- [ ] **Non-atomic `totalResolved`:** Status update and `totalResolved` increment are separate writes.

### AI & Testing
- [ ] **Weak offline AI:** Static 5-class TFLite + hardcoded text; typo `'laseration'` in `OfflineAIService._getSpecificFirstAid`.
- [ ] **Zero test coverage:** `test/widget_test.dart` only has a broken default smoke test.

---

## 5. Planned Roadmap

- **Phase 1 — Restore & Run Locally**
  - [x] Restore deleted files (`git restore .`) in `C:\Projects\resq-flutter`.
  - [x] Install Flutter SDK & Android Studio/SDK (`36.0.0` + `cmdline-tools` + API 33–36 + NDK `28.2.13676358`).
  - [x] Run `flutter doctor` (green for Android & Chrome) and `flutter pub get`.
  - [x] Verify Android debug build (`flutter build apk --debug` → `build\app\outputs\flutter-apk\app-debug.apk`).
  - [x] Merge `auth-update-04-07` into `main` and push to `origin/main`.
- [ ] **Phase 2 — Fix Auth, Security & Critical Bugs**
  - Separate Citizen (instant access) vs. Responder/Doctor/Police (verified) onboarding.
  - Unify `CompleteProfileScreen` + `AuthWrapper`.
  - Move confidential docs to private Firebase Storage + Signed URLs + Firestore Security Rules + Custom Claims.
  - Move Gemini API key to Firebase Cloud Functions.
  - Fix transactional `_acceptRequest`, offline SOS fallback, and `signOut()`.
- [ ] **Phase 3 — Smarter Storage-Efficient Offline AI Agent**
  - Layer 1: Deterministic ABCDE clinical triage engine + local SQLite/JSON WHO/Red Cross protocols (< 5 MB).
  - Layer 2: Quantized int8 TFLite injury classifier (~5–15 MB).
  - Layer 3: Optional downloadable offline LLM pack (e.g., quantized Gemma 2B / Llama 3.2 1B via MediaPipe) with delete/manage option in Settings.
- [ ] **Phase 4 — Companion Web Portal (Hospitals, Police & Admins)**
  - Next.js / React or Flutter Web sharing the same Firebase backend.
  - Institution-backed verification (Hospitals/Police verify their own doctors, nurses, and officers).
  - Live dispatch map, ambulance/responder tracking, and incoming ER triage feed.

---

## 6. Session Log

### 2026-12-11 (00:25–00:45 +0530)
- **Expanded `PROJECT_LOG.md`** with full app capabilities, user roles, Firebase collections, and file map.
- **Added AI instruction files:** `CLAUDE.md`, `AGENTS.md`, and `.github/copilot-instructions.md` requiring any AI to read and update `PROJECT_LOG.md`.
- **Merged & pushed `auth-update-04-07` → `origin/main`:** May 2026 commits (`01088b7`) are now on `main`.
- **Configured Flutter JDK:** Set `flutter config --jdk-dir` to OpenJDK 21 (`C:\Program Files\Eclipse Adoptium\jdk-21.0.13.10002-hotspot`) to fix Gradle 8.14 / Java 25 incompatibility.
- **Verified Android debug build (`flutter build apk --debug`):** Successfully built `build\app\outputs\flutter-apk\app-debug.apk` using Flutter `3.47.9` after:
  - Migrating `lucide_icons` (`0.257.0`) → `lucide_icons_flutter` (`^4.0.5`) across `lib/` and replacing `LucideIcons.chrome` with `Icons.g_mobiledata` in `lib/screens/login_screen.dart`.
  - Aligning `:tflite_flutter` Kotlin `jvmTarget` to `JVM_11` in `android/build.gradle.kts`.
- **Pending:** Launch on `Medium_Phone_API_37.0` (or physical Android device) and begin Phase 2 (Auth, Security & Offline SOS fixes).

### 2026-12-10 (00:38–00:55 +0530)
- **Installed Flutter SDK (`3.50.2`, Dart `3.14.2`):** Extracted to `C:\src\flutter` and added `C:\src\flutter\bin` to User `PATH`.
- **Installed Firebase CLI:** Installed globally via `npm.cmd install -g firebase-tools`.
- **Verified VS Code Extension:** `dart-code.flutter` `v3.146.0` is already installed.
- **Ran `flutter pub get`:** Succeeded in `C:\Projects\resq-flutter` (updated 6 dependencies).
- **Android Studio (`2026.2.3.6`) & Android SDK (`36.0.0`):** Installed with `cmdline-tools`; `flutter doctor` passed for Flutter, Android toolchain, Chrome, Connected devices, and Network resources.

### 2026-12-09
- **Checked Git history:** Confirmed latest branch is `auth-update-04-07` (`01088b7`, `2026-05-17`), 4 commits ahead of `main` (`e9a8119`).
- **Analyzed codebase (`HEAD`):** Documented all 6 main flows and identified security, auth, concurrency, offline SOS, and AI weak points.
- **Checked external drive (`E:\zoro 1`):** Found `E:\zoro 1\yt\resq-flutter` (same as current workspace) and `E:\zoro 1\2433855_code\2433855-thesis\2433855-Artefact\ResQ` (older April 25 thesis snapshot).
- **Checked PC tools:** Confirmed Git `2.56.0`, VS Code, Node.js `v26.13.1`, and Java `21.0.13.1` are installed; Flutter SDK is missing.
- **Copied & restored project to `C:\Projects\resq-flutter`:** Ran `git restore .` so `lib/`, `ios/`, `web/`, and `test/` are now back on disk and safe from OneDrive sync deletions.
- **Created `PROJECT_LOG.md`** to track all progress, decisions, and pending tasks.
