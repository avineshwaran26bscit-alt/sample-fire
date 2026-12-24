# IMPLEMENTATION_PLAN — Firewise Awareness

> **App Name:** Firewise Awareness  
> **Flutter Project Name:** `firewise_awareness`  
> **Package ID:** `com.example.firewise_awareness`  
> **Working Folder:** `Source-Code/`  
> **Platforms:** Android + Web (Chrome preview)  
> **Architecture:** Flutter (Material 3, Light + Dark themes, Offline-First, Email/Password Local Auth)

---

## 1. Goal

**Statement:** Create a professional Android application named **Firewise Awareness** that educates users about fire extinguisher safety and emergency preparedness.

**Outcome:** Opening the app takes users through a clean **Login / Registration** screen (email & password, persisted locally with salted hashing), then lands them on a polished Material 3 safety dashboard where they can identify fire classes, pick the right extinguisher, practice the P.A.S.S. and R.A.C.E. protocols, complete persistent home/workplace preparedness checklists and extinguisher inspection logs, build an evacuation plan, test their knowledge with quizzes, read About Us, and access emergency contacts immediately in both light and dark themes.

---

## 2. Screens & Bottom Navigation

Designed to be **simple, clean, and fast to navigate** — only **4 clear bottom tabs** with big cards, unmistakable icons, and zero clutter.

### Bottom Navigation Items (4 Tabs)
| # | Label | Icon | Screen | Purpose |
|---|---|---|---|---|
| 1 | **Home** | `Icons.home_rounded` | `HomeScreen` | Awareness Dashboard: hero readiness ring & KPI strip, key fire-safety awareness stats, **Important Safety Reminders** (checkable priority cards), quick SOS button, and 5 navigation sections (**Fire Safety**, **Extinguisher Guide**, **Emergency Tips**, **Safety Quiz**, **About Us**). |
| 2 | **Guide** | `Icons.fire_extinguisher_rounded` | `ExtinguishersScreen` | Simple segmented view: **Fire Classes (A, B, C, D, Electrical & K/F note)**, **Extinguisher Types**, and **P.A.S.S. Trainer** + quick selector. |
| 3 | **Prepare** | `Icons.checklist_rounded` | `PreparednessScreen` | Readiness hub with clear cards for **Checklists** (Home/Work), **Emergency Bag (Go-Bag) Guide**, **Evacuation Plan**, **Inspection Log**, and **Safety Quiz**. |
| 4 | **SOS** | `Icons.emergency_rounded` | `EmergencyScreen` | High-contrast emergency dial/copy cards, **R.A.C.E.** action steps, personal emergency contacts, and Settings link. |

### Secondary / Detail Screens
- **`AuthScreen`** — Modern **Sign In / Register** screen with email format validation, password strength check (6+ chars), confirm password, show/hide password toggle, inline error alerts, and persistent session.
- **`FireClassDetailScreen`** — Fuel examples, recommended extinguishers, dangerous "DO NOT USE" warnings, and safety notes for a single fire class.
- **`ExtinguisherDetailScreen`** — Label color band, compatible fire classes, discharge range/duration, ideal locations, and inspection checklist.
- **`PassGuideScreen`** — Interactive 4-step **P.A.S.S.** (*Pull, Aim, Squeeze, Sweep*) trainer with step completion toggles and safety distance reminders.
- **`InspectionLogScreen`** — Add, review, and delete monthly extinguisher inspection entries (location, pressure gauge OK, seal intact, expiry date).
- **`EvacuationPlanScreen`** — Edit household/workplace meeting point, primary/secondary exits, gas/power shutoff notes, and special assistance notes.
- **`QuizScreen`** — Scenario-based fire safety quiz with instant explanations, progress indicator, and local score history.
- **`AboutScreen`** — Firewise Awareness mission, educational disclaimer, offline-first privacy note, app version (`1.0.0`), and team/credits section.
- **`SettingsScreen`** — Theme mode (*System / Light / Dark*), regional emergency number preset, and option to reset local progress.

---

## 3. Data Model, Database & Security (Offline-First)

