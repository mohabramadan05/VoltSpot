# VoltSpot — EV Wireless Charging App

A Flutter mobile application for managing electric vehicle (EV) wireless charging sessions, tracking battery health, managing a digital wallet, and finding nearby charging stations.

---

## Features

- **Authentication** — Email/password sign-up and sign-in with biometric (Face ID / fingerprint) login support
- **Dashboard** — Live wallet balance, vehicle battery gauge, active session banner, quick actions, and recent charging history
- **Map** — Browse and filter available charging stations with real-time status
- **Charging Sessions** — Start, pause, resume, and stop wireless or wired charging sessions with a live telemetry view (power output, battery %, temperature, estimated cost)
- **Wallet** — View balance, top up via Fawry, and browse full transaction history
- **Profile** — Edit personal details, manage paired EVs, toggle smart notifications, biometric login, and switch app language (English / Arabic)
- **Localization** — Full English and Arabic support with RTL layout; toggle in the Profile screen

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| Architecture | Clean Architecture |
| State Management | Flutter Riverpod 2.x |
| Navigation | Go Router |
| Backend / Auth | Firebase Authentication |
| Database | Cloud Firestore (real-time streams) |
| File Storage | Firebase Storage |
| Localization | flutter_localizations + custom AppLocalizations delegate |
| Local Auth | local_auth (biometrics) |
| Preferences | shared_preferences |
| HTTP | dio |
| Image Caching | cached_network_image |

---

## Project Structure

```
lib/
├── core/
│   ├── localization/
│   │   └── app_localizations.dart      ← EN/AR strings + delegate
│   ├── network/
│   │   └── firebase_client.dart        ← Firestore collection refs
│   ├── providers/
│   │   └── app_providers.dart          ← All Riverpod providers
│   ├── router/
│   │   └── app_router.dart             ← Go Router configuration
│   ├── services/
│   │   └── biometric_service.dart      ← Face ID / fingerprint helper
│   └── theme/
│       └── app_theme.dart              ← Dark theme + AppColors
│
└── features/
    ├── auth/
    │   ├── data/
    │   │   ├── auth_repository.dart
    │   │   └── user_model.dart
    │   └── presentation/
    │       ├── login_screen.dart
    │       ├── register_screen.dart
    │       └── splash_screen.dart
    │
    ├── dashboard/
    │   ├── data/
    │   │   ├── vehicle_model.dart
    │   │   └── vehicle_repository.dart
    │   └── presentation/
    │       └── dashboard_screen.dart
    │
    ├── home/
    │   └── presentation/
    │       └── home_shell.dart          ← Bottom nav shell
    │
    ├── map/
    │   ├── data/
    │   │   ├── station_model.dart
    │   │   └── station_repository.dart
    │   └── presentation/
    │       ├── map_screen.dart
    │       └── station_detail_screen.dart
    │
    ├── profile/
    │   └── presentation/
    │       ├── profile_screen.dart      ← Language toggle lives here
    │       ├── edit_profile_screen.dart
    │       └── vehicles_screen.dart
    │
    ├── session/
    │   ├── data/
    │   │   ├── session_model.dart
    │   │   └── session_repository.dart
    │   └── presentation/
    │       ├── session_screen.dart
    │       └── session_history_screen.dart
    │
    └── wallet/
        ├── data/
        │   ├── wallet_models.dart
        │   └── wallet_repository.dart
        └── presentation/
            └── wallet_screen.dart
```

---

## Firestore Collections

| Collection | Purpose |
|---|---|
| `users/{uid}` | User profile, wallet balance, membership tier |
| `vehicles/{vehicleId}` | Paired EVs with battery telemetry |
| `stations/{stationId}` | Charging station locations, status, and pricing |
| `sessions/{sessionId}` | Charging session lifecycle and live telemetry |
| `transactions/{txId}` | Wallet debit / top-up / refund records |
| `payment_methods/{methodId}` | Saved payment cards (last 4 digits only) |
| `stations/{id}/reviews/{uid}` | One review per user per station |

> Fields marked "Cloud Functions only" (e.g. `wallet_balance`, `battery_level_pct`) are blocked from direct client writes via Firestore Security Rules.

---

## Riverpod Providers

| Provider | Type | Used in |
|---|---|---|
| `localeProvider` | `StateProvider<Locale>` | Whole app (language toggle) |
| `authStateProvider` | `StreamProvider<User?>` | Router redirect |
| `userStreamProvider` | `StreamProvider<UserModel?>` | Dashboard, Profile |
| `activeVehicleProvider` | `StreamProvider<VehicleModel?>` | Dashboard battery gauge |
| `userVehiclesProvider` | `StreamProvider<List<VehicleModel>>` | Dashboard slider |
| `availableStationsProvider` | `FutureProvider<List<StationModel>>` | Map screen |
| `activeSessionProvider` | `StreamProvider<SessionModel?>` | Session screen |
| `sessionHistoryProvider` | `StreamProvider<List<SessionModel>>` | Dashboard, History |
| `transactionsProvider` | `StreamProvider<List<TransactionModel>>` | Wallet screen |
| `sessionNotifierProvider` | `StateNotifierProvider` | Session actions |

---

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.11
- A Firebase project with **Authentication**, **Firestore**, and **Storage** enabled

### Setup

1. **Clone the repo and install dependencies**
   ```bash
   flutter pub get
   ```

2. **Connect Firebase**
   ```bash
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` and places `google-services.json` in `android/app/`.

3. **Deploy Firestore rules and indexes**
   ```bash
   firebase deploy --only firestore
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Cloud Functions (server-side billing & telemetry)

The following functions need to be deployed in `/functions/` — they are **not** part of the Dart codebase:

| Function | Trigger | Purpose |
|---|---|---|
| `onSessionUpdate` | Firestore write on `sessions/{id}` | Pushes live telemetry every few seconds |
| `onSessionComplete` | Session status → `completed` | Creates transaction, deducts wallet, updates user stats |
| `onTopUp` | HTTPS callable | Processes Fawry / Stripe payment and credits wallet |
| `onVehicleTelemetry` | HTTPS callable | Updates battery level from EV hardware |
| `updateStationStatus` | Scheduled (every 1 min) | Recalculates wait time and availability |
| `updateStationRating` | Firestore write on `reviews` | Recalculates station average rating |

---

## Localization

The app supports **English** (default) and **Arabic** with automatic RTL layout.

- All strings live in [`lib/core/localization/app_localizations.dart`](lib/core/localization/app_localizations.dart)
- The active locale is stored in `localeProvider` (Riverpod `StateProvider`)
- The language toggle is on the **Profile** screen under the **App** section — tap **EN** or **ع** to switch instantly

---

## Architecture Notes

- **Clean Architecture** with `data` (models + repositories) and `presentation` (screens) layers per feature; `domain` folders are reserved for use cases
- **Repository pattern** — all Firestore reads/writes go through typed repository classes, never called directly from UI
- **Real-time streams** — session telemetry, wallet balance, and vehicle battery all use Firestore `snapshots()` streams surfaced via Riverpod `StreamProvider`
- **Security** — sensitive fields (`wallet_balance`, `battery_level_pct`, all transactions) are write-protected at the Firestore rules level; only Cloud Functions can update them