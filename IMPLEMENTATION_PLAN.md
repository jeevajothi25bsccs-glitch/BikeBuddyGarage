# BikeBuddyGarage — Implementation Plan

> **Working repo:** `test-application/` (Flutter app root: `test-application/Source-Code/`)  
> **Template remote currently configured:** `https://github.com/SOCS-Elite-WR-2027/Common-Template.git`

---

## 1. Goal

**Application Name:** BikeBuddyGarage  
**Problem Statement:** Build a two-wheeler care mobile app that tracks **chain lubrication, oil changes, brake checks, and tyre health** for both motorcycles and scooters. It sends **service reminders by kilometers or time**, provides **how-to videos/guides for basic fixes**, and lists **trusted mechanics with fair price estimates**.  
**Outcome:** Two-wheelers stay well maintained through timely km- and time-based service reminders. Clear how-to guides and trusted mechanic listings with transparent fair price estimates reduce repair costs and prevent breakdowns.

**Scope Principles:**
- Offline-first (no login/auth required).
- Works smoothly on both **Android** and **Chrome/Web** (`flutter run -d chrome --web-port=8080`).
- Material 3 UI with full **Light** and **Dark** themes.
- Sample/curated seed data is clearly marked as sample data; user changes persist locally.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Bar (5 Tabs)

| Tab | Label | Icon | Screen | One-Line Purpose |
|---|---|---|---|---|
| 1 | **Garage** | `two_wheeler` | `DashboardScreen` | Active bike/scooter health overview (chain, oil, brakes, tyres), urgent due alerts, and quick odometer update. |
| 2 | **Services** | `build_circle` | `ServicesScreen` | Track and log maintenance, configure km/time reminder intervals, filter overdue/due-soon items, and review cost history. |
| 3 | **Guides** | `play_circle` | `GuidesScreen` | Searchable DIY how-to video guides and step-by-step checklists for basic fixes by category and bike type. |
| 4 | **Mechanics** | `storefront` | `MechanicsScreen` | Trusted local mechanics directory with ratings, specialties, favorites, and fair price estimates. |
| 5 | **Settings** | `tune` | `ProfileScreen` | Manage multiple motorcycles/scooters, reminder defaults, light/dark/system theme, units, and local data reset. |

### Secondary Screens & Modal Sheets

- **Add / Edit Vehicle Sheet** — Name, type (Motorcycle / Scooter), make & model, year, engine cc, plate number, odometer, average daily km, and recommended tyre PSI.
- **Odometer Quick-Update Dialog** — Single-input odometer update that immediately recalculates every km-based reminder and surfaces newly due alerts.
- **Log Service Sheet** — Record completed work (category, date, odometer, cost, mechanic, notes, plus optional brake pad % / tyre tread mm / chain condition).
- **Reminder Editor Sheet** — Configure dual triggers (every *X* km and/or every *Y* days) and lead-time warning thresholds for any task.
- **Guide Detail Screen** — Video preview card with external watch link, estimated time & money saved, tools checklist, and persistent interactive repair steps.
- **Mechanic Detail & Price Estimator Sheet** — Verified badge, phone/hours/location info, job-wise fair price range breakdown (Scooter vs Motorcycle), and quick cost estimator calculator.

---

## 3. Data Model & Offline-First Persistence

### Persistence Strategy
- **Local storage engine:** `shared_preferences` storing versioned JSON documents via `LocalStorageService` and `GarageRepository`.
  - **Why:** Runs identically offline on **Android** and **Chrome/Web** with zero native setup overhead or WASM issues, keeping CI, web screenshots, and APK/AAB builds fast and reliable.
  - All repository calls go through a clean abstraction so storage can later migrate to Drift/SQLite if multi-thousand-record histories are needed.
- **State management:** `GarageController` (`ChangeNotifier`) wired via `ListenableBuilder` (or `provider`) for predictable, minimal-dependency rebuilds.

### Core Entities (`lib/data/models/`)