All educational content is bundled locally inside `lib/data/` as immutable Dart data — **zero network dependency required**. User accounts, quiz scores, learning progress, checklists, and inspection records are persisted in a **structured relational database**:
- **Android:** **SQLite** (via `sqflite` or `drift`) with parameterized queries (zero SQL-injection risk), foreign keys (`ON DELETE CASCADE`), and versioned schema migrations.
- **Chrome Web preview:** **IndexedDB** (via `drift` Web / repository adapter) using the same schema contract.
- **Session & Secrets:** Active session token stored in **`flutter_secure_storage`** (Android Keystore encrypted); **passwords are never stored in plain text** — hashed with a per-user CSPRNG salt (`Random.secure()`) and **PBKDF2-HMAC-SHA256** (100,000+ iterations, constant-time comparison).
- **Cloud Upgrade Path:** All reads/writes flow through repository interfaces so **Firebase (Auth + Cloud Firestore)** or **Supabase (PostgreSQL)** can be plugged in later without rewriting UI screens.

### Database Schema (`firewise.db`, v1)
| Table | Columns | Purpose |
|---|---|---|
| `users` | `id` (PK), `full_name`, `email` (UNIQUE), `password_hash`, `salt`, `hash_iterations`, `created_at` | Registered user accounts (no plaintext passwords) |
| `quiz_attempts` | `id` (PK), `user_id` (FK -> `users.id`), `score`, `total`, `category`, `taken_at` | Per-user quiz score history |
| `learning_progress` | `id` (PK), `user_id` (FK), `module_key` (`pass_0`..`pass_3`, `class_A`..`class_E`, `reminder_*`), `completed` (0/1), `updated_at` | Per-user P.A.S.S., class reading & reminder progress |
| `checklist_states` | `id` (PK), `user_id` (FK), `item_key`, `category`, `label`, `is_custom`, `checked` (0/1), `updated_at` | Life safety checklist (Exits, Alarms, Routes, Extinguishers) |
| `go_bag_items` | `id` (PK), `user_id` (FK), `category`, `label`, `is_custom`, `packed` (0/1), `updated_at` | Emergency Go-Bag (Food, Water, Medicine, Flashlight, Documents) |
| `inspection_records` | `id` (PK), `user_id` (FK), `location`, `extinguisher_type`, `date_iso`, `expiry_iso`, `pressure_ok`, `seal_intact`, `accessible_ok`, `notes` | Monthly extinguisher inspection logs |
| `evacuation_plans` | `user_id` (PK/FK), `meeting_point`, `primary_exit`, `secondary_exit`, `shutoff_location`, `notes`, `updated_at` | Personal evacuation plan |
| `emergency_contacts` | `id` (PK), `user_id` (FK), `name`, `role`, `phone` | Custom emergency contacts |

### Core Models (`lib/models/`)
| Model | Key Fields | Persisted? |
|---|---|---|
| `UserAccount` | `id`, `fullName`, `email`, `passwordHash`, `salt`, `createdAtIso` | Yes (JSON list, hashed) |
| `FireClass` | `id`, `code` (`A`/`B`/`C`/`D`/`K`), `title`, `description`, `examples`, `recommendedIds`, `unsafeIds`, `colorHex` | Bundled static |
| `ExtinguisherType` | `id`, `name`, `labelColorHex`, `agent`, `supportedClasses`, `rangeMeters`, `durationSeconds`, `bestFor`, `warnings` | Bundled static |
| `PassStep` | `order`, `letter` (`P`/`A`/`S`/`S`), `title`, `summary`, `tip`, `warning` | Bundled static |
| `ChecklistItem` | `id`, `category` (`home`, `workplace`, `kit`), `title`, `description`, `isChecked` | Yes (checked IDs) |
| `InspectionRecord` | `id`, `location`, `extinguisherType`, `dateIso`, `expiryDateIso`, `pressureOk`, `sealIntact`, `accessibleOk`, `notes` | Yes (JSON list) |
| `EvacuationPlan` | `meetingPoint`, `primaryExit`, `secondaryExit`, `shutoffLocation`, `notes`, `updatedAtIso` | Yes (JSON object) |
| `EmergencyContact` | `id`, `name`, `role`, `phone` | Yes (JSON list) |
| `QuizQuestion` | `id`, `question`, `scenario`, `options`, `correctIndex`, `explanation`, `category` | Bundled static |
| `QuizAttempt` | `id`, `dateIso`, `score`, `total`, `category` | Yes (JSON list) |
| `AppSettings` | `themeMode`, `regionPreset` (`IN`/`US`/`UK`/`GLOBAL`), `completedPassSteps`, `dailyTipIndex` | Yes (JSON object) |

