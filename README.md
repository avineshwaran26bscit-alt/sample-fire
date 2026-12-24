<<<<<<< HEAD
# Firewise Awareness

An offline-first Flutter Android application that educates users about fire extinguisher safety, fire classifications, emergency preparedness, and India's emergency response protocol (`112` / `101`).

- **Package ID:** `com.firewise.awareness`
- **Version:** `1.0.0+1`
- **Theme:** Material 3 (Light + Dark) — **Red, White, Black & Blue** design system
- **Working Folder:** `Source-Code/`

---

## Key Features

1. **Email & Password Authentication (Offline-First)**
   - Register & Sign In with email validation, password length check (6+ chars), confirm password match, and show/hide toggle.
   - Passwords are **never stored in plain text** — hashed with a per-user CSPRNG salt and **PBKDF2-HMAC-SHA256** (100,000 iterations) with constant-time comparison.
   - Active session token is stored via `flutter_secure_storage` (Android Keystore).

2. **Home Awareness Dashboard**
   - Live **Safety Readiness %** ring, key awareness stats (`6–8 ft` spray distance, `1× / mo` inspection, `2 Exits`), and checkable **Important Safety Reminders**.
   - **5 Safety Hub Sections:** Fire Safety, Extinguisher Guide, Emergency Tips, Safety Quiz, and About Us.

3. **Extinguisher Guide (`Guide` Tab)**
   - Simple explanations for **Class A (Solids), Class B (Liquids), Class C (Gases), Class D (Metals), and Electrical Fires** (plus Class K/F cooking oil note).
   - Beginner-friendly **P.A.S.S. Method** trainer (*Pull, Aim, Squeeze, Sweep*) with per-step tips, safety warnings, and a red **Stop & Evacuate** box.

4. **Prepare & Quiz (`Prepare` Tab)**
   - **Life Safety Checklist:** Emergency Exits, Fire Alarms, Evacuation Routes, and Extinguisher Access (progress bar, Check All/Reset, add/remove custom items).
   - **Emergency Go-Bag Checklist:** Food, Water, Medicine, Flashlight, and Essential Documents (progress bar, Check All/Reset, add/remove custom items).
   - **15-Question Safety Quiz:** Instant explanations, score tracking, and per-user score history saved in SQLite.

5. **Emergency SOS — India (`SOS` Tab)**
   - Quick dial/copy cards for **`112` (All Emergency)** and **`101` (Fire Service)**.
   - Step-by-step **"When You Discover a Fire"** guide (Raise the Alarm → Evacuate → Call 112 → Gather & Account).
   - **"What to Tell the 112 Operator"**, **Important Fire Safety Rules**, **When NOT to Attempt Extinguishing**, and **Why Evacuation Is Important**.

---

## Project Structure

```text
Source-Code/
├── android/                          # com.firewise.awareness, minSdk 23, targetSdk 35, custom icons
├── assets/icon/firewise_icon.png     # Custom Red/White/Black/Blue launcher icon
├── lib/
│   ├── main.dart                     # App bootstrap & SQLite/session init
│   ├── app.dart                      # Material 3 themes & 4-tab bottom navigation
│   ├── theme/                        # app_colors.dart, app_theme.dart
│   ├── models/                       # user_account.dart, fire_models.dart, checklist_and_quiz_models.dart
│   ├── data/                         # fire_catalog_data.dart, checklist_data.dart, quiz_data.dart
│   ├── services/                     # database_service.dart, auth_service.dart, security_helper.dart, local_storage_service.dart
│   ├── state/                        # app_state_controller.dart
│   └── screens/                      # auth, home, guide, prepare, sos, about
├── test/                             # security_helper_test.dart, widget_test.dart
├── pubspec.yaml                      # Dependencies & assets
└── build_release_apk.ps1             # One-click build & copy script for APK + AAB
```

---

## Database & Security (`firewise.db` — SQLite)

All user data is stored locally with parameterized queries and `ON DELETE CASCADE` foreign keys:
- `users` — account profile, `password_hash`, `salt`, `hash_iterations`
- `quiz_attempts` — per-user quiz score history
- `learning_progress` — per-user P.A.S.S. steps & safety reminder states
- `checklist_states` — Life Safety Checklist items (including custom items)
- `go_bag_items` — Emergency Go-Bag items (including custom items)

---

## Building the APK & AAB

**Prerequisites:** Install **Flutter SDK** and **Android Studio** (JDK + Android SDK) and add `flutter` to your `PATH`.

```powershell
cd Source-Code
.\build_release_apk.ps1
```

Outputs are copied to:
- `apk/firewise_awareness-1.0.0.apk`
- `apk/firewise_awareness-1.0.0.aab`

*(Before publishing to Google Play, replace `signingConfigs.debug` in `Source-Code/android/app/build.gradle` with your own release keystore.)*

---

## Testing

```powershell
cd Source-Code
flutter analyze
flutter test
```

## Disclaimer

Educational fire safety guide only. Always follow official fire department instructions and evacuate immediately if a fire is unsafe to control.
=======
# sample-fire
>>>>>>> a0ef313ca292b796f7beda952283933747fd681e
