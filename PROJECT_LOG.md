# ResQ — Project Log & Master Tracker

> **Purpose:** Single source of truth for what has been done, what is missing, known weak points, and the step-by-step roadmap for **ResQ** (`resq-flutter`). Keep this file committed in Git so it is never lost and can be shared with any AI or collaborator to resume work immediately.

---

## 1. Current Repository & Workspace Status (Last Verified: 2026-12-09)

- **Workspace Path:** `C:\Projects\resq-flutter` (moved from `OneDrive\Desktop\resq-flutter` on 2026-12-09 for safety)
- **Current Git Branch:** `dev` (branched from `main` `7823b5c`; **Rule:** never push new work directly to `main`—develop on `dev` / feature branches and merge into `main` only after testing)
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
- [x] **Confidential docs moved off public Cloudinary:** Added `SecureStorageService` (`lib/services/secure_storage_service.dart`) + `storage.rules` for private Firebase Storage (`verification_docs/{uid}/...`); `UserVerificationDetailScreen` resolves private paths via `resolveDocumentUrl`. *(Cloud Function short-lived Signed URLs + audit logging still pending for Web Portal.)*
- [ ] **Hardcoded config** (`dk8s78zih` / `resq_preset` in `cloudinary_service.dart`, `serverClientId` in `auth_service.dart`).
- [ ] **Client-side role/status trust:** Enforce RBAC via **Firebase Custom Claims** + **Firestore Security Rules** (`firestore.rules`) so clients cannot self-approve.

### Auth & Onboarding Bugs
- [x] **Citizens unblocked:** Citizens (`role == 'user'`) now get `verificationStatus: 'approved'` immediately in `AuthService.signUp`, `SignupScreen`, `CompleteProfileScreen`, and `AuthWrapper` so SOS works immediately.
- [x] **Unified Google onboarding:** Removed duplicate `_showRoleSelectionDialog` / `_finalizeGoogleSignup` from `LoginScreen`; `AuthWrapper` now routes incomplete profiles directly to `CompleteProfileScreen(user: user)`.
- [x] **Unified document schema & responder category:** `SignupScreen` and `CompleteProfileScreen` both store `documents.certificates` (list) and `CompleteProfileScreen` uses `responderCategories`.
- [x] **Complete `signOut()`:** `AuthService.signOut()` now stops `ResponderLocationService` and signs out of `GoogleSignIn` as well as Firebase Auth.

### Reliability, Concurrency & Offline Edge Cases
- [x] **Transactional accept:** `RequestDetailScreen._acceptRequest` now uses `FirebaseFirestore.instance.runTransaction` checking `status == 'pending'` so two responders cannot overwrite each other.
- [x] **Offline SOS timeout & fallback:** `EmergencyService.submitEmergencyReport` adds cache fallback + timeouts (4s user doc / 6s `.add()`) so offline SOS triggers `triggerFallbackSMS()` instead of hanging.
- [ ] **Manual SMS fallback:** `url_launcher` (`sms:`) only opens the composer draft; does not auto-send.
- [x] **SOS GPS-null fallback:** `HomeScreen._triggerSOS` still submits SOS (`0.0, 0.0`, `'Location unavailable (GPS disabled)'`) if GPS is unavailable.
- [x] **Duplicate rating guard:** `EmergencyService.rateResponder` now checks `rating == null` inside a Firestore transaction.
- [x] **Atomic `totalResolved`:** `RequestDetailScreen._updateStatus` uses a Firestore `batch()` for status + `totalResolved` increment.

