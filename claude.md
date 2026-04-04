# VoltSpot — Firebase Backend Summary

> Flutter · Clean Architecture · Riverpod · Firebase

---

## Stack

| Layer | Technology |
|---|---|
| Auth | Firebase Authentication (email/password, Google, Apple, Face ID) |
| Database | Cloud Firestore |
| Storage | Firebase Storage (profile photos, station images) |
| Live data | Firestore real-time streams (sessions, vehicle battery) |
| Server logic | Cloud Functions (finalize billing, update wallet, update telemetry) |
| Rules | Firestore Security Rules + composite indexes |

---

## Project File Placement

```
lib/
├── core/
│   └── network/
│       └── firebase_client.dart        ← FirebaseClient (collection refs)
│
└── features/
    ├── auth/
    │   └── data/
    │       ├── user_model.dart
    │       └── auth_repository.dart
    │
    ├── dashboard/
    │   └── data/
    │       ├── vehicle_model.dart
    │       └── vehicle_repository.dart
    │
    ├── map/
    │   └── data/
    │       ├── station_model.dart
    │       └── station_repository.dart
    │
    ├── session/
    │   └── data/
    │       ├── session_model.dart
    │       └── session_repository.dart
    │
    └── wallet/
        └── data/
            ├── wallet_models.dart      ← TransactionModel + PaymentMethodModel
            └── wallet_repository.dart

firestore.rules                         ← deploy with: firebase deploy --only firestore
firestore.indexes.json                  ← deploy with: firebase deploy --only firestore
```

---

## Collections Overview

| Collection | Documents | Written by |
|---|---|---|
| `users` | One per registered user | Client (profile fields only) |
| `vehicles` | One per paired EV | Client |
| `stations` | One per charging pad | Cloud Functions / Admin SDK |
| `sessions` | One per charging session | Client (start/pause/cancel) + Cloud Functions (telemetry) |
| `transactions` | One per wallet event | Cloud Functions only |
| `payment_methods` | One per saved card | Client (last 4 digits only) |
| `stations/{id}/reviews` | One per user per station | Client |

---

## Collection Schemas

### `users/{uid}`
```
uid                   string      "xKf3mZ9aLqR0vBnT8eYw"
display_name          string      "Mohamed Ashraf"
email                 string      "mohamed@voltspot.io"
phone                 string?     "+20 100 123 4567"
photo_url             string?     "https://storage.googleapis.com/..."
airx_id               string      "tesla_bolt_99"
wallet_balance        number      250.75          ← Cloud Functions only
auto_refill_enabled   boolean     true
total_sessions        number      342             ← Cloud Functions only
total_kwh_used        number      1200.4          ← Cloud Functions only
membership_tier       string      "FREE|PRO|GOLD" ← Cloud Functions only
dark_mode             boolean     true
smart_notifications   boolean     true
biometric_login       boolean     true
language              string      "en"
created_at            timestamp
last_login_at         timestamp
```

### `vehicles/{vehicleId}`
```
vehicle_id            string      "vhcl_A1B2C3"
user_id               string      FK → users
airx_id               string      "tesla_bolt_99"
make                  string      "Tesla"
model                 string      "Model 3"
year                  number      2023
battery_capacity_kwh  number      75.0
battery_level_pct     number      78              ← Cloud Functions only
battery_health_pct    number      98.4            ← Cloud Functions only
range_km              number      342             ← Cloud Functions only
is_active             boolean     true
paired_at             timestamp
last_updated_at       timestamp
```

### `stations/{stationId}`
```
station_id            string      "cairo-nasr-city-01"
name                  string      "Cairo Station - Nasr City"
address               string      "422 Downtown Blvd, Zone A"
location              GeoPoint    { lat: 30.0626, lng: 31.3298 }
status                string      "available|busy|offline"
power_kw              number      50
charging_type         string      "wireless|wired"
price_per_kwh         number      3.0
idle_fee_per_min      number      5.0
service_tax_pct       number      14
uptime_pct            number      98
wait_minutes          number      15
image_url             string?
avg_rating            number      4.8
review_count          number      24
```

### `stations/{stationId}/reviews/{uid}`
```
review_id             string      (= user uid, one review per user)
user_id               string      FK → users
user_name             string      "Sarah Jenkins"
rating                number      4.8
comment               string      "Best wireless station in the city."
created_at            timestamp
```

### `sessions/{sessionId}`
```
session_id            string      "sess_2025112701"
user_id               string      FK → users
station_id            string      FK → stations
vehicle_id            string      FK → vehicles
status                string      "active|paused|completed|cancelled"
charging_mode         string      "eco|normal|fast"
battery_start_pct     number      45
battery_current_pct   number      78              ← Cloud Functions (telemetry)
battery_temp_c        number      34              ← Cloud Functions (telemetry)
power_kw              number      12.4            ← Cloud Functions (telemetry)
max_pad_output_kw     number      15
energy_delivered_kwh  number      24.2            ← Cloud Functions (telemetry)
cost_so_far_egp       number      18.40           ← Cloud Functions (telemetry)
session_fee_egp       number      5.00
estimated_total_egp   number      65.50           ← Cloud Functions (telemetry)
rate_per_kwh_egp      number      2.5
minutes_remaining     number      42              ← Cloud Functions (telemetry)
elapsed_seconds       number      4440            ← Cloud Functions (telemetry)
started_at            timestamp
ended_at              timestamp?  null while active
```

