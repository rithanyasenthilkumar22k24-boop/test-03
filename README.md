# Furry Adopt

A cross-platform **Dog Adoption** application built with **Flutter**, targeting **Android** and **Chrome Web**, designed with a clean architecture, Material 3 responsive UI, multi-user authentication, real-time Cloud Firestore integration, Firebase Storage, and adoption request notifications.

- **App Name:** Furry Adopt
- **Package / Application ID:** `com.furryadopt.app`
- **Developer:** Rithanya
- **Repository:** [github.com/rithanyasenthilkumar22k24-boop/test-03](https://github.com/rithanyasenthilkumar22k24-boop/test-03)

---

## Features

- **Welcome & Onboarding:** Responsive welcome screen with feature highlights and direct access to Explore Dogs, Sign In, and Registration.
- **Authentication & Session Management:**
  - User Registration (full name, email, phone number, password, confirm password, visibility toggles, and validation)
  - Secure Login with Forgot Password flow, Logout, and session restoration
  - Firebase Authentication integration with mapped error messages and graceful local fallback
- **User Profile Management:** Profile photo, name, email, phone number, and address with Edit Profile & image upload support (`user_photos/{userId}/`).
- **Dynamic Dog Listings & Details:**
  - Dog cards with image headers, availability badge (`Available` / `Adopted`), breed, age, gender, size, location, and vaccination icon
  - Detailed dog profile page with multi-image carousel, vaccination info, health info, description, **Add to Favorites**, and **Adopt Now**
- **Search & Multi-Criteria Filters:** Search by name, breed, or location; filter by age, gender, breed, and availability; one-tap **Clear Filters** and empty state handling.
- **Per-User Favorites:** Add/remove favorites isolated per authenticated user and synchronized via Firestore (`users/{userId}/favorites/{dogId}`).
- **Adoption Application & Request Tracking:**
  - Full validated application form (applicant details, living environment, previous pet experience, reason for adoption)
  - Unique `REQ-` request IDs, status tracking (`Pending`, `Approved`, `Rejected`), request history view, and duplicate active-request prevention
- **Notifications:** Adoption request submission and status-update alerts, unread badge, mark-all-read, delete, Android `POST_NOTIFICATIONS` permission, and Firebase Cloud Messaging (FCM) wiring.
- **Secure Admin Dashboard:** Role-verified administrator dashboard (`Statistics`, `Dogs`, `Requests` tabs) supporting add/edit/remove dogs, image uploads, availability toggles, request approve/reject actions, and live adoption statistics.
- **Responsive Design:** Adapts cleanly between Android/mobile (`NavigationBar`) and Chrome desktop/tablet (`NavigationRail`) with Material 3 light & dark themes.

---

## Technologies

| Layer | Technology |
|---|---|
| **Framework** | Flutter `3.50.4` (stable), Dart `3.14.4` |
| **UI System** | Material 3 (`material_ui`), Light & Dark themes |
| **Backend & Cloud** | Firebase (`firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `firebase_messaging`) |
| **Media** | `image_picker` |
| **Build & Toolchain** | Android SDK `36.0.0`, Gradle `9.5.0`, OpenJDK `25.0.4.1`, Flutter Web (Chrome / Wasm-ready) |
| **Testing** | `flutter_test` (22 unit & widget tests across 7 files) |

---

## Application Flowchart

```mermaid
flowchart TD
    A[Welcome Screen] --> B[Sign In]
    A --> C[Create Account]
    A --> D[Main Shell]
    B --> D
    C --> D

    D --> E[Home]
    D --> F[Explore Dogs]
    D --> G[Favorites]
    D --> H[Adoption Requests]
    D --> I[Profile]

    E --> F
    F --> J[Dog Details]
    G --> J
    J -->|Add / Remove| G
    J -->|Adopt Now| K[Adoption Application Form]
    K -->|Unique REQ-ID & Validation| H
    K -->|Notification| L[Notifications]

    I --> M[Edit Profile & Photo Upload]
    I --> N[Settings & Theme / Permissions]
    I --> O[Admin Dashboard]
    D --> L
    D --> N
    D --> O

    O -->|Role Check: isAdmin| P[Statistics / Manage Dogs / Review Requests]
    P -->|Approve / Reject| H
    P -->|Status Alert| L
```

---

## Project Structure (`Source-Code/lib/`)

```text
lib/
├── main.dart                     # App entry point, providers, and named routes
├── admin/                        # AdminDashboardScreen & AdminService
├── authentication/               # AuthService, LoginScreen, RegisterScreen
├── firebase/                     # FirebaseConfig (Core, Firestore, Messaging)
├── models/                       # DogModel, UserModel, AdoptionRequestModel, NotificationModel
├── providers/                    # Dog, Adoption, Auth, Notification, Theme providers
├── screens/                      # Welcome, MainShell, Home, Explore, Detail, Favorites,
│                                 # Application, Requests, Profile, EditProfile, Notifications, Settings
├── services/                     # Dog, Adoption, Favorites, UserProfile, Notification, Storage services
├── utilities/                    # AppTheme, AppRoutes, AppConstants, Validators
└── widgets/                      # DogCard, EmptyStateWidget
```

---

## Installation & Build Instructions

### Prerequisites
- Flutter SDK (`3.50.4` or compatible)
- Android SDK & Android Studio JBR (for Android APK builds)
- Google Chrome (for Web testing)

### 1. Install Dependencies
```powershell
cd Source-Code
flutter pub get
```

### 2. Run Locally
```powershell
# Chrome Web
flutter run -d chrome --web-port=8080

# Android device / emulator
flutter run
```

### 3. Run Analysis & Automated Tests
```powershell
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

### 4. Build Production Outputs
```powershell
# Signed Android Release APK -> build/app/outputs/flutter-apk/app-release.apk
flutter build apk --release

# Production Flutter Web -> build/web/
flutter build web --release
```

> **Note on Android Signing:** Release signing reads `android/key.properties` and a local keystore (`android/app/upload-keystore.jks`). Both are gitignored and must never be committed or exposed publicly.

---

## Firebase Documentation

### Collections (`firestore.rules`)
- **`users/{userId}`** — Owner read/create/update (blocks `isAdmin` self-elevation and deletes); admin read.
- **`users/{userId}/favorites/{dogId}`** — Owner-only read/write synced across Android and Web.
- **`dogs/{dogId}`** — Authenticated read; admin-only write.
- **`adoption_requests/{requestId}`** — Authenticated users can create `pending` requests for themselves and read their own; admin-only update/delete.
- **`notifications/{notificationId}`** — Recipient or admin read/update/delete; admin or self create.
- **Default Rule:** Explicit deny-all (`allow read, write: if false;`) on all unmatched paths.

### Storage Rules (`storage.rules`)
- **`dog_images/{imageId}`** — Authenticated read; admin-only image writes (`< 5 MB`, `image/*`).
- **`user_photos/{userId}/{allPaths=**}`** — Authenticated read; owner-only image writes (`< 5 MB`, `image/*`).
- **Default Rule:** Explicit deny-all on all unmatched paths.

### Linking Your Live Firebase Project
This repository includes `firebase.json`, `firestore.rules`, `storage.rules`, and graceful local fallbacks so analysis, tests, and builds work offline. To connect a live Firebase project for Android & Web:

```powershell
# 1. Authenticate Firebase CLI
firebase.cmd login

# 2. Generate lib/firebase_options.dart and android/app/google-services.json
cd Source-Code
flutterfire configure --platforms=android,web

# 3. Deploy security rules
firebase deploy --only firestore:rules,storage
```

---

## Verification Status

| Check | Status | Notes |
|---|---|---|
| `flutter analyze --fatal-infos --fatal-warnings` | **PASS** | 0 issues |
| `flutter test` | **PASS** | 22/22 passed |
| `flutter build apk --release` | **PASS** | `Source-Code/build/app/outputs/flutter-apk/app-release.apk` (`52.19 MB`) |
| `flutter build web --release` | **PASS** | `Source-Code/build/web` (`40.91 MB`, Wasm dry run succeeded) |
| Live Firebase Auth / Firestore / Storage / FCM | **Pending auth** | Requires `firebase login` + `flutterfire configure` |
