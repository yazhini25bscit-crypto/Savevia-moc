# Savevia — Government Services & Scheme Bookmarks

**Savevia** is an offline-first Flutter mobile application that helps citizens discover, bookmark, compare, and prepare for government schemes with clear eligibility rules, document checklists, and official portal links.

> **Tagline:** *Government schemes made simple*  
> **Platform:** Android & Web (Flutter)  
> **Version:** `1.0.0+1`  
> **Repository:** https://github.com/yazhini25bscit-crypto/Savevia-moc.git

---

## Project Details

Many citizens miss government benefits or face application rejections because scheme rules and document lists are scattered across multiple portals. **Savevia** brings verified government scheme details into a simple, accessible Material 3 app designed in a clean **blue, green, and white** theme with full **English** and **Tamil (`தமிழ்`)** support.

---

## Objectives

- Simplify access to accurate government scheme details, benefits, and deadlines.
- Help citizens check eligibility upfront using age, income, occupation, and state.
- Reduce application errors with auto-saved document checklists and numbered steps.
- Work smoothly offline while saving bookmarks, progress, and language preferences locally.

---

## Key Features

- **Animated Splash & Adaptive Icon:** Custom blue-green-white bookmark and civic emblem across Android adaptive and legacy launcher densities, paired with an animated splash screen.
- **3-Step Onboarding & Language Selection:** Explains scheme search, bookmarking, eligibility, and document checklists with live **English / தமிழ்** switching.
- **Local Authentication:** Email/password login, citizen registration, forgot-password reset, input validation, profile editing, and **Continue as Guest**.
- **Home Dashboard:** Quick search bar, readiness hero banner, category strip, saved schemes strip, popular schemes, and notification bell.
- **7 Citizen Categories:** Education, Agriculture, Healthcare, Women, Employment, Housing, and Senior Citizen.
- **Scheme Comparison & Help:** Side-by-side comparison of any two schemes plus a searchable bilingual **Help & FAQ** section.

---

## 5 Working Functionalities

1. **Multi-Field Scheme Search & Filtering (`SchemesScreen` + `SchemeBookmark.matchesQuery`):**  
   Searches across scheme name, category, department, benefits, eligibility, documents, and keywords, with quick keyword chips and category/saved filters.
2. **Persistent Bookmarking & Saved Schemes Manager (`BookmarkStore` + `HistoryScreen`):**  
   Lets users add, remove (with Undo), search, filter (`All` / `In Progress` / `Ready` and by category), or clear all bookmarked schemes with automatic local storage.
3. **Interactive Eligibility Checker (`EligibilityCheckerScreen` + `EligibilityEvaluator`):**  
   Evaluates schemes against user-entered age, annual household income, occupation, and state/UT, showing clear matched and unmatched reasons.
4. **Auto-Saved Document Checklist & Official Guidance (`SchemeDetailScreen` + `GuideScreen`):**  
   Tracks per-scheme required documents and numbered application steps with automatic progress saving, verification dates, and tap-to-copy `.gov.in` / `.nic.in` portal links.
5. **Activity Tracker, Local Notifications & Tamil/English Localization (`ActivityTrackerScreen`, `NotificationsScreen`, `AppStrings`):**  
   Records recently viewed schemes, completed checklists, and application stages (`Bookmarked` → `Approved`), manages local reminders/updates/pending-doc/deadline alerts with settings and history, and switches all UI text and alerts between English and Tamil.

---

## End Users

- **Students:** Checking post-matric scholarship rules, 14-digit OTR steps, and verification dates.
- **Farmers:** Reviewing micro-irrigation drip/sprinkler subsidies and land extract requirements.
- **Women & SHG Members:** Exploring DAY-NRLM & Lakhpati Didi revolving funds and credit linkage.
- **Youth & Job Seekers:** Discovering free certified skill courses on Skill India Digital Hub.
- **First-Time Urban Homebuyers:** Checking PMAY-U 2.0 Interest Subsidy Scheme tiers and documents.
- **Senior Citizens & Families:** Accessing Ayushman Bharat PM-JAY (including 70+ Vay Vandana) and IGNOAPS pension details.

---

## Technologies Used

| Layer | Technology / Package |
| :--- | :--- |
| **Framework & Language** | Flutter, Dart (`^3.14.3`) |
| **UI & Theme** | Material 3 (`material_ui: ^1.14.0`), custom light & dark themes |
| **Local Storage** | `shared_preferences: ^2.5.3` |
| **Database & Security** | `SaveviaDatabase` (`schemaVersion = 1`) + `SecurityCodec` (`sv1` salted key stretching & MAC-sealed records) |
| **Testing & Linting** | `flutter_test`, `flutter_lints: ^6.0.0` |
| **Icons** | Custom `assets/icon.png` (`1024×1024`) + Android `mipmap-anydpi-v26` adaptive icons |

---

## Technical Flow & Architecture

Savevia follows a clean **3-layer offline-first architecture**:

```text
  UI Screens & Widgets (lib/screens/, lib/widgets/, lib/l10n/AppStrings)
           │
           ▼  ChangeNotifier updates & user actions
  State Stores & Validators (AuthStore, BookmarkStore, AuthValidators)
           │
           ▼  Typed snapshots & MAC-sealed sv1 envelopes
  Local Database Engine (SaveviaDatabase + SecurityCodec ──► SharedPreferences)
```

### User Flow
```text
SplashScreen ──► OnboardingScreen (Language Choice) ──► AuthScreen (Login / Register / Guest)
                                                               │
                                                               ▼
                       Main 4-Tab Shell: [ Home | Schemes | Saved | Guide ]
                          ├──► EligibilityCheckerScreen
                          ├──► SchemeComparisonScreen
                          ├──► SchemeDetailScreen (Checklist, Links, Dates, Stage)
                          ├──► ActivityTrackerScreen
                          ├──► NotificationsScreen (Inbox, History, Settings)
                          └──► ProfileSettingsScreen (Edit Profile, Language, Privacy, Logout)
```

### Local Database Tables (`SaveviaDatabase`)
- **Users & Session:** Salted key-stretched credential verifiers (`StoredUserRecord`) and active session.
- **Schemes:** Seeded official schemes plus user-added custom scheme bookmarks.
- **Bookmarks:** Saved scheme IDs.
- **Checklist:** Completed action steps, per-scheme ready documents, and Guide readiness checks.
- **Preferences:** Saved language (`en` / `ta`), onboarding flag, and `NotificationSettings`.
- **Activity History:** Recently viewed scheme IDs, per-scheme `ApplicationStage`, notification history, and `ActivityRecord` events.

---

## Folder Tree Diagram

```text
Savevia-moc/
├── Source-Code/
│   ├── android/                         # Android manifest, adaptive icons & Gradle config
│   ├── lib/
│   │   ├── l10n/
│   │   │   └── app_strings.dart         # English & Tamil UI strings and FAQs
│   │   ├── models/
│   │   │   ├── app_language.dart        # Language enum & onboarding localization
│   │   │   ├── eligibility_profile.dart # Age/income/occupation/state evaluator
│   │   │   ├── scheme_bookmark.dart     # Scheme model, 7 categories & verified data
│   │   │   └── scheme_notification.dart # Notification categories, settings & alerts
│   │   ├── screens/
│   │   │   ├── splash_screen.dart
│   │   │   ├── onboarding_screen.dart
│   │   │   ├── auth_screen.dart
│   │   │   ├── dashboard_screen.dart
│   │   │   ├── schemes_screen.dart
│   │   │   ├── add_scheme_sheet.dart
│   │   │   ├── scheme_detail_screen.dart
│   │   │   ├── history_screen.dart
│   │   │   ├── eligibility_checker_screen.dart
│   │   │   ├── scheme_comparison_screen.dart
│   │   │   ├── activity_tracker_screen.dart
│   │   │   ├── notifications_screen.dart
│   │   │   ├── guide_screen.dart
│   │   │   └── profile_settings_screen.dart
│   │   ├── services/
│   │   │   ├── savevia_database.dart    # Sealed local database & SecurityCodec
│   │   │   ├── auth_store.dart          # Auth, guest login & profile updates
│   │   │   └── bookmark_store.dart      # Bookmarks, checklists, tracker & alerts
│   │   ├── theme/
│   │   │   └── app_theme.dart           # Blue-green-white Material 3 themes
│   │   ├── utils/
│   │   │   └── auth_validators.dart     # Form validation rules
│   │   ├── widgets/                     # Hero banner, SchemeCard, animations & tiles
│   │   ├── app.dart                     # App root & 4-tab NavigationBar
│   │   └── main.dart                    # Application entry point
│   ├── test/
│   │   └── widget_test.dart             # 19 unit & widget tests
│   ├── web/                             # Web manifest, index.html & icons
│   └── pubspec.yaml
├── apk/
│   └── README.md                        # Release APK instructions & output folder
├── assets/
│   ├── icon.png                         # 1024×1024 Savevia launcher icon
│   └── screenshots/
├── setup/                               # Project setup & workflow instructions
├── CHANGELOG.md                         # Progression commit history
├── PROMPT.md
└── README.md
```

---

## Installation & Execution Steps

### Prerequisites
- Flutter SDK (supporting Dart `^3.14.3`)
- Android Studio / Android SDK & JDK 17 (for Android builds)
- Git

### Steps to Run & Test
```bash
# 1. Clone the repository
git clone https://github.com/yazhini25bscit-crypto/Savevia-moc.git
cd Savevia-moc/Source-Code

# 2. Install dependencies
flutter pub get

# 3. Run static analysis and tests
flutter analyze
flutter test

# 4. Run on an Android device, emulator, or Chrome
flutter run
```

### Build Release APK
```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\Savevia-1.0.0.apk
```
*(Note: No prebuilt `.apk` binary is committed to `apk/`; run the commands above on a machine with Flutter and Android SDK installed to generate it.)*
