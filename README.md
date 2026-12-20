<div align="center">

<img src="android/app/src/main/res/drawable/splash_logo.png" alt="Sanad App Icon" width="120" style="border-radius: 24px;" />

# Sanad | سند

**An offline-first Flutter assistant designed for elderly and low-vision users — with full Arabic (RTL) and English (LTR) support.**

<p>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%3E%3D3.3.0-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/State-BLoC%20%2F%20Cubit-0F6B6E" alt="BLoC / Cubit" />
  <img src="https://img.shields.io/badge/Offline--First-100%25%20Local-1F6F50" alt="Offline-First" />
  <img src="https://img.shields.io/badge/Languages-EN%20%7C%20%D8%A7%D9%84%D8%B9%D8%B1%D8%A8%D9%8A%D8%A9%20RTL-364B8A" alt="Bilingual EN and AR" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" alt="Android" />
</p>

<p>
  <a href="#features">Features</a> •
  <a href="#visual-identity">Visual Identity</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#tech-stack">Tech Stack</a> •
  <a href="#getting-started">Getting Started</a> •
  <a href="#roadmap">Roadmap</a>
</p>

</div>

---

## Why Sanad?

Most mobile apps are built for young eyes and complex gestures. Everyday tasks—reading small print on a medicine box, managing multiple daily doses, or calling family in an emergency—can quickly become frustrating for **older adults and people with low vision**.

**Sanad** (*"support"* in Arabic) solves this with:
- Large, high-contrast touch targets and clear visual hierarchy.
- On-device text recognition and speech playback—**no server, account, or internet required**.
- Warm caregiver features that let family members set up medicines, record voice reminders, and track weekly adherence.

---

## Features

### Home Dashboard
- Time-aware greeting (`Good morning / afternoon / evening` & Arabic equivalents) and live date header.
- **Today's Status Card** showing the next untaken dose, daily progress count, and low-stock medicine alerts.
- Quick access to **Emergency SOS** and **Accessibility Settings**.
- Four large feature tiles with subtle gradients, icons, and optional long-press **voice announcements**.