1. **`Vehicle`**
   - `id`, `name`, `type` (`motorcycle` | `scooter`), `makeModel`, `year`, `engineCc`, `plateNumber`, `odometerKm`, `avgDailyKm`, `frontTyrePsi`, `rearTyrePsi`, `updatedAt`
2. **`ServiceCategory`** *(enum)*
   - `chainLube`, `oilChange`, `brakeCheck`, `tyreHealth`, `general`
3. **`ServiceReminder`**
   - `id`, `vehicleId`, `category`, `title`, `intervalKm?`, `intervalDays?`, `lastServiceKm`, `lastServiceDate`, `leadKm`, `leadDays`, `isActive`
4. **`ServiceRecord`**
   - `id`, `vehicleId`, `category`, `title`, `performedAt`, `odometerKm`, `cost`, `mechanicName?`, `notes?`, `brakePadPct?`, `tyreTreadMm?`, `tyrePsi?`
5. **`HowToGuide`**
   - `id`, `title`, `category`, `supportedTypes` (`motorcycle`, `scooter`), `difficulty` (`easy` | `moderate`), `durationMin`, `estSavingAmount`, `videoUrl`, `tools` (`List<String>`), `steps` (`List<GuideStep>`), `summary`
6. **`Mechanic`**
   - `id`, `name`, `area`, `distanceKm`, `rating`, `reviewCount`, `phone`, `hours`, `specialties` (`List<ServiceCategory>`), `verified`, `isFavorite`, `priceEstimates` (`List<PriceEstimateItem>`)
7. **`PriceEstimateItem`**
   - `jobName`, `category`, `scooterMin`, `scooterMax`, `motorcycleMin`, `motorcycleMax`, `includesParts`
8. **`AppSettings`**
   - `themeMode` (`system` | `light` | `dark`), `activeVehicleId`, `distanceUnit` (`km` | `mi`), `currencySymbol` (default `₹`), `remindersEnabled`, `defaultLeadKm`, `defaultLeadDays`

### Pure Reminder Calculation Logic (`lib/core/utils/reminder_calculator.dart`)
- Computes `remainingKm = (lastServiceKm + intervalKm) - vehicle.odometerKm` when km-based is set.
- Computes `remainingDays = lastServiceDate.add(Duration(days: intervalDays)).difference(now).inDays` when time-based is set.
- Estimates `projectedDaysByKm = remainingKm / vehicle.avgDailyKm` to show which trigger hits **first** ("Due in 120 km or ~6 days").
- Computes health percentage (0–100%) and status:
  - **`overdue`** — `remainingKm <= 0` or `remainingDays <= 0`
  - **`dueSoon`** — `remainingKm <= leadKm` or `remainingDays <= leadDays`
  - **`good`** — otherwise
- Unit-tested thoroughly with zero Flutter UI dependencies.

### Pre-Seeded Sample Data (`lib/data/seed/seed_data.dart`)
- 2 sample vehicles: a commuter **Motorcycle (150cc)** and an everyday **Scooter (125cc)**.
- Baseline reminders & service logs covering Chain Lube, Oil Change, Brake Check, and Tyre Health (with at least one due-soon and one overdue example so alert UI is immediately testable).
- Curated DIY how-to guides (Chain Cleaning & Lubing, Engine Oil & Filter Change, Brake Pad & Cable Inspection, Tyre Pressure & Puncture Check, Drive Belt/Scooter Air Filter Care).
- Trusted mechanic directory with realistic rating, specialties, and transparent Scooter vs Motorcycle fair price ranges.

---

## 4. Theme & `lib/` Folder Structure

### Material 3 Theme (Light + Dark)
- **Design direction:** Crisp modern garage utility — high-contrast slate surfaces, bold teal-blue primary with warm amber accent for maintenance highlights.
- **Semantic health colors:**
  - Good / Healthy: Emerald Green (`#15803D` light / `#4ADE80` dark)
  - Due Soon: Amber (`#B45309` light / `#FBBF24` dark)
  - Overdue / Urgent: Crimson (`#B91C1C` light / `#F87171` dark)
