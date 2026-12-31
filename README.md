# Savevia — Government Services & Scheme Bookmarks

> **Platform:** Android & Web (Flutter)  
> **Version:** `v1.0.0`  
> **Repository:** [Savevia-moc](https://github.com/yazhini25bscit-crypto/Savevia-moc.git)  
> **Tagline:** *Government schemes made simple*

---

## Project Details

**Savevia** is an offline-first Flutter mobile application designed to give citizens simple, structured access to verified government scheme information, eligibility rules, required documents, official `.gov.in` / `.nic.in` portal links, and actionable readiness checklists.

Many citizens miss out on public benefits or face application rejections because official guidelines are scattered across portals, difficult to compare, and unclear about exact documents or verification dates. Savevia organizes key public schemes into a clean **blue, green, and white** Material 3 experience available in both **English** and **Tamil (`தமிழ்`)**.

---

## Objectives

1. **Simplify Scheme Discovery:** Help citizens find relevant public schemes quickly by name, category, department, or multi-word keywords.
2. **Eliminate Eligibility Confusion:** Provide an interactive **Eligibility Checker** (age, annual income, occupation, and state) alongside clear real-world citizen examples.
3. **Prevent Application Rejections:** Offer interactive, auto-saved **Document Checklists** and step-by-step **Application Guidance** before portal submission.
4. **Support Offline & Bilingual Access:** Persist bookmarks, checklists, activity history, and **Tamil / English** preferences securely on-device without requiring continuous internet access.

---

## End Users

- **Students:** Tracking post-matric scholarships, 14-digit OTR steps, and institute verification dates.
- **Farmers:** Checking micro-irrigation / drip subsidy eligibility, land extract requirements, and officer inspection timelines.
- **Women & Self-Help Group (SHG) Members:** Exploring DAY-NRLM / Lakhpati Didi credit linkage, revolving funds, and livelihood planning steps.
- **Job Seekers & Youth:** Finding free certified vocational training (PMKVY 4.0) via Skill India Digital Hub.
- **First-Time Urban Homebuyers:** Reviewing PMAY-U 2.0 Interest Subsidy Scheme (ISS) income tiers and loan requirements.
- **Senior Citizens & Families:** Accessing Ayushman Bharat PM-JAY / Vay Vandana (70+) health cover and IGNOAPS pension guidance.

---

## Key Features

- **Animated Splash & Custom Branding:** Blue-green-white animated splash screen with tagline *"Government schemes made simple"* and full Android adaptive + legacy launcher icons (`assets/icon.png` and `mipmap-*`).
- **3-Step Onboarding with Language Selection:** Introduces scheme search, bookmarking, eligibility, and document checklists with live **English / தமிழ்** switching.
- **Authentication & Guest Mode:** Login, citizen registration, forgot-password reset, form validation, and instant **Continue as Guest** access.
- **Home Dashboard:** Live search bar, gradient readiness hero banner, quick cards (**Eligibility Checker**, **Activity Tracker**, **Compare Schemes**), categories strip, saved schemes strip, popular schemes, and notification inbox bell.
- **7 Citizen Categories:** Education, Agriculture, Healthcare, Women, Employment, Housing, and Senior Citizen.
- **Multi-Field Search:** Real-time multi-token search by scheme name, category, department, and citizen keywords.
- **Verified Scheme Details:** Displays benefits, clear citizen examples, eligibility criteria, interactive required documents checklist, numbered application steps, tap-to-copy official `.gov.in` / `.nic.in` portal links, verification dates, and actionable checklist steps.
- **Bookmarks & Saved Schemes Page:** Persistent add/remove bookmarking with Undo support, saved-scheme search, readiness (`In Progress` / `Ready`) & category filters, and Clear All confirmation.
- **Eligibility Checker:** Matches schemes using age, annual household income, occupation, and state/UT with detailed matched and unmatched reasons.
- **Scheme Comparison:** Side-by-side comparison of any two schemes across **Benefits**, **Eligibility**, **Documents**, and **Application Process**.
- **Activity Tracker:** Tracks bookmarked schemes, completed checklists, recently viewed schemes, and per-scheme application stages (`Bookmarked` → `Preparing Docs` → `Submitted` → `Under Verification` → `Approved`).
- **Local Notifications:** Supports **Reminders**, **Scheme Updates**, **Pending Documents**, and **Deadlines** with category filters, notification history, and customizable settings.
- **Tamil & English Localization:** Full bilingual UI across screens, menus, buttons, notifications, and a searchable **Help & FAQ** section.
- **Profile & Settings:** Profile editing, saved language preference, notification switches, bilingual privacy policy, and logout.

---

## Technologies Used

| Category | Technology / Tool |
| :--- | :--- |
| **Framework & Language** | Flutter, Dart (`^3.14.3`) |
| **UI System** | Material 3 (`material_ui: ^1.14.0`), custom `AppTheme` (light + dark) |
| **Local Storage** | `shared_preferences: ^2.5.3` backed by `SaveviaDatabase` |
| **Security & Integrity** | `SecurityCodec` (salted key-stretched verifiers & `sv1` MAC-sealed records) |
| **Testing & Linting** | `flutter_test`, `flutter_lints: ^6.0.0` |
| **App Icon & Branding** | Custom `assets/icon.png` (`1024×1024`) + Android adaptive & density mipmaps |

---

## Database Architecture (`SaveviaDatabase`)

Savevia uses an offline-first, sealed local database ([`savevia_database.dart`](Source-Code/lib/services/savevia_database.dart)) at schema version `1`. Sensitive user, session, scheme, checklist, preference, and activity records are serialized and protected with `SecurityCodec.seal(...)` (`sv1.<nonce>.<ciphertext>.<mac>`), rejecting tampered payloads on read.

| Table / Collection | Stored Data |
| :--- | :--- |
| **Users & Session** | Citizen profiles (`name`, `email`, per-user `salt`, stretched `verifier`, `isGuest`) and active session |
| **Schemes** | Seeded verified government schemes + user-added custom scheme bookmarks |
| **Bookmarks** | Saved scheme IDs persisted immediately on add, remove, or clear-all |
| **Checklist** | Completed action steps, per-scheme ready documents, and Guide document checks |
| **Preferences** | Saved language (`en` / `ta`), onboarding completion flag, and `NotificationSettings` |
| **Activity History** | Recently viewed scheme IDs, per-scheme `ApplicationStage`, notification history, and `ActivityRecord` events |

---

## Application Workflow

```text
1. Launch & Branding   ──► Animated Savevia Splash Screen ("Government schemes made simple")
2. First-Run Setup     ──► 3-Step Onboarding + Language Selection (English / தமிழ்)
3. Access              ──► Sign In, Register, Forgot Password, or Continue as Guest
4. Discover & Check    ──► Home Dashboard ─► Search / Categories / Eligibility Checker / Compare Schemes
5. Prepare & Track     ──► Scheme Details ─► Check Required Documents & Action Steps ─► Copy Official .gov.in Link
6. Monitor Progress    ──► Saved Schemes, Activity Tracker (stages & recent views) & Local Notifications
```

---

## Installation & Build Instructions

### Prerequisites
- **Flutter SDK** (latest stable supporting Dart `^3.14.3`)
- **Android Studio / Android SDK & JDK 17** (for Android APK/AAB builds)
- **Git**

### Run Locally
```bash
# 1. Clone the repository
git clone https://github.com/yazhini25bscit-crypto/Savevia-moc.git
cd Savevia-moc/Source-Code

# 2. Install Flutter dependencies
flutter pub get

# 3. Verify static analysis and tests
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

Install onto a connected Android device:
```powershell
adb install -r ..\apk\Savevia-1.0.0.apk
```

---

## Project Structure

```text
.
├── Source-Code/
│   ├── android/                 # Android manifest, adaptive icons, and Gradle config
│   ├── lib/
│   │   ├── l10n/                # Tamil & English AppStrings & FAQs
│   │   ├── models/              # SchemeBookmark, EligibilityProfile, SchemeNotification, AppLanguage
│   │   ├── screens/             # Splash, Onboarding, Auth, Home, Schemes, Saved, Guide, Details, Tracker, Comparison, Settings
│   │   ├── services/            # SaveviaDatabase, AuthStore, BookmarkStore
│   │   ├── theme/               # Blue-green-white Material 3 light & dark themes
│   │   ├── utils/               # AuthValidators
│   │   └── widgets/             # Hero banner, SchemeCard, FadeSlideIn, NotificationsSheet, OfficialLinkTile
│   ├── test/widget_test.dart    # 19 unit & widget tests
│   └── pubspec.yaml
├── apk/                         # Target folder for compiled Savevia-1.0.0.apk
├── assets/
│   ├── icon.png                 # 1024×1024 Savevia launcher icon
│   └── screenshots/             # App screenshots
├── CHANGELOG.md
└── README.md
```