### Storage & State Management
- **Persistence:** `DatabaseService` (SQLite via `drift`/`sqflite` with schema migrations & foreign keys) + `SecurityHelper` (CSPRNG salt + PBKDF2-HMAC-SHA256) + `AuthService` (stores active session token in `flutter_secure_storage`, supports register/login/logout). Non-sensitive UI prefs (`themeMode`, `regionPreset`) stay in `shared_preferences`.
- **State:** `AppStateController` extending `ChangeNotifier` (injected cleanly at root via `InheritedNotifier` / `ListenableBuilder`), exposing reactive auth user, readiness score, quiz attempts, learning progress, checklist completion, Go-Bag state, inspection logs, evacuation plan, contacts, and theme mode — **all scoped to the signed-in `user_id`**.
- **Dependencies:** `sqflite` / `drift` (database), `path` / `path_provider`, `flutter_secure_storage` (Keystore session storage), `crypto` (PBKDF2-HMAC-SHA256 hashing), `shared_preferences` (UI theme/region settings), plus Flutter SDK & `flutter_lints` / `flutter_test`.

---

## 4. Theme & `lib/` File Structure

### Material 3 Theme (`lib/theme/`)
- **Design Language:** Modern, high-contrast **Red, White, Black & Blue** safety palette with clean whitespace, crisp borders, bold icons, and simple card-based navigation (`>= 48dp` tap targets, `16dp` rounded corners).
- **Color Palette (User-Requested):**
  - **Fire Red (Primary):** `#D32F2F` (alerts, SOS button, key CTAs, active emergency badges)
  - **Safety Blue (Secondary):** `#1565C0` (info cards, P.A.S.S. learning steps, navigation accents, water/trust cues)
  - **Pure White (Light Surface):** `#FFFFFF` cards on `#F4F6F9` crisp off-white background
  - **Jet Black (Typography / Dark Surface):** `#0F1115` high-contrast primary text & dark-mode hero header / `#181B22` dark cards
  - **Semantic Status:** Safe Green `#2E7D32` (completed checklist/pass states), Warning Amber `#EF6C00` (caution tips)
- **Typography:** Clean modern sans-serif hierarchy, bold titles, high-contrast body text, and tabular numerals for readiness scores and dates.
- **Support:** Light mode, Dark mode, and System default toggleable in `SettingsScreen`.

### Folder-by-Folder Structure (`Source-Code/lib/`)
```text
Source-Code/lib/
├── main.dart                          # App entry point, initializes LocalStorageService & AppStateController
├── app.dart                           # MaterialApp, light/dark themes, BottomNavigationBar shell
├── theme/
│   ├── app_colors.dart                # Semantic fire-safety & fire-class color tokens
│   └── app_theme.dart                 # Material 3 lightTheme & darkTheme definitions
├── models/
│   ├── fire_class.dart                # FireClass model
│   ├── extinguisher_type.dart         # ExtinguisherType model
│   ├── pass_step.dart                 # PassStep & RaceStep models
│   ├── checklist_item.dart            # ChecklistItem & InspectionRecord models
│   ├── evacuation_plan.dart           # EvacuationPlan & EmergencyContact models
│   ├── quiz_models.dart               # QuizQuestion & QuizAttempt models
│   ├── user_account.dart              # UserAccount model (salted passwordHash, never plaintext)
│   └── app_settings.dart              # AppSettings & ThemeMode/RegionPreset helpers
├── data/
│   ├── fire_catalog_data.dart         # Bundled fire classes, extinguishers, tips, P.A.S.S. & R.A.C.E.
│   ├── checklist_data.dart            # Default home, workplace, and emergency kit items
│   └── quiz_data.dart                 # Scenario-based quiz bank with explanations
├── services/
│   ├── database_service.dart          # SQLite/IndexedDB schema, migrations & parameterized CRUD
│   ├── security_helper.dart           # CSPRNG salt, PBKDF2-HMAC-SHA256 hash & constant-time verify
│   ├── local_storage_service.dart     # UI preferences wrapper (themeMode, regionPreset)
│   └── auth_service.dart              # Register/login/logout + flutter_secure_storage session token
├── state/
│   └── app_state_controller.dart      # ChangeNotifier managing state, persistence & readiness score
├── widgets/
│   ├── readiness_card.dart            # Circular progress indicator & readiness summary card
│   ├── awareness_stats_row.dart       # Key fire safety stats strip (exit goal, range, check cycle)
│   ├── safety_reminder_card.dart      # Priority-tagged checkable reminder card (HIGH/INFO/CHECK)
│   ├── fire_class_badge.dart          # Color-coded class badge chip (A/B/C/D/K)
│   ├── section_header.dart            # Consistent section title + optional action link
│   └── safety_tip_banner.dart         # Daily fire safety tip card
└── screens/
    ├── auth_screen.dart               # Email & password Sign In / Register screen
    ├── home_screen.dart               # Dashboard overview & 5 home sections
    ├── extinguishers_screen.dart      # Fire class explorer, extinguisher list & interactive selector
    ├── fire_class_detail_screen.dart  # Detailed fire class guide & Do/Don't warnings
    ├── extinguisher_detail_screen.dart# Detailed extinguisher spec sheet
    ├── pass_guide_screen.dart         # Interactive P.A.S.S. technique trainer
    ├── preparedness_screen.dart       # Checklists hub (Home/Workplace/Kit) + plan & log links
    ├── evacuation_plan_screen.dart    # Editable evacuation plan form
    ├── inspection_log_screen.dart     # Extinguisher inspection log list & add-entry modal
    ├── quiz_screen.dart               # Interactive quiz runner, feedback & score history
    ├── about_screen.dart              # Mission, version, credits & safety disclaimer
    ├── emergency_screen.dart          # R.A.C.E. protocol, regional numbers & custom contacts
    └── settings_screen.dart           # Theme toggle, region preset & reset progress
```