### AI & Testing
- [ ] **Weak offline AI:** Static 5-class TFLite + hardcoded text; typo `'laseration'` in `OfflineAIService._getSpecificFirstAid`.
- [x] **Automated test suite (`flutter test`):** Added `test/clinical_triage_test.dart`, `test/theme_provider_test.dart`, and fixed `test/widget_test.dart` (8/8 tests passing).
- [x] **Deterministic ABCDE safety engine & Guest First Aid:** Added `ClinicalTriageService` (`lib/services/clinical_triage_service.dart`) wired into `FirstAidScreen`, plus 1-tap Guest First Aid access on `LoginScreen`.
- [x] **Cloud Functions scaffold:** Added `firebase.json` + `functions/` TypeScript scaffold (`firstAidChatProxy`, `getVerificationDocUrl`, `onEmergencyUpdated`) ready for local Emulator Suite & Blaze deployment.
- [x] **Multi-language translations (`ThemeProvider`):** Expanded `lib/services/theme_provider.dart` (`English`, `සිංහල`, `தமிழ்`) to cover navigation tabs, Settings, Profile, Alerts, First Aid, Responder, and Admin labels, and wired `ThemeProvider` into `MainScaffold`, `SettingsScreen`, `ResponderMainScaffold`, and `AdminMainScaffold`.
- [x] **Aligned `LocationService` & `OfflineAIService`:** Added `verificationStatus == 'approved'` filter to `LocationService` responder queries (ready for `firestore.rules`) and fixed `'laceration'` matching in `OfflineAIService`.
- [ ] **Live `resq-826c0` Firestore rules mismatch:** Active rules (May 18, 2026) have `isApprovedResponder()` checking only `verificationStatus == 'approved'` (without `role == 'emergency_responder'`), plus open `users`/`emergencies`/`chats` read/write holes. Replaced in local `firestore.rules` (pending Cloud Functions + `LocationService` filter alignment before deploy).

---

## 5. Planned Roadmap

- **Phase 1 — Restore & Run Locally**
  - [x] Restore deleted files (`git restore .`) in `C:\Projects\resq-flutter`.
  - [x] Install Flutter SDK & Android Studio/SDK (`36.0.0` + `cmdline-tools` + API 33–36 + NDK `28.2.13676358`).
  - [x] Run `flutter doctor` (green for Android & Chrome) and `flutter pub get`.
  - [x] Verify Android debug build (`flutter build apk --debug` → `build\app\outputs\flutter-apk\app-debug.apk`).
  - [x] Merge `auth-update-04-07` into `main` and push to `origin/main`.
- **Phase 2 — Fix Auth, Security & Critical Bugs (In Progress on `dev`)**
  - [x] Separate Citizen (instant SOS access) vs. Responder (verified) onboarding.
  - [x] Unify `CompleteProfileScreen` + `AuthWrapper` and remove duplicate dialog in `LoginScreen`.
  - [x] Move confidential docs to private Firebase Storage (`SecureStorageService` + `storage.rules`).
  - [x] Fix transactional `_acceptRequest`, atomic `_updateStatus`, duplicate rating guard, offline SOS timeout fallback, GPS-null SOS fallback, and `signOut()`.
  - [x] Authored `firestore.rules` and `firestore.indexes.json` (via `firestore-rules-author`).
  - [ ] Align `LocationService` query (`verificationStatus == 'approved'`), set `admin` Custom Claim, move Gemini + `rating`/`totalResolved`/`ai_evaluations` writes to Firebase Cloud Functions, and deploy rules.
- **Phase 3 — Smarter Storage-Efficient Offline AI Agent (In Progress on `dev`)**
  - [x] Layer 1: Deterministic ABCDE clinical triage engine (`ClinicalTriageService`) + EN/SI/TA red-flag detection (< 5 MB).
  - [x] Layer 2: Upgraded `OfflineAIService` with `< 55%` low-confidence safety fallback, on-device downloaded model support, and `ml_training/train_injury_classifier.py` (MobileNetV3Small + int8 TFLite export).
  - [x] Layer 3 Storage Manager: `OfflineModelManager` + Settings UI for tracking & clearing downloaded AI packs.
  - [ ] Host & test optional downloadable offline LLM pack after clinical validation.