### Read to Me (On-Device OCR + TTS)
- Scan text from the **camera** or **gallery**.
- On-device text extraction powered by **Google ML Kit** (`TextRecognitionScript.latin` — *see [Known Limitations](#known-limitations)*).
- Clear voice playback via **Flutter TTS** with automatic sentence chunking for long text.
- **Stop / Replay** controls and **Slow / Normal** reading speed toggle.
- Automatic TTS language switching (`ar-EG` / `ar-SA` / `ar` or `en-US`) synced with the app language.

### Live Magnifier
- Real-time camera preview with **zoom slider**, `+/-` buttons (up to **8×**), and a live zoom badge.
- **Flashlight (torch)** toggle with safe fallback messaging on devices without flash.
- **Freeze / Resume** preview to read small labels without shaky hands.
- **4 low-vision color modes:**
  - `Normal`
  - `Contrast` (boosted contrast)
  - `Yellow` (high-contrast yellow on black)
  - `Invert` (white text on dark background)
- One-tap **Read this** button that captures the frame and opens it directly in **Read to Me**.

### My Medicines (Multi-Dose, Voice Notes & Weekly Log)
- **Add, edit, and delete** medicines with name, note, and a zoomable **photo of the box**.
- **Multiple daily times** per medicine (schedules up to 10 local notifications per medicine, automatically rescheduled on launch and device reboot).
- **Family voice messages:** record (`record`) and replay (`audioplayers`) warm reminders in a loved one's voice.
- **Pill inventory tracking:** optional remaining pill counter that decrements as doses are taken and warns at **≤ 5 pills left**.
- **Flexible dose tracking:** check off individual dose chips or tap **Mark all**.
- **15-minute snooze:** schedule a quick follow-up notification that auto-cancels once the dose is marked taken.
- **7-day adherence log & report sharing:** visual daily status badges, adherence percentage, and one-tap sharing with family or a doctor via `share_plus`.

### Family Contacts & Emergency SOS
- Store **multiple family & emergency contacts** (Son, Daughter, Doctor, Pharmacy, Neighbor) with optional photos and a designated **main SOS contact** (auto-migrates legacy single-contact data).
- **One-tap calling** via the native phone dialer.
- **Emergency SOS bottom sheet:** fetches live GPS coordinates via `geolocator` (with graceful fallback if GPS is off/denied) and lets the user immediately:
  - **Call** the primary contact
  - Send an **SMS** with a Google Maps location link
  - Send a **WhatsApp** message with a Google Maps location link

### Accessibility & Bilingual Localization
- Instant **العربية (RTL) / English (LTR)** switcher with full layout mirroring and synced TTS voice.
- Global **Text Size** selector (`Normal` / `Large` / `Huge`) applied live across the app.
- Pure **High Contrast Mode** (bright yellow & white on deep black).
- **Speak button names** toggle for long-press audio hints on the home screen.

---

## Visual Identity

Sanad uses a calm, high-contrast palette built for clarity and comfort, plus a dedicated **High Contrast** theme.

| Role | Color | Hex | Usage |
| :--- | :---: | :---: | :--- |
| **Background** | ![#F3F6F9](https://img.shields.io/badge/-%20-F3F6F9?style=flat-square) | `#F3F6F9` | Soft neutral canvas |
| **Surface** | ![#FFFFFF](https://img.shields.io/badge/-%20-FFFFFF?style=flat-square) | `#FFFFFF` | Cards and inputs (`#E2E8F0` border) |
| **Primary / Reader** | ![#0F6B6E](https://img.shields.io/badge/-%20-0F6B6E?style=flat-square) | `#0F6B6E` | Brand, Read to Me, app icon & splash |
| **Magnifier** | ![#364B8A](https://img.shields.io/badge/-%20-364B8A?style=flat-square) | `#364B8A` | Magnifier tile & secondary actions |
| **Medicines** | ![#1F6F50](https://img.shields.io/badge/-%20-1F6F50?style=flat-square) | `#1F6F50` | Medicines tile, progress & confirm actions |
| **Call / SOS** | ![#B83B3B](https://img.shields.io/badge/-%20-B83B3B?style=flat-square) | `#B83B3B` | Family calls, SOS & destructive actions |
| **Accent / Active** | ![#F5B727](https://img.shields.io/badge/-%20-F5B727?style=flat-square) | `#F5B727` | Magnifier controls & low-stock alerts |
| **High Contrast** | ![#000000](https://img.shields.io/badge/-%20-000000?style=flat-square) ![#FFD60A](https://img.shields.io/badge/-%20-FFD60A?style=flat-square) | `#000000` / `#FFD60A` | Pure black & bright yellow accessibility mode |

The custom **Sanad** launcher icon (adaptive icon + all `mipmap` densities) and matching splash screen (including Android 12+ `values-v31` and night variants) are configured directly in `android/app/src/main/res/`.

---

## Screenshots

> Drop your app captures into a `screenshots/` folder and uncomment the table below to showcase them on GitHub.

<!--
| Home (EN) | Home (AR / RTL) | High Contrast | Magnifier | Medicines & Log |
| :---: | :---: | :---: | :---: | :---: |
| <img src="screenshots/home_en.png" width="180" /> | <img src="screenshots/home_ar.png" width="180" /> | <img src="screenshots/high_contrast.png" width="180" /> | <img src="screenshots/magnifier.png" width="180" /> | <img src="screenshots/medicines.png" width="180" /> |
-->

---

## Architecture

Sanad follows a clean **feature-first architecture** with clear separation between `domain`, `data`, and `presentation` layers:

```text
lib/
├── main.dart                         # App entry point & portrait orientation lock
├── app.dart                          # MaterialApp, localization (EN/AR RTL) & live theming
├── core/
│   ├── injection.dart                # GetIt DI & non-blocking background service init
│   ├── theme.dart                    # Standard & High Contrast themes
│   ├── l10n/
│   │   └── app_strings.dart          # Bilingual strings (English & Arabic)
│   ├── settings/
│   │   └── settings_cubit.dart       # Language, text scale, high contrast & voice hints
│   └── widgets/
│       ├── big_button.dart           # Accessible gradient home tiles
│       └── speakable.dart            # Long-press TTS wrapper
└── features/
    ├── home/
    │   └── home_page.dart            # Dashboard, status card, SOS & feature grid
    ├── reader/
    │   ├── data/                     # OcrService (ML Kit), TtsService (EN/AR)
    │   └── presentation/             # ReaderCubit & ReaderPage
    ├── magnifier/
    │   └── magnifier_page.dart       # Live camera, zoom, filters, freeze & Read this
    ├── medicines/
    │   ├── domain/                   # Medicine & MedicineTime models
    │   ├── data/                     # Repository, NotificationService, AudioService
    │   └── presentation/             # Cubit, MedicinesPage, AddMedicinePage, WeeklyLogPage
    ├── contact/
    │   ├── domain/                   # FamilyContact model
    │   ├── data/                     # ContactRepository & SosService (GPS + SMS/WhatsApp)
    │   └── presentation/             # ContactPage & SOS bottom sheet
    └── settings/
        └── settings_page.dart        # Language, contacts shortcut & accessibility controls
```

---

## Tech Stack

| Category | Packages |
| :--- | :--- |
| **Framework** | `flutter`, `flutter_localizations` |
| **State Management** | `flutter_bloc` (`Cubit`), `equatable` |
| **Dependency Injection** | `get_it` |
| **Local Storage** | `shared_preferences`, `path_provider`, `path` |
| **On-Device AI & Speech** | `google_mlkit_text_recognition`, `flutter_tts` |
| **Camera & Audio** | `camera`, `image_picker`, `record`, `audioplayers` |
| **Notifications** | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| **Location & Sharing** | `geolocator`, `url_launcher`, `share_plus` |
| **Testing & Linting** | `flutter_test`, `flutter_lints` |

---

## Getting Started

### Prerequisites
- Flutter SDK (`3.x`, Dart `>=3.3.0 <4.0.0`)
- Android Studio / Android SDK (JDK 17, Gradle 8.14, AGP 8.11.1, Kotlin 2.2.20)
- A physical Android device is recommended to test the camera, flashlight, microphone, GPS, TTS, and phone dialer.

### Run Locally

```bash
# 1. Install dependencies
flutter pub get

# 2. Check static analysis and run tests
flutter analyze
flutter test

# 3. Run on a connected device
flutter run
```

To build a debug APK for `arm64`:

```bash
flutter build apk --debug --target-platform android-arm64
```

<details>
<summary><b>Windows Troubleshooting (Gradle FileLockContentionHandler / BindException)</b></summary>

If Gradle fails on startup with `java.net.BindException: Address already in use: bind` inside `FileLockContentionHandler`, force IPv4 for the Gradle CLI launcher in PowerShell before running Flutter:

```powershell
$env:GRADLE_OPTS = "-Djava.net.preferIPv4Stack=true"
flutter run
```

You can also set `GRADLE_OPTS` as a persistent Windows User Environment Variable.

</details>

---

## Android Setup Notes

Configured in `android/app/src/main/AndroidManifest.xml` and `android/app/build.gradle.kts`:
- **Permissions:** `CAMERA`, `RECORD_AUDIO`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`.
- **Android 11+ `<queries>`:** `PROCESS_TEXT`, `tel`, `sms`, `https`, and `TTS_SERVICE`.
- **Boot Receivers:** `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver` so reminders persist after reboot.
- **Core Library Desugaring:** Enabled with `com.android.tools:desugar_jdk_libs:2.1.4` (required by `flutter_local_notifications`).

---

## Testing & Quality

- `flutter analyze` — **0 issues**
- `flutter test` (`test/widget_test.dart`) — **5/5 passing**, covering:
  - `Medicine` JSON round-trip with multiple daily doses, history, and low-stock detection
  - 12-hour clock formatting and legacy single-day compatibility
  - `ContactRepository` migration from legacy single-contact keys and primary SOS selection
  - Widget smoke tests rendering **all main screens** in both **EN (LTR)** and **AR (RTL)** across **Normal** and **High Contrast** modes at `390×844`

---

## Known Limitations

- **OCR script support:** `OcrService` currently uses `TextRecognitionScript.latin` (English / Latin printed text only). Arabic OCR is planned as a future enhancement.

---

## Roadmap

- [ ] Arabic printed text OCR support
- [ ] Reading History (save & replay previously scanned documents)
- [ ] Caregiver Mode with PIN protection for editing/deleting data
- [ ] Local JSON backup & restore
- [ ] Doctor appointments & daily health log (blood pressure / glucose)
- [ ] Quick voice commands & home screen flashlight shortcut

---

## Author

Built with care to make technology more accessible for our parents and loved ones.

If you find this project helpful or inspiring, consider giving it a ⭐ on GitHub!