### Tests (`Source-Code/test/`)
- `unit/app_state_controller_test.dart` — Readiness score calculation, checklist toggles, inspection log CRUD, quiz scoring, evacuation plan persistence (using `SharedPreferences.setMockInitialValues`).
- `widget/app_navigation_test.dart` — App boot, bottom navigation tab switching, P.A.S.S. step completion, dark mode toggle, quiz flow smoke test.

---

## 5. Milestones (M1 – M6)

Each milestone is a self-contained, compiling, commit-ready increment that ends with `flutter analyze`, `flutter test`, a Chrome screenshot, and a 2-commit checkpoint (feature commit + `docs(changelog)` commit).

| Milestone | Scope / What It Delivers | Screenshot Produced |
|---|---|---|
| **M1** | **Theme, Auth Flow, App Shell & Awareness Dashboard** — Red/White/Black/Blue Material 3 light/dark theme, **email/password Register & Login** (`AuthScreen` + salted SHA-256 `AuthService`), simplified 4-tab bottom navigation shell (Home, Guide, Prepare, SOS), Home **Awareness Dashboard** (readiness ring, awareness stats row, checkable **Important Safety Reminders**, user greeting & logout), and 5 clear Home sections (Fire Safety, Extinguisher Guide, Emergency Tips, Safety Quiz, About Us). | `assets/screenshots/01-home-dashboard.png` |
| **M2** | **Fire Classes & Extinguisher Reference** — Complete static catalog for Classes A, B, C (Gases), D (Metals), **Electrical Fires** (plus K/F kitchen note) and extinguisher types, `ExtinguishersScreen` with color-coded badges, `FireClassDetailScreen`, and `ExtinguisherDetailScreen` with clear Do/Don't warnings. | `assets/screenshots/02-extinguisher-guide.png` |
| **M3** | **Interactive Extinguisher Selector & P.A.S.S. Trainer** — "Which Extinguisher Do I Use?" quick scenario matcher on `ExtinguishersScreen` plus beginner-friendly `PassGuideScreen` (Pull, Aim, Squeeze, Sweep) with "Before You Start" checks, per-step tips & safety warnings, a red "Stop & Evacuate" warning box, and persistent step completion. | `assets/screenshots/03-pass-trainer.png` |
| **M4** | **Life Safety Checklist, Emergency Bag Guide, Evacuation Plan & Inspection Log** — `PreparednessScreen` tabbed hub: categorized **Life Safety Checklist** (**Emergency Exits, Fire Alarms, Evacuation Routes, Fire Extinguisher Accessibility** with custom items & Check All/Reset), interactive **Emergency Go-Bag Checklist** (**Food, Water, Medicine, Flashlight, Essential Documents**), `EvacuationPlanScreen` editor, and `InspectionLogScreen` with add/delete entries — all persisted offline via `shared_preferences`. | `assets/screenshots/04-preparedness-plan.png` |
| **M5** | **Fire Safety Quiz & Score History** — Interactive `QuizScreen` with 15+ realistic scenario questions, immediate answer explanations, live score tracker, pass badge, and persisted quiz attempt history feeding into the Home readiness score. | `assets/screenshots/05-safety-quiz.png` |
| **M6** | **Emergency Protocol (India 112/101 & R.A.C.E.), Fire Safety Rules, Contacts & Settings Polish** — `EmergencyScreen` with step-by-step **"When You Discover a Fire"** guide (Raise Alarm → Evacuate → Call `112`/`101` → Gather), **"What to Tell the 112 Operator"**, **Important Fire Safety Rules**, **"When NOT to Attempt Extinguishing"** red warning card, **"Why Evacuation Is Important"** explainer, copyable/configurable emergency numbers defaulting to India (`112` / `101`), custom contacts CRUD, `SettingsScreen` (theme toggle, region preset, reset data), accessibility & dark-mode polish. | `assets/screenshots/06-emergency-dark.png` |