- [ ] **Phase 4 — Companion Web Portal (Hospitals, Police & Admins)**
  - Next.js / React or Flutter Web sharing the same Firebase backend.
  - Institution-backed verification (Hospitals/Police verify their own doctors, nurses, and officers).
  - Live dispatch map, ambulance/responder tracking, and incoming ER triage feed.
- [x] **Phase 5 — Startup & Polish (`SplashPage`)**
  - Custom `SplashPage` (`lib/screens/splash_page.dart`) matching ResQ theme (`#DC2626` / `app logo.png`), running non-blocking startup init (`NotificationService`, `OfflineAIService`) with a `2.5s` timeout fallback so emergency SOS access is never delayed. Verified via `test/splash_page_test.dart`.

---

## 6. Session Log

### 2026-12-13 (23:10 +0530 — on `dev` branch)
- **Phase 5 (`SplashPage`):**
  - Created `lib/screens/splash_page.dart` (pulsing ResQ logo, light/dark `ThemeProvider` support, 900ms min display, 2.5s max timeout for non-blocking `NotificationService` & `OfflineAIService` init).
  - Wired `SplashPage` as `home` in `lib/main.dart` and added `test/splash_page_test.dart`.
- **Phase 4 (Separate Web Portal Repo):** Created `C:\Projects\resq-web-portal` (Next.js + TypeScript + Firebase + Leaflet/OSM) sharing Firebase project `resq-826c0`.

### 2026-12-12 (13:05 +0530 — on `dev` branch)
- **Multi-Responder & Community Bystander Dispatch:**
  - `lib/data/responder_types.dart`: Separated `professionalCategories` (including `Army`) from `Volunteer` / `Other`.
  - `lib/screens/profile_screen.dart`: Added `Community Bystander Helper` opt-in toggle (`isBystanderHelper` on `users/{uid}`).
  - `lib/screens/report_screen.dart` & `lib/services/emergency_service.dart`: Added unit-count presets (`1`, `3`, `5`, `10+ Mass Casualty`), multi-select agency chips, and `Alert Nearby Community Bystanders` toggle (`requiredProfessionals`, `acceptedProfessionalIds`, `acceptedProfessionalCount`, `requiredBystanders`, `requestedCategories`, `alertBystanders`, `dispatchStatus`).
  - `lib/screens/responder/request_detail_screen.dart` & `emergency_requests_screen.dart`: Transactional multi-slot accept (`acceptedProfessionalIds` + `acceptedProfessionalCount`, only setting `status: 'accepted'` / `dispatchStatus: 'filled'` when all requested units accept) and `X/Y units` + agency badges on the feed.
  - `firestore.rules`: Updated via `firestore-rules-author` to validate `isBystanderHelper` and multi-responder slot accounting.

### 2026-12-12 (12:40 +0530 — on `dev` branch)
- **Phase 3 (Offline AI & Training Pipeline):**
  - Added `ml_training/train_injury_classifier.py` + `ml_training/README.md` for training & exporting quantized MobileNetV3Small `.tflite` injury models from labeled image folders.
  - Removed junk `assets/ml/__MACOSX` folder.
  - Added `lib/services/offline_model_manager.dart` (streaming on-demand pack downloads + storage tracking + 1-tap clear) and wired it into `OfflineAIService` & `SettingsScreen`.
  - Upgraded `OfflineAIService` with a `0.55` confidence threshold falling back to deterministic `ClinicalTriageService` ABCDE guidance.

### 2026-12-11 (23:40 +0530 — on `dev` branch)
- **First-Aid Guide Illustrations:** Generated 6 flat-vector medical illustrations (`burn_step4_cover.jpg`, `bleed_step3_bandage.jpg`, `cpr_step3_breathing.jpg`, `fracture_step2_rice.jpg`, `snake_step4_immobilize.jpg`, `recovery_position.jpg`) and wired them into `lib/data/first_aid_guide_data.dart`.