- **Typography & Components:** Material 3 `ColorScheme.fromSeed`, rounded 16px cards, clear numeric readouts for odometer/km/prices, accessible tap targets (≥ 48dp), consistent `NavigationBar` across all 5 tabs.

### Planned `Source-Code/lib/` Structure

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_theme.dart
│   ├── utils/
│   │   ├── formatters.dart
│   │   └── reminder_calculator.dart
│   └── widgets/
│       ├── empty_state.dart
│       ├── metric_tile.dart
│       ├── section_header.dart
│       └── status_badge.dart
├── data/
│   ├── models/
│   │   ├── app_settings.dart
│   │   ├── how_to_guide.dart
│   │   ├── mechanic.dart
│   │   ├── service_record.dart
│   │   ├── service_reminder.dart
│   │   └── vehicle.dart
│   ├── repositories/
│   │   ├── garage_repository.dart
│   │   └── local_storage_service.dart
│   └── seed/
│       └── seed_data.dart
├── state/
│   └── garage_controller.dart
└── features/
    ├── dashboard/
    │   ├── dashboard_screen.dart
    │   └── widgets/
    │       ├── health_category_card.dart
    │       ├── upcoming_alert_banner.dart
    │       └── vehicle_header_card.dart
    ├── services/
    │   ├── services_screen.dart
    │   └── widgets/
    │       ├── log_service_sheet.dart
    │       ├── odometer_dialog.dart
    │       └── reminder_editor_sheet.dart
    ├── guides/
    │   ├── guides_screen.dart
    │   └── guide_detail_screen.dart
    ├── mechanics/
    │   ├── mechanics_screen.dart
    │   └── widgets/
    │       ├── mechanic_detail_sheet.dart
    │       └── price_estimator_sheet.dart
    └── profile/
        ├── profile_screen.dart
        └── widgets/
            └── vehicle_form_sheet.dart