### Projected Commit Breakdown
| Checkpoint | Commits (Feature + Changelog) |
|---|---|
| Step 1 — Baseline Audit (no changes) | 0 |
| Step 2 — Implementation Plan | 2 |
| Step 3 — File Structure & First Push | 2 |
| M1 – M6 (6 Milestones × 2 commits) | 12 |
| Step 5 — Release Artifacts & Final Report | 2 |
| **Total** | **18** *(or 20+ if a milestone splits naturally into 2 increments — never padded with empty commits)* |

---

## 6. Verification Plan at Each Milestone

1. Run `flutter analyze` inside `Source-Code/` — **must report 0 errors** (fix any warnings introduced).
2. Run `flutter test` inside `Source-Code/` — **all unit and widget tests must pass**.
3. Launch web preview: `flutter run -d chrome --web-port=8080`.
4. Capture the real Chrome screenshot to `assets/screenshots/NN-short-name.png` using the PowerShell capture snippet from `PROMPT.md` (if unavailable, record `"screenshot not captured"` — never fabricate).
5. Ask for commit confirmation, then commit via `commit-progression-changelog-builder` (primary commit + `docs(changelog): record progression for <hash>`).

---

## 7. Risks & Open Questions

| # | Item | Impact / Mitigation |
|---|---|---|
| 1 | **Missing Flutter SDK & Android SDK (`adb`)** | Currently not found on `PATH` or common install locations. Install/add Flutter & Android SDK to `PATH` before Step 3 (`flutter create`), verification runs, Chrome screenshots, and Step 5 `.apk`/`.aab` builds. |
| 2 | **Git `origin` remote** | `origin` currently points to `https://github.com/SOCS-Elite-WR-2027/Common-Template.git`. Confirm the dedicated Firewise repository URL before pushing in Step 3. |
| 3 | **Regional emergency numbers** | Defaults to **India (`112` Emergency / `101` Fire Service)**, with optional switching to US (`911`), UK (`999`), or Global (`112`) in Settings. |
| 4 | **Fire class classification standard** | Uses **Class A (Solids), B (Liquids), C (Gases), D (Metals), and Electrical Fires** (noting US/NFPA labels Electrical as Class C, and cooking oils are Class K/F). |
| 5 | **Web dialer fallback** | Chrome Web cannot place `tel:` calls directly; tapping an emergency number will copy it to clipboard with a clear confirmation snackbar (and launch/copy cleanly on Android without extra unsafe permissions). |
| 6 | **PowerShell execution policy** | `npm.ps1` and `opencode.ps1` are blocked by Windows script execution policy; use `.cmd` shims (`npm.cmd`, `opencode.cmd`). |
| 7 | **Keylogger status** | `setup/keylogger/Windows/klog_main.exe` exists locally (gitignored) with an existing log file; Step 5 will run `check.ps1` to confirm active logging. |
| 8 | **Local vs. cloud database & authentication** | Uses **local SQLite (`firewise.db`) + `flutter_secure_storage` + PBKDF2-HMAC-SHA256** so accounts, quiz scores, and learning progress persist securely per user with zero backend setup. For multi-device cloud sync, provide a **Firebase (Auth + Firestore)** or **Supabase (PostgreSQL)** project to swap behind the repository layer. |