### 2026-12-11 (22:55 +0530 — on `dev` branch)
- **Backup Created:** Tagged and pushed `backup/pre-p0-2026-12-11` on GitHub (`origin`) before P0 work.
- **Safety & Offline AI (`ClinicalTriageService` + Guest Access):**
  - Created `lib/services/clinical_triage_service.dart` (deterministic ABCDE red-flag engine with EN/SI/TA keywords, `1990`/`119` escalation, and zero dosage hallucination).
  - Wired `ClinicalTriageService` into `FirstAidScreen` ahead of `GeminiService` + added Guest First Aid Guides & AI Assistant buttons to `LoginScreen`.
- **SOS Idempotency & Honest Status UX:** Updated `EmergencyService.submitEmergencyReport` with a 30s `idempotencyKey` and honest `"SIGNAL RECEIVED BY RESQ! Searching for nearby responders..."` status message.
- **Automated Tests & Cloud Functions Scaffold:** Added `test/clinical_triage_test.dart`, `test/theme_provider_test.dart`, updated `test/widget_test.dart` (`flutter test`: 8/8 passing), and created `firebase.json` + `functions/` TypeScript scaffold.
- **Verified:** `flutter analyze` (0 errors) and `flutter test` (8/8 passed).

### 2026-12-11 (22:25 +0530 — on `dev` branch)
- **Translations & Rule Alignment:**
  - Expanded `ThemeProvider` (`English`, `සිංහල`, `தமிழ்`) and wired translations into `MainScaffold`, `SettingsScreen`, `ResponderMainScaffold`, and `AdminMainScaffold`.
  - Added `.where('verificationStatus', isEqualTo: 'approved')` to `LocationService.getRespondersNearby` & `getRespondersNearbyStream` to match `firestore.rules`.
  - Fixed `'laceration'` matching in `OfflineAIService._getSpecificFirstAid`.
- **Verified:** `flutter analyze --no-fatal-infos --no-fatal-warnings` passed with 0 errors.

### 2026-12-11 (22:15 +0530 — on `dev` branch)
- **Screen & Lifecycle Polish (tested on `emulator-5554`):**
  - `AuthWrapper`: Skip empty cache-only snapshot to prevent `CompleteProfileScreen` flash for existing users.
  - `CompleteProfileScreen`: Show `COMPLETE PROFILE` for Citizens vs `SUBMIT VERIFICATION` for Responders.
  - `MainScaffold`: Renamed truncated `Emergencies` tab to `Alerts` and added Dark Mode `BottomNavigationBar` background.
  - `ProfileScreen`: Removed dead AppBar edit button (Medical Profile section already has `Edit`).
  - `ResponderHomeScreen`: Stored and canceled `_statusSubscription` in `dispose()`.
  - `ResponderMainScaffold` & `AdminMainScaffold`: Switched to `IndexedStack` so tab state/streams persist.
  - `AdminDashboardScreen`: Wired top-right refresh button to show live-sync confirmation.

### 2026-12-11 (16:20 +0530 — on `dev` branch)
- **Authored `firestore.rules` & `firestore.indexes.json`:** Added strict RBAC, schema validation, state-transition rules for `emergencies`/`chats`, admin-only `ai_evaluations`, and read-only station directories (`hospitals`, `police_stations`, `fire_stations`).

### 2026-12-11 (08:11 +0530 — on `dev` branch)
- **Phase 2A (Auth & Private Storage):**
  - Added `lib/services/secure_storage_service.dart` and `storage.rules` for private `verification_docs/{uid}/...` uploads.
  - Updated `AuthService.signUp` & `signOut`, `AuthWrapper`, `LoginScreen`, `SignupScreen`, `CompleteProfileScreen`, and `UserVerificationDetailScreen`.
- **Phase 2B (Offline SOS & Concurrency):**
  - Updated `RequestDetailScreen` (transactional `_acceptRequest` + batched `_updateStatus`), `EmergencyService` (offline timeouts + transactional `rateResponder`), and `HomeScreen` (GPS-null SOS fallback).
- **Verified:** `flutter analyze --no-fatal-infos --no-fatal-warnings` passed with 0 errors.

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