```

### Planned `Source-Code/test/` Structure
```text
Source-Code/test/
├── reminder_calculator_test.dart
├── models_serialization_test.dart
└── widget_test.dart
```

---

## 5. Milestones (M1 – M6)

Each milestone is a single working, commit-ready increment verified with `flutter analyze`, `flutter test`, and a real Chrome screenshot (once Flutter is installed).

| Milestone | Scope / Deliverable | Screenshot File | Key Verification |
|---|---|---|---|
| **M1 — Foundation & App Shell** | Scaffold Flutter project (`bike_buddy_garage`, `com.example`), add dependencies (`shared_preferences`, `url_launcher`, `intl`), implement Material 3 light/dark theme, models, seed data, offline repository, `GarageController`, and 5-tab navigation shell. | `assets/screenshots/01-dashboard-shell.png` | `flutter analyze`, `flutter test` (model JSON tests + app shell smoke test) |
| **M2 — Garage Dashboard & Odometer** | Build full Garage dashboard with active vehicle switcher, Chain/Oil/Brakes/Tyres health cards, overdue/due-soon alert banner, quick odometer update dialog with live km recalculation, and add/edit/delete vehicle sheet. | `assets/screenshots/02-dashboard.png` | `flutter analyze`, `flutter test` (reminder calculator + odometer update flow) |
| **M3 — Services, Reminders & History** | Build Services tab with km + time dual-trigger reminders, status filters (All / Overdue / Due Soon / History), Log Service sheet (cost, notes, brake pad %, tyre tread mm), Reminder Editor sheet, and maintenance spend summary. | `assets/screenshots/03-services-reminders.png` | `flutter analyze`, `flutter test` (dual-trigger reminder & service logging persistence) |
| **M4 — DIY How-To Guides** | Build Guides tab with search, category chips (Chain, Oil, Brakes, Tyres), vehicle-type filter (Scooter / Motorcycle), and Guide Detail screen with video link card, tools list, savings badge, and persisted interactive step checklist. | `assets/screenshots/04-howto-guides.png` | `flutter analyze`, `flutter test` (guide filtering & step checklist persistence) |
| **M5 — Trusted Mechanics & Fair Prices** | Build Mechanics tab with verified/favorite/specialty filters, search, Mechanic Detail sheet (hours, phone, specialties, price table), and interactive Fair Price Estimator comparing scooter vs motorcycle costs. | `assets/screenshots/05-mechanics-prices.png` | `flutter analyze`, `flutter test` (mechanic filtering, favorites & estimator math) |
| **M6 — Settings, Dark Mode & Release Hardening** | Build Settings/Profile tab (light/dark/system theme switch, distance unit `km`/`mi`, default lead thresholds, sample data reset), responsive polish for phone & web viewports, empty states, and complete test coverage. | `assets/screenshots/06-settings-dark-mode.png` | `flutter analyze`, `flutter test`, dark-mode & web responsiveness check |

### Commit Progression Target
Using the `commit-progression-changelog-builder` 2-commit workflow (primary + `docs(changelog)`):
- Step 1 audit (2) + Step 2 plan (2) + Step 3 scaffold/push (2) + M1–M6 (12) + Step 5 final artifacts/report (2) = **20 commits total**, **6 screenshots**.

---

## 6. Dependencies

| Package | Purpose | Platform Notes |
|---|---|---|
| `shared_preferences` | Offline-first JSON persistence | Works on Android & Chrome/Web |
| `url_launcher` | Open how-to video URLs, mechanic phone dialer | Works on Android & Web (graceful fallback if unavailable) |
| `intl` | Date & currency formatting | Pure Dart |
| *(Optional)* `flutter_local_notifications` | On-device Android reminder notifications | Guarded behind `!kIsWeb`; deferred until Android SDK/device testing |

---

## 7. Verification Rules per Milestone

1. Run `flutter analyze` from `test-application/Source-Code/` → **0 errors**.
2. Run `flutter test` from `test-application/Source-Code/` → **all tests pass**.
3. Run `flutter run -d chrome --web-port=8080` and capture the milestone screenshot to `test-application/assets/screenshots/NN-short-name.png` (or record `screenshot not captured` if capture fails).
4. List changed files and ask `"Commit these files?"` before staging/committing via `commit-progression-changelog-builder` (2 commits + push to `origin`).

---

## 8. Risks & Open Questions

1. **Missing Local Tools (Active Blocker):** From our Step 1 audit, `flutter`, `adb`, runnable `python`, and the `opencode` CLI are currently missing/inaccessible in this environment (`python` hit the WindowsApps alias error). Installing Flutter SDK, Python 3, and Android SDK platform-tools is required before Step 3/M1–M6 builds, Chrome screenshots, APK/AAB builds, and running `update_changelog.py`.
2. **Git Repository Nesting & Remote URL:** `c:\Users\JEEVA\Desktop\mobile-application` has an empty `.git` repo (`master`, no remote), while `test-application/` is the actual cloned template (`main`, `origin` = `https://github.com/SOCS-Elite-WR-2027/Common-Template.git`). Please confirm:
   - Should all work and commits happen inside `test-application/`?
   - Should `origin` stay pointed at `Common-Template.git`, or should it be updated to your own `BikeBuddyGarage` GitHub repo URL?
3. **Currency & Units Default:** Defaulting to `km` and `₹` (INR) for fair price estimates — confirm if you prefer a different currency/unit.
4. **How-To Video Strategy:** Guides link out to video tutorials via `url_launcher` while keeping checklists 100% offline and APK size small. Let me know if you want embedded in-app video playback instead.
5. **Notifications Scope:** On Chrome/Web reminders appear as in-app overdue/due-soon banners and badges; native Android background notifications can be added once Android SDK/device testing is available.
6. **Keylogger Source-Only Status:** `setup/keylogger/Windows/klog_main.cpp` requires MSVC ("Desktop development with C++") to build; if unbuilt during Step 5, its status will be reported honestly as `NOT BUILT`.