### `transactions/{transactionId}`
```
transaction_id        string      "txn_20251127001"
user_id               string      FK → users
session_id            string?     FK → sessions (null for top-ups)
type                  string      "charge|topup|refund"
amount_egp            number      -22.00  (negative=debit, positive=credit)
energy_kwh            number?     12.5
station_name          string?     "Wireless - Home Pad"
energy_fee_egp        number?     18.75
service_fee_egp       number?     2.00
tax_egp               number?     1.25
duration_minutes      number?     135
payment_method        string      "visa_4532"
status                string      "pending|completed|failed"
created_at            timestamp
```

### `payment_methods/{methodId}`
```
method_id             string      "pm_visa4532"
user_id               string      FK → users
brand                 string      "visa|mastercard|fawry"
last_four             string      "4532"          ← never store full card number
is_default            boolean     true
added_at              timestamp
```

---

## Security Rules — Key Decisions

| Rule | Reason |
|---|---|
| `wallet_balance`, `total_sessions`, `total_kwh_used`, `membership_tier` are blocked from client writes | Only Cloud Functions update these after a session ends or top-up completes |
| `battery_level_pct`, `battery_health_pct`, `range_km` are blocked from client writes | Live telemetry pushed by Cloud Functions only |
| Session client updates limited to `status`, `charging_mode`, `ended_at` | Prevents users from manipulating cost or energy fields |
| All `transactions` writes blocked from client | Billing is server-side only |
| All `stations` writes blocked from client | Station data managed via Admin SDK |
| `reviews/{reviewId}` where `reviewId == request.auth.uid` | Enforces one review per user per station at the rules level |
| `payment_methods` client update limited to `is_default` only | Prevents tampering with card brand or last four |

Deploy with:
```bash
firebase deploy --only firestore
```

---

## Composite Indexes

| Collection | Fields | Use case |
|---|---|---|
| `sessions` | `user_id` ASC · `status` ASC · `started_at` DESC | Active session lookup |
| `sessions` | `user_id` ASC · `started_at` DESC | Session history |
| `transactions` | `user_id` ASC · `created_at` DESC | Wallet screen |
| `transactions` | `user_id` ASC · `type` ASC · `created_at` DESC | Filter by type |
| `vehicles` | `user_id` ASC · `is_active` ASC | Active vehicle |
| `payment_methods` | `user_id` ASC · `is_default` DESC | Default card first |
| `stations` | `status` ASC · `power_kw` DESC | Map filter |
| `reviews` (collection group) | `rating` DESC · `created_at` DESC | Station detail |

---

## Riverpod Providers

| Provider | Type | Used in |
|---|---|---|
| `userStreamProvider` | `StreamProvider<UserModel?>` | Profile, Dashboard |
| `activeVehicleProvider` | `StreamProvider<VehicleModel?>` | Dashboard battery gauge |
| `availableStationsProvider` | `FutureProvider<List<StationModel>>` | Map screen |
| `stationDetailProvider(id)` | `StreamProvider.family` | Station detail screen |
| `stationReviewsProvider(id)` | `FutureProvider.family` | Station detail reviews |
| `activeSessionProvider` | `StreamProvider<SessionModel?>` | Session screen (live) |
| `sessionHistoryProvider` | `FutureProvider<List<SessionModel>>` | Dashboard recent activity |
| `transactionsProvider` | `StreamProvider<List<TransactionModel>>` | Wallet screen |
| `paymentMethodsProvider` | `FutureProvider<List<PaymentMethodModel>>` | Wallet / Profile |
| `sessionNotifierProvider` | `StateNotifierProvider` | Session actions (pause/stop/mode) |

---

## Cloud Functions — What You Still Need to Build

These are **not** in the Dart code because they run server-side. Create them in `/functions/index.js` or `/functions/src/`.

| Function | Trigger | What it does |
|---|---|---|
| `onSessionUpdate` | Firestore write on `sessions/{id}` | Pushes live telemetry (power, kWh, cost, battery %) every few seconds |
| `onSessionComplete` | `sessions/{id}` status → `completed` | Creates `transactions` doc, deducts `wallet_balance`, increments `total_sessions` and `total_kwh_used` on `users` |
| `onTopUp` | HTTPS callable | Processes payment via Fawry/Stripe, credits `wallet_balance`, creates `transactions` doc |
| `onVehicleTelemetry` | HTTPS callable (from EV hardware) | Updates `battery_level_pct`, `health`, `range_km` on `vehicles` |
| `updateStationStatus` | Scheduled (every 1 min) | Recalculates `wait_minutes` and `status` on `stations` based on active sessions |
| `updateStationRating` | Firestore write on `reviews` subcollection | Recalculates `avg_rating` and `review_count` on parent `stations` doc |

---

## pubspec.yaml Dependencies

```yaml
dependencies:
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  cloud_firestore: ^5.0.0
  firebase_storage: ^12.0.0
  flutter_riverpod: ^2.5.0
  go_router: ^14.0.0
  dio: ^5.4.0
```

---

## Quick Start Checklist

- [ ] `flutterfire configure` — connects Firebase project and generates `firebase_options.dart`
- [ ] `firebase deploy --only firestore` — deploys rules and indexes
- [ ] Copy model files into matching `features/*/data/` folders
- [ ] Copy `repositories.dart` and split per feature if preferred
- [ ] Copy `providers.dart` into `features/*/domain/`
- [ ] Initialize Firebase in `main.dart`:
  ```dart
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  ```
- [ ] Add `ProviderScope` at the root of the widget tree
- [ ] Set up Cloud Functions for billing and telemetry
- [ ] Add `google-services.json` to `android/app/` and commit it