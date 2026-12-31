# Siraaj (سراج) — Your Daily Islamic Companion

[![Language: English](https://img.shields.io/badge/Language-English-1f6feb?style=for-the-badge&logo=googletranslate&logoColor=white)](README.md)
[![Language: العربية](https://img.shields.io/badge/Language-العربية-2ea043?style=for-the-badge&logo=googletranslate&logoColor=white)](README.ar.md)

> **Switch language:** click the **العربية** button above to read this README in Arabic.

![Siraaj Banner](assets/images/app_banner.png)

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-6f42c1)](#platforms)
[![Offline First](https://img.shields.io/badge/Offline-First-2ea043)](#offline-first-architecture)
[![Version](https://img.shields.io/badge/Version-2.6.0%2B18-orange)](https://github.com/Islam412/Siraaj-App/releases/tag/v2.6.0%2B18)
[![Tests](https://img.shields.io/badge/Tests-41%2F41%20passing-brightgreen)](#testing--quality-assurance)

**Siraaj** is a complete, offline-first Islamic daily companion built with **Flutter**. It bundles the full Qur'an with Tafsir, recitations, prayer times, a live qibla compass, Adhan and Salawat reminders, Azkar, Duas, Hadith, stories, Zakat, Hijri calendar, a smart Islamic assistant, an admin dashboard, cloud-like local sync, and deep appearance customization — all working **without an internet connection**.

The in-app interface is **bilingual Arabic (RTL) / English (LTR)** with a persistent language toggle button (`EN` / `ع`) in the home app bar and settings sheet; religious texts remain in their authentic Arabic wording. This documentation is available in **English** (`README.md`) and **Arabic** (`README.ar.md`) using the language buttons above. The project is developed and released on [`main`](https://github.com/Islam412/Siraaj-App) at version **2.6.0+18**.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Screenshots Gallery](#screenshots-gallery)
- [Key Features](#key-features)
- [Rules & Business Rules](#rules--business-rules)
- [Tech Stack](#tech-stack)
- [Tools Used](#tools-used)
- [Project Structure](#project-structure)
- [System Architecture](#system-architecture)
- [Use Case Diagram](#use-case-diagram)
- [Use Cases](#use-cases)
- [Data Model](#data-model)
- [Agile vs Waterfall](#agile-vs-waterfall)
- [Installation & Getting Started](#installation--getting-started)
- [Build & Release](#build--release)
- [Multi-Device Sync](#multi-device-sync)
- [Offline-First Architecture](#offline-first-architecture)
- [Testing & Quality Assurance](#testing--quality-assurance)
- [Release Artifacts](#release-artifacts)
- [Developer Contact](#developer-contact)
- [Credits & Notes](#credits--notes)

---

## Project Overview

Siraaj (Arabic: **سراج**, meaning *lamp* or *lantern*) is a production-style Flutter application targeting **Android, iOS, Linux, Windows, macOS, and Web** from a single codebase.

| Item | Details |
|---|---|
| **App name** | Siraaj (سراج) |
| **Package / Bundle ID** | `com.siraaj.app` |
| **Version** | `2.6.0+18` |
| **Platforms** | Android, iOS, Linux, Windows, macOS, Web |
| **UI language** | Bilingual Arabic (RTL) / English (LTR) interface with persistent toggle; documentation in English & Arabic |
| **Offline support** | 100% core functionality works without internet |
| **Sync** | Optional self-hosted Python sync server (stdlib only) |
| **State management** | Riverpod |
| **Navigation** | `go_router` |
| **Local storage** | `shared_preferences` (no Hive) |
| **App sections** | 21 home modules + 23 admin-managed content libraries |
| **Tests** | 41 passing tests, `flutter analyze` 0 errors / 0 warnings |

**What makes Siraaj different**

- **No account required to use the app.** The app opens directly; login is only required for the admin dashboard.
- **Content is local and verifiable.** Qur'an, Tafsir, recitations, icons, fonts, adhan sounds, reminders and new sections are bundled inside the app — no runtime image/audio CDN.
- **Admin-controlled, permission-protected content.** Admins and authorized accounts can edit 23 content libraries; regular users only read content and personalize their own appearance.
- **Religious content integrity.** No fabricated verses, hadith, fatwas or azkar; all evidences reference the Qur'an or authentic Sunnah.
- **Complete release pipeline.** Signed debug APK, offline web build, source archive, SHA-256 checksums, and GitHub Releases.

---

## Screenshots Gallery

> All screenshots below are real captures from the running **Siraaj** application (2.5.0+17 UI; the 2.6.0+18 update adds the in-app Arabic/English toggle).

### Home & Prayer Banner

<table>
<tr>
<td align="center" width="50%">
<a href="docs/screenshots/home.png"><img src="docs/screenshots/home.png" alt="Siraaj home screen with prayer banner background" width="100%"></a>
<br><b>Home &amp; prayer hero banner</b><br>
<sub>Bundled mosque background visible behind a readable dark gradient, live prayer countdown, quick actions and module grid.</sub>
</td>
<td align="center" width="50%">
<a href="docs/screenshots/home-sections.png"><img src="docs/screenshots/home-sections.png" alt="Siraaj home module grid" width="100%"></a>
<br><b>All app modules</b><br>
<sub>21 modules with custom icons, Arabic titles and English subtitles.</sub>
</td>
</tr>
</table>

### Best Deeds & Sunnah

<table>
<tr>
<td align="center" width="50%">
<a href="docs/screenshots/best-deeds.png"><img src="docs/screenshots/best-deeds.png" alt="Best Deeds screen" width="100%"></a>
<br><b>Best Deeds (أحب الأعمال إلى الله)</b><br>
<sub>Seasonal deeds for Ramadan, first ten of Dhul-Hijjah, Arafah and the last ten nights of Ramadan, with automatic Hijri season detection and authentic evidence.</sub>
</td>
<td align="center" width="50%">
<a href="docs/screenshots/sunnah.png"><img src="docs/screenshots/sunnah.png" alt="Live the Sunnah screen" width="100%"></a>
<br><b>Live the Sunnah (تعالوا نعيش على سنة النبي ﷺ)</b><br>
<sub>50 practical daily Sunnahs across 7 categories with a locally persisted daily checklist and progress bar.</sub>
</td>
</tr>
</table>

### Qur'an, Prayer & Qibla

<table>
<tr>
<td align="center" width="33%">
<a href="docs/screenshots/quran.png"><img src="docs/screenshots/quran.png" alt="Quran hub screen" width="100%"></a>
<br><b>Qur'an hub</b><br>
<sub>Mushaf, tafsir, daily wird, smart memorization, tajweed and surah virtues.</sub>
</td>
<td align="center" width="33%">
<a href="docs/screenshots/prayer.png"><img src="docs/screenshots/prayer.png" alt="Prayer times screen" width="100%"></a>
<br><b>Prayer times</b><br>
<sub>Location-aware timings, next prayer countdown and calculation method.</sub>
</td>
<td align="center" width="33%">
<a href="docs/screenshots/qibla.png"><img src="docs/screenshots/qibla.png" alt="Qibla compass screen" width="100%"></a>
<br><b>Qibla compass</b><br>
<sub>Live compass on phones, DeviceOrientation on web, manual drag/slider and distance to Makkah.</sub>
</td>
</tr>
</table>

### Azkar, Hadith & Zakat

<table>
<tr>
<td align="center" width="33%">
<a href="docs/screenshots/azkar.png"><img src="docs/screenshots/azkar.png" alt="Azkar screen" width="100%"></a>
<br><b>Daily Azkar</b><br>
<sub>Morning, evening, sleep, prayer and more with counters and local audio.</sub>
</td>
<td align="center" width="33%">
<a href="docs/screenshots/hadith.png"><img src="docs/screenshots/hadith.png" alt="Hadith library screen" width="100%"></a>
<br><b>Hadith library</b><br>
<sub>Forty Nawawi, Bukhari, Muslim and agreed-upon collections with narrator info.</sub>
</td>
<td align="center" width="33%">
<a href="docs/screenshots/zakat.png"><img src="docs/screenshots/zakat.png" alt="Zakat and charity screen" width="100%"></a>
<br><b>Zakat &amp; charity</b><br>
<sub>Zakat categories, nisab calculators and the difference between Zakat and Sadaqah.</sub>
</td>
</tr>
</table>

### Reminders, Assistant & Personalization

<table>
<tr>
<td align="center" width="33%">
<a href="docs/screenshots/reminders.png"><img src="docs/screenshots/reminders.png" alt="Reminders and Adhan screen" width="100%"></a>
<br><b>Adhan &amp; reminders</b><br>
<sub>8 adhan sounds and 5 Salawat sounds, schedule by location, test and preview.</sub>
</td>
<td align="center" width="33%">
<a href="docs/screenshots/assistant.png"><img src="docs/screenshots/assistant.png" alt="Islamic AI assistant screen" width="100%"></a>
<br><b>Islamic AI assistant</b><br>
<sub>Arabic chat with voice input, offline fallback and commands that control the app.</sub>
</td>
<td align="center" width="33%">
<a href="docs/screenshots/appearance.png"><img src="docs/screenshots/appearance.png" alt="Appearance customization screen" width="100%"></a>
<br><b>Appearance studio</b><br>
<sub>Live preview, 10 palettes, 12 accents, 4 fonts, custom colors and per-section icon picker.</sub>
</td>
</tr>
</table>

### Admin Dashboard

<table>
<tr>
<td align="center" width="60%">
<a href="docs/screenshots/dashboard.png"><img src="docs/screenshots/dashboard.png" alt="Admin dashboard login gate" width="100%"></a>
<br><b>Admin dashboard login gate</b><br>
<sub>Fresh login is required every time the dashboard opens; roles and permissions are checked on login.</sub>
</td>
<td align="center" width="40%">
<a href="assets/icons/best_deeds.png"><img src="assets/icons/best_deeds.png" alt="Best Deeds icon" width="44%"></a>
<a href="assets/icons/sunnah.png"><img src="assets/icons/sunnah.png" alt="Sunnah icon" width="44%"></a>
<br><b>New bundled section icons</b><br>
<sub>512×512 offline icons for the two new sections, also available in the fixed icon picker.</sub>
</td>
</tr>
</table>

---

## Key Features

### Core Islamic Modules (21 Sections)

| # | Module | Highlights |
|---|---|---|
| 1 | **Qur'an** | Full 114 surahs, Uthmani text, Tafsir Muyassar, daily wird, smart memorization, tajweed, surah virtues |
| 2 | **Recitations** | 19 reciters × 8 short surahs = **703 offline MP3 files**, per-ayah selection, repeat and stop-on-finish |
| 3 | **Best Deeds** | General, Ramadan, Dhul-Hijjah, Arafah, last ten nights of Ramadan; auto season detection |
| 4 | **Live the Sunnah** | 7 categories, 50 practical Sunnahs, daily checklist persisted per day |
| 5 | **Prayer Times** | Location-aware calculation, next-prayer countdown, calculation methods, city fallback |
| 6 | **Qibla** | Live compass (phone sensors / web DeviceOrientation), manual drag/slider, alignment indicator, distance to Kaaba |
| 7 | **Adhan & Reminders** | 8 adhan voices, 5 Salawat voices, per-prayer schedule, custom reminders, 4 chimes + 6 tick sounds |
| 8 | **Daily Azkar** | Morning/evening/sleep/prayer/etc., counters, audio preview and custom content |
| 9 | **Hadith** | Forties and major collections, narrator/chapter info, searchable admin-managed library |
| 10 | **Duas** | Selected duas with categories and offline content |
| 11 | **Names of Allah** | 99 names with meanings, local and editable from dashboard |
| 12 | **Stories** | Prophetic stories with bundled local images |
| 13 | **Hijri Calendar** | Hijri month view with Gregorian conversion |
| 14 | **Zakat & Sadaqah** | Zakat categories, nisab/calculators, difference between Zakat and charity |
| 15 | **Muhasaba** | Self-accountability tools and daily reflection |
| 16 | **Tasbih** | Digital counter with selectable sounds and saved count |
| 17 | **Books** | Offline library UI and admin-managed catalog |
| 18 | **Lectures** | Offline audio lectures from bundled recitation assets |
| 19 | **Podcast** | Offline episodes from bundled audio |
| 20 | **Radio** | Offline-first radio section with bundled recitations |
| 21 | **Assistant** | Arabic Islamic AI assistant with voice input, free models, offline fallback and app commands |

### Extras

- **Home prayer banner** with a clearly visible bundled image and readable overlay.
- **Admin icon customization:** upload a custom icon image from the admin device (resized, compressed, synced as a data URI), or pick a bundled icon.
- **User icon customization:** regular users choose from **20 fixed bundled icons** for each section or restore the default; choices are per account and synced via `userPrefs`.
- **Full appearance studio per user:** dark/light/system theme, 10 palettes, 12 accents, custom colors, heading/font family (4 bundled fonts), font scale, input style, background style, corner style, icon frame, reduced motion, section order and visibility.
- **Videos, contact links, announcements and 23 content libraries** editable from the admin dashboard.
- **Voice input** via `speech_to_text` and `record`.
- **Responsive layout** for phones (including 320 px width), tablets, desktop and web.

---

## Rules & Business Rules

The project follows strict product, engineering and religious-content rules. They are enforced in code, in the sync server and in the release process.

### Product & Business Rules

| ID | Rule | Enforcement |
|---|---|---|
| **BR-01** | **No existing feature may be removed**; new work must extend the app without rewriting it. | `AGENTS.md`, code review, regression tests |
| **BR-02** | **Offline-first:** all core content, images, fonts and sounds must work without internet. | Bundled `assets/`, no `Image.network`, `--no-web-resources-cdn` web build |
| **BR-03** | **No fabricated religious content.** Every verse/hadith/dua must reference the Qur'an or authentic Sunnah. | Content review in `lib/features/**/data/` and admin libraries |
| **BR-04** | **App opens without login.** Only `/dashboard` requires authentication and requires a **fresh login every time**. | `DashboardGate`, auth providers |
| **BR-05** | **Super admin has every permission**, including `manage_ui`, and can log in by email or username. | `lib/core/auth/auth_service.dart`, server permission resolver |
| **BR-06** | **Last active admin protection.** The `admin` role cannot be edited/deleted and the last active admin cannot be removed or disabled. | Client + sync server validation |
| **BR-07** | **Content edits require `manage_content`.** Incoming sync updates are exempt from the local write check. | `ContentNotifier(canManage: ...)` |
| **BR-08** | **Users may only edit their own preferences.** User preferences sync only for the token owner and never expose another account's preferences. | `sanitize_user_prefs`, server token checks |
| **BR-09** | **Icon rules:** admins may upload a valid base64 image data URI up to **360,000 chars** or use a bundled icon; regular users may only pick from the **20 fixed bundled icons**. | `GlobalUiConfig`, `UserUiPrefs`, `tools/sync_server.py` |
| **BR-10** | **Sync is optional and safe offline.** Edits are queued in a local outbox and retried later; the app works if the server is missing/unreachable. | `siraaj_sync_outbox_v1`, `syncProvider` |
| **BR-11** | **Privacy:** `/api/state` hides other users' salts/hashes unless the caller has `manage_users`; client preserves known local hashes during merge. | Sync server + client merge logic |
| **BR-12** | **No embedded external secrets.** AI keys are optional and supplied by the user; no Supabase `service_role` or GitHub token belongs in source. | `.gitignore`, code review |
| **BR-13** | **Password security:** passwords are stored as **salt + SHA-256**; deleting/disabling a user or changing a password invalidates sessions. | Auth service + sync server |
| **BR-14** | **Responsive and accessible:** RTL support, readable contrast in light/dark themes, and layouts for 320 px → desktop. | `Responsive`, `AppColors`, `AppText` |
| **BR-15** | **Every release must pass quality gates:** `flutter analyze` with 0 errors/warnings, all tests passing, updated `CHANGES.md` and docs, rebuilt artifacts, SHA-256 checksums. | Release checklist |

### Engineering Rules

- **Feature-based architecture:** code lives under `lib/features/<feature>/` with `data/`, `models/`, `screens/`, `services/`, `providers/` and `widgets/` as needed.
- **State management:** Riverpod only; no global mutable singletons for UI state except focused services.
- **Navigation:** `go_router` routes are declared centrally in `lib/core/router/app_router.dart`.
- **Shared UI:** use `AppText`, `AppColors`, `Responsive` and shared widgets; do not hardcode white text/backgrounds that break light mode.
- **Dependencies:** prefer bundled/offline packages; `google_fonts` was removed in favor of bundled fonts.
- **Validation at both ends:** client sanitizers and `tools/sync_server.py` validators enforce the same rules (icons, routes, prefs, roles).
- **Notifications:** Android `res/raw/keep.xml` keeps all 23 runtime-referenced sounds from being removed by resource shrinking.
- **Versioning:** semantic-style `MAJOR.MINOR.PATCH+BUILD`; every platform config and `web/version.json` must match.
- **Git workflow:** work on `main`, keep commits descriptive, never print or commit embedded remote tokens.
- **Agent/contributor guide:** read [`AGENTS.md`](AGENTS.md) and [`CHANGES.md`](CHANGES.md) before making changes.

---

## Tech Stack

### Application Stack

| Layer | Technology | Purpose |
|---|---|---|
| **Framework** | Flutter (Dart 3, SDK `>=3.0.0 <4.0.0`) | Cross-platform UI for Android, iOS, Desktop, Web |
| **State management** | `flutter_riverpod` | Reactive providers, notifiers and dependency injection |
| **Routing** | `go_router` | Declarative named routes for 30+ screens |
| **Local persistence** | `shared_preferences` | User prefs, UI config, reminders, outbox, daily Sunnah progress |
| **Networking** | `http` | Optional sync client and AI model calls |
| **Localization** | `flutter_localizations`, `intl` | Arabic/English locales, RTL, date/number formatting |
| **Audio** | `audioplayers` | Offline recitations, adhan, salawat, tones, web/desktop in-app playback |
| **Notifications** | `flutter_local_notifications`, `timezone`, `flutter_timezone` | Native scheduled Adhan/Salawat/reminder notifications |
| **Location & prayer** | `geolocator`, `adhan` | GPS/city location and prayer time calculations |
| **Qibla sensors** | `flutter_compass`, `sensors_plus` | Phone compass and sensor fallback |
| **Hijri calendar** | `hijri` | Hijri dates and seasonal Best Deeds detection |
| **Voice** | `speech_to_text`, `record` | Voice input for the assistant |
| **Images** | `image_picker` | Local icon upload from admin device (no network) |
| **Security** | `crypto` | Salt + SHA-256 password hashing |
| **Links** | `url_launcher` | Open contact/video/external links safely |
| **UI** | `cupertino_icons`, custom `AppText`/`AppColors`/`AppTheme` | Consistent RTL design and theming |

### Server & Tooling Stack

| Layer | Technology | Purpose |
|---|---|---|
| **Sync server** | Python 3 standard library only | Web hosting + sync API + permission enforcement |
| **Sync storage** | JSON file `data/sync_state.json` | Local state, excluded from git |
| **Web server** | `ThreadingHTTPServer` | Serves `build/web` and `/api/*` on one port |
| **Tests** | `flutter_test`, `http/testing` (`MockClient`), `flutter_lints` | Unit, widget, data and sync tests |
| **Android build** | Gradle 9.5.0, AGP 9.1.1, Kotlin, JDK 17, compileSdk 37 | Release APK with resource shrinking |
| **Asset tooling** | `rsvg-convert` (librsvg), FFmpeg, `zip`, `sha256sum` | Icon generation, audio derivation, archives and checksums |
| **Verification** | `aapt2`, `unzip -l`, `flutter analyze` | APK metadata, bundled assets and raw sound verification |
| **Source control** | Git + GitHub, GitHub Releases API | Version control, `main` branch, release assets |

---

## Tools Used

### Development Tools

- **Flutter SDK** — build, run, test and analyze for all platforms.
- **Dart SDK** — language runtime and analyzer.
- **Android SDK / build-tools / `aapt2`** — Android compilation and APK inspection.
- **JDK 17** — required by the Android Gradle build.
- **Python 3** — zero-dependency sync/web server and small validation scripts.
- **Git & GitHub** — source control, releases and issue tracking.
- **Chrome / in-app browser** — verifying the local Flutter web build and capturing real screenshots.
- **`./run.sh`** — convenience launcher for the web build and local sync server.

### Testing & Quality Tools

- `flutter analyze` — static analysis (target: **0 errors, 0 warnings**).
- `flutter test` — **41 tests** covering auth/content, offline data, features, bilingual locale toggle, qibla/prayer calculations, reciter audio, widgets and sync client.
- `http/testing` `MockClient` — deterministic sync/outbox tests without a live server.
- `aapt2 dump badging` — verifies `versionCode`, `versionName`, package and SDK.
- `unzip -l` — verifies bundled assets (Qur'an, fonts, icons, adhan/salawat sounds, reciter MP3s).
- `sha256sum` — fingerprints release artifacts and matches GitHub release digests.

### Asset & Release Tools

- **`rsvg-convert`** — renders SVG icon designs to 512×512 PNG icons.
- **FFmpeg** — derives and verifies bundled audio variants.
- **`zip`** — packages Web and Source release archives.
- **GitHub Releases API** — publishes APK, Web ZIP and Source ZIP with matching digests.

---

## Project Structure

```text
Siraaj-App/
├── lib/
│   ├── main.dart                     # App bootstrap, theme, locale, sync/reminders lifecycle
│   ├── core/
│   │   ├── auth/                     # Accounts, roles, permissions, session gates
│   │   ├── content/                  # Dynamic content models + providers (23 libraries)
│   │   ├── notifications/            # Native + in-app notification/adhan/salawat engine
│   │   ├── providers/                # Locale and shared settings providers
│   │   ├── responsive/               # Responsive helpers
│   │   ├── router/                   # go_router route table
│   │   ├── sync/                     # Sync client, outbox, state merge and providers
│   │   ├── theme/                    # Palettes, AppText, AppTheme
│   │   ├── ui/                       # Appearance models/providers, icon image + picker
│   │   └── utils/                    # Link launcher and helpers
│   └── features/                     # 21 feature modules (screens, data, models, services)
│       ├── admin/                    # Full dashboard: users, roles, content, settings, UI
│       ├── assistant/                # Arabic Islamic assistant + voice commands
│       ├── best_deeds/               # Seasonal Best Deeds screen + data
│       ├── home/                     # Dynamic home screen + prayer hero banner
│       ├── quran*/                   # Quran reader, hub, memorization, tracker, tafsir, tajweed
│       ├── prayer/, qibla/           # Prayer times and live qibla compass
│       ├── reminders/                # Adhan, Salawat and custom reminders
│       ├── settings/                 # Appearance studio
│       ├── sunnah/                   # Live the Sunnah screen + daily checklist
│       └── ...                       # Azkar, hadith, duas, stories, zakat, etc.
├── assets/
│   ├── audio/                        # adhan/, tones/, reciters/ (703 MP3), quran/, surahs/
│   ├── fonts/                        # Amiri, Noto Naskh, Noto Sans, Droid Kufi
│   ├── icons/                        # 20 section icons + app icons (512×512)
│   ├── images/                       # app_banner.png, developer.jpg
│   ├── quran/                        # quran_uthmani.json, tafsir_muyassar.json
│   └── data/, hadith/, azkar/, lottie/
├── android/, ios/, linux/, macos/, windows/, web/
├── tools/
│   └── sync_server.py                # Zero-dependency sync + web server
├── test/                             # 41 tests across 6 test files
├── docs/
│   ├── ROADMAP.md                    # Original roadmap and phases
│   └── screenshots/                  # README screenshots (real app captures)
├── releases/                         # Built APK/Web/Source archives + README
├── run.sh                            # Build + serve web & sync server helper
├── pubspec.yaml                      # Dependencies, assets, fonts
├── CHANGES.md                        # Full version history
├── AGENTS.md                         # Contributor/agent rules
├── PLATFORMS.md                      # Platform setup and build status
└── README.md / README.ar.md          # Bilingual documentation
```

---

## System Architecture

```mermaid
flowchart TB
    subgraph Client["Flutter Client — Android / iOS / Web / Desktop"]
        UI["Responsive RTL UI"]
        R["Riverpod Providers & Notifiers"]
        RT["go_router"]
        LS["SharedPreferences\nprefs · outbox · reminders · progress"]
        OFF["Offline Assets\nQur'an · Tafsir · 703 MP3 · Fonts · Icons · Sounds"]
        NOT["Notification & Reminder Engine\nNative + in-app timer"]
        AI["Assistant Engine\nFree models + local fallback"]
    end

    subgraph Server["Self-hosted tools/sync_server.py — Python stdlib"]
        API["HTTP API\n/api/state · /api/login · /api/signup\n/api/bootstrap · /api/ops · /api/health"]
        ST[("data/sync_state.json")]
        WEB["Static Web Hosting\nbuild/web"]
    end

    EXT["Optional AI Providers\nfree models"]

    UI --> RT
    UI --> R
    R --> LS
    R --> OFF
    R --> NOT
    R --> AI
    R -. "optional sync (offline-safe outbox)" .-> API
    API --> ST
    WEB --- API
    AI -. "only when online & enabled" .-> EXT
```

### Sync Sequence

```mermaid
sequenceDiagram
    autonumber
    actor U as User
    participant App as Siraaj App
    participant Out as Local Outbox
    participant S as Sync Server

    U->>App: Edit content / preferences / appearance
    App->>Out: Queue change immediately
    App-->>U: UI updates instantly (offline OK)

    alt Network available and server configured
        App->>S: POST /api/ops (Bearer token)
        S->>S: Validate role, permission & payload
        alt Authorized
            S-->>App: 200 OK + new revision
            App->>S: GET /api/state
            S-->>App: Sanitized state
            App->>App: Merge state, preserve known local hashes
            App->>Out: Clear delivered ops
        else Forbidden / invalid
            S-->>App: 401 / 403 / 400
            App->>App: Keep local data, report error
        end
    else Offline or server unavailable
        App-->>U: Continue working locally; retry later
    end
```

### Modules & Coupling

- **UI layer** (`features/*/screens`, `widgets`) renders state and dispatches intents.
- **Domain/data layer** (`features/*/models`, `data`, `services`, `providers`) holds static bundled content and logic.
- **Core layer** (`core/*`) provides auth, content, sync, notifications, theme, appearance and routing.
- **Sync server** mirrors client-side permission rules and stores a single JSON state file.
- **Optional external AI** is the only runtime internet dependency, and only in the assistant; it has an offline fallback.

---

## Use Case Diagram

```mermaid
flowchart LR
    User(("Regular User"))
    Admin(("Admin / Content Manager"))
    Super(("Super Admin"))
    Server[("Sync Server")]

    subgraph Siraaj["Siraaj App — Use Cases"]
        UC1(("Read Qur'an & Tafsir"))
        UC2(("Listen to Offline Recitations"))
        UC3(("View Prayer Times"))
        UC4(("Find Qibla Direction"))
        UC5(("Read Azkar, Duas & Hadith"))
        UC6(("Explore Seasonal Best Deeds"))
        UC7(("Track Daily Sunnah Checklist"))
        UC8(("Manage Adhan & Reminders"))
        UC9(("Chat with Islamic Assistant"))
        UC10(("Customize Appearance & Fixed Icons"))
        UC11(("Manage 23 Content Libraries"))
        UC12(("Upload Custom Section Icon"))
        UC13(("Manage Users, Roles & Permissions"))
        UC14(("Sync Content & Preferences Across Devices"))
    end

    User --> UC1
    User --> UC2
    User --> UC3
    User --> UC4
    User --> UC5
    User --> UC6
    User --> UC7
    User --> UC8
    User --> UC9
    User --> UC10

    Admin --> UC11
    Admin --> UC12
    Admin --> UC14
    Admin --> UC13

    Super --> UC11
    Super --> UC12
    Super --> UC13
    Super --> UC14

    UC11 <--> Server
    UC12 <--> Server
    UC13 <--> Server
    UC10 -. "personal prefs only" .-> Server
```

---

## Use Cases

| ID | Use Case | Actor(s) | Description / Main Flow | Preconditions | Postconditions |
|---|---|---|---|---|---|
| **UC-01** | Read Qur'an & Tafsir | Regular User | Browse 114 surahs, read Uthmani text, open Tafsir Muyassar, track wird and memorization. | App installed; assets bundled | Local progress saved; works offline |
| **UC-02** | Play Recitation | Regular User | Choose a reciter and surah/ayah, play offline MP3, set repeat, stop at end. | Offline audio bundled | Playback state updates; works offline |
| **UC-03** | View Prayer Times | Regular User | Detect GPS or choose city, compute prayer times, show countdown to next prayer. | Location permission or fallback city | Timetable shown; used by Adhan & home |
| **UC-04** | Find Qibla | Regular User | Read compass heading, rotate compass/slider manually, show alignment and distance to Makkah. | Location available; sensor/web heading optional | Qibla angle and alignment shown |
| **UC-05** | Explore Best Deeds | Regular User | Open `/best-deeds`, auto-detect current Hijri season, select any season, read deeds with evidences. | Bundled data | Content read offline |
| **UC-06** | Track Daily Sunnah | Regular User | Open `/sunnah`, expand 7 categories, check 50 daily Sunnahs, view progress. | SharedPreferences available | Daily progress saved locally and resets next day |
| **UC-07** | Manage Adhan & Reminders | Regular User | Enable/disable Adhan or Salawat service, choose prayers, sound, interval, preview/test. | Notification permission (native) | Schedule updated; native notifications or in-app timer |
| **UC-08** | Chat with Assistant | Regular User | Ask Islamic questions, use voice input, run app commands (open section, change theme, add reminder). | App open; online optional | Response shown; offline fallback when needed |
| **UC-09** | Personalize Appearance | Regular User | Change theme, palette, accent, fonts, scale, background, section order/visibility and icon from fixed set. | None | Personal prefs saved locally and synced to own account |
| **UC-10** | Admin Login | Admin / Super Admin | Open `/dashboard`, enter email/username + password, re-authenticate on every dashboard visit. | Admin account exists | Session created; dashboard accessible by permissions |
| **UC-11** | Manage Content Libraries | Admin (`manage_content`) | Add/edit/delete items in 23 libraries (announcements, hadith, books, cities, reciters, etc.). | Permission `manage_content` | Changes saved locally, queued for sync and visible on all devices |
| **UC-12** | Upload Custom Icon | Admin (`manage_ui`) | Open icon picker, upload local image, resize/compress, save as data URI; or pick bundled icon. | Permission `manage_ui`; image file ≤ limits | Icon applied globally, validated by client and server |
| **UC-13** | Manage Users & Roles | Admin (`manage_users` / `manage_roles`) | Create/edit/disable users, create roles, assign permissions, reset passwords. | Admin permissions; cannot remove last active admin | Accounts/sessions updated; server invalidates tokens on changes |
| **UC-14** | Sync Across Devices | Any authenticated user / viewer | Web or mobile polls `/api/state`, pushes queued `/api/ops`; content is public-reachable, edits are protected. | Server configured (optional) | Devices converge; offline queue drains when online |
| **UC-15** | App Startup & Offline Use | Regular User | Launch app without login, load local prefs, bundled data, reminders and sync loop. | Installed app | App fully usable offline |

### Actors

- **Regular User:** installs the app, reads content, personalizes appearance, sets reminders, syncs own prefs.
- **Admin / Content Manager:** role with `manage_content`, `manage_ui`, `manage_users`, `manage_roles`, `manage_settings`, `dashboard.view` subsets.
- **Super Admin:** owner account (`islam@gmail.com` / username `super`), always all permissions, created automatically on first run.
- **Sync Server:** optional Python service enforcing permissions, storing state and hosting the web build.

---

## Data Model

```mermaid
erDiagram
    USER {
        string id PK
        string email
        string username
        string salt
        string passwordHash
        string roleId FK
        bool active
    }
    ROLE {
        string id PK
        string name
        json permissions
        bool protected
    }
    USER_PREF {
        string userId PK
        json prefs
    }
    SESSION {
        string token PK
        string userId FK
        number expiresAt
    }
    GLOBAL_UI_CONFIG {
        json hiddenRoutes
        json iconOverrides
        json appearance
        bool forceAppearance
    }
    CONTENT_LIBRARY {
        string collection PK
        json items
        number revision
    }
    SYNC_STATE {
        number revision
        json uiConfig
        json content
        json users
        json roles
        json userPrefs
    }

    ROLE ||--o{ USER : assigns
    USER ||--o| USER_PREF : has
    USER ||--o{ SESSION : owns
    GLOBAL_UI_CONFIG ||--|| SYNC_STATE : part_of
    CONTENT_LIBRARY }o--|| SYNC_STATE : part_of
```

---

## Agile vs Waterfall

Siraaj uses a **hybrid delivery model**: **Agile iterative increments** for product development and **Waterfall-style release gates** for quality assurance and publishing. This combines fast, continuous feature delivery with disciplined, verifiable releases.

### Methodology Comparison

| Aspect | Agile (Iterative / Incremental) | Waterfall (Sequential) | How Siraaj Uses It |
|---|---|---|---|
| **Process** | Repeating short cycles with feedback | Linear phases: requirements → design → build → test → deploy | Agile iterations for features; sequential gates before each release |
| **Requirements** | Evolve per sprint/backlog | Fixed upfront | Roadmap + evolving user requests documented in `docs/ROADMAP.md` and `CHANGES.md` |
| **Delivery** | Frequent increments | One delivery at the end | Versioned increments `1.x → 2.x → 2.6.0+18` |
| **Testing** | Continuous, each iteration | Dedicated testing phase | `flutter analyze` + `flutter test` on every change; release build verification |
| **Change handling** | Welcomed | Expensive late changes | New requests implemented without removing existing features (BR-01) |
| **Documentation** | Living docs | Heavy upfront docs | `CHANGES.md`, `AGENTS.md`, `PLATFORMS.md`, bilingual README updated per release |
| **Risk management** | Early feedback reduces risk | Late integration risk | Offline-first design + release gates (APK/Web verification, SHA-256) |
| **Best for** | Evolving apps, frequent releases | Stable, well-defined scopes | Siraaj is evolving (Agile) with production-style release discipline (Waterfall gate) |

### Agile Increment Loop

```mermaid
flowchart LR
    B["Backlog & User Requests"] --> P["Plan Increment"]
    P --> D["Design UI & Data"]
    D --> I["Implement Feature"]
    I --> T["Analyze & Test"]
    T -->|Fail / feedback| I
    T --> R["Review & Update Docs"]
    R -->|Next increment| P
    R --> G{"Release Gate"}
    G -->|Approved| REL["Build APK + Web\nChecksums + GitHub Release"]
    G -->|Needs work| P
```

### Waterfall Release Gates

```mermaid
flowchart LR
    W1["1. Requirements\nScope & rules"] --> W2["2. Design\nArchitecture & UI"]
    W2 --> W3["3. Implementation\nFeatures & sync"]
    W3 --> W4["4. Verification\nAnalyze · 41 tests · aapt2"]
    W4 --> W5["5. Release\nVersion bump · builds · SHA-256"]
    W5 --> W6["6. Maintenance\nDocs · changelog · feedback"]
```

### Version History (Agile Increments)

| Version | Increment Summary |
|---|---|
| **1.5.0 – 1.9.0** | Icons, assistant, offline assets, Quran and audio foundation |
| **2.0.0 – 2.2.1** | Performance, qibla live compass, light-theme contrast, independent reciters |
| **2.3.0+15** | Per-user appearance studio with live preview, content permission protection, user prefs sync |
| **2.4.0+16** | Location-based Adhan, Salawat service, 13 new audio voices, Android raw sound keep fix |
| **2.5.0+17** | Prayer banner image, admin icon uploads, user fixed icon picks, Best Deeds and Live the Sunnah, bilingual README |
| **2.6.0+18** | In-app Arabic/English language toggle with persistence, localized core/section chrome, refreshed English/Arabic README with screenshots |

---

## Installation & Getting Started

### Option A — Install the Ready APK (Android)

1. Go to the latest release:
   <https://github.com/Islam412/Siraaj-App/releases/tag/v2.6.0%2B18>
2. Download **`Siraaj-2.6.0.18-android-release.apk`**.
3. On Android, allow installing from unknown sources if prompted and install.
4. Launch **Siraaj** — no login is required for regular use.

> APK SHA-256: `77a126b7a9a72909c8ac39bc8adab298f67913efbd4e20430615c7795561ad34`
> Size: `115,043,289` bytes (~110 MB). Includes 703 offline reciter MP3s and 23 notification sounds.

### Option B — Run from Source

#### Prerequisites

| Requirement | Version / Notes |
|---|---|
| Flutter SDK | 3.x (Dart 3.x) |
| Android Studio / Android SDK | For Android builds; configured `compileSdk = 37` |
| JDK | 17 (for Android Gradle builds) |
| Python | 3.9+ (only for the optional sync server) |
| Xcode | macOS only, for iOS/macOS builds |
| Visual Studio C++ Build Tools | Windows desktop builds |
| Linux build packages | `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev` |

#### Clone & Install Dependencies

```bash
git clone https://github.com/Islam412/Siraaj-App.git
cd Siraaj-App

flutter --version
flutter pub get
```

#### Run the App

```bash
# Run on a connected device / emulator
flutter run

# Run on Chrome (web)
flutter run -d chrome
```

> If you use this repo's existing Flutter setup on Linux, export your SDK paths first:
> ```bash
> export JAVA_HOME=/path/to/jdk17
> export ANDROID_HOME=/path/to/Android/Sdk
> export PATH="$HOME/development/flutter/bin:$JAVA_HOME/bin:$PATH"
> ```

### Option C — Run Web + Local Sync Server (Recommended for Desktop Testing)

`./run.sh` builds/serves the web app and starts the sync server on one port (default `8080`).

```bash
./run.sh                 # Serve build/web + sync server, open browser (http://127.0.0.1:8080)
./run.sh --no-open       # Start without opening the browser
./run.sh --build         # Rebuild web first, then serve
./run.sh --lan           # Expose on LAN for phones (Wi-Fi)
./run.sh --stop          # Stop the local server
```

What `run.sh` starts:

```bash
python3 tools/sync_server.py \
  --host 0.0.0.0 --port 8080 \
  --web-dir build/web \
  --state data/sync_state.json
```

- Health check: `http://127.0.0.1:8080/api/health`
- Version check: `http://127.0.0.1:8080/version.json`
- Server PID is stored in `.run.pid` and logs in `.run.log`.

### Default Test Accounts

| Account | Login | Password | Notes |
|---|---|---|---|
| **Super Admin** | `islam@gmail.com` or username `super` | `super` | Always all permissions, incl. `manage_ui`; created on first run |
| **Admin** | `admin` | `admin123` | Built-in admin role; cannot be deleted/edited |

> ⚠️ For development/testing only. Change passwords before any real deployment. Passwords are stored as salt + SHA-256 hashes.

### Sync Server API (Optional)

| Method | Endpoint | Purpose | Protection |
|---|---|---|---|
| GET | `/api/health` | Health + state revision | Public |
| GET | `/api/state` | Global state (content, UI config, sanitized users/prefs) | Optional token; hides hashes unless `manage_users` |
| POST | `/api/bootstrap` | First-time initialization from device data | First run only |
| POST | `/api/login` | Login and session token | Credentials |
| POST | `/api/signup` | Create a regular user account | Public (role fixed to user) |
| POST | `/api/ops` | Write operations: content, users, roles, settings, UI, userPrefs | Role/permission checks |

### Syncing a Phone on the Same Wi-Fi

1. Run `./run.sh --lan` on the laptop.
2. Open **Siraaj → Sync & Account** (`/sync`) on the phone.
3. Set the server URL to `http://<LAPTOP-IP>:8080`.
4. Log in (e.g. `islam@gmail.com` / `super`) or sign up as a regular user.
5. For different networks, deploy `tools/sync_server.py` on a publicly reachable host (VPS/tunnel) and set its URL in the app.

---

## Build & Release

### Build Commands

```bash
# Android APK
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk

# Web (fully local resources, no CDN)
flutter build web --release --no-web-resources-cdn
# -> build/web/

# iOS (requires macOS + Xcode)
flutter build ipa --release

# Desktop
flutter build linux --release
flutter build windows --release
flutter build macos --release
```

### Release Checklist

1. Update version in `pubspec.yaml` and every platform config (`android`, `ios`, `macos`, `windows`, `linux`, `web/version.json`, home footer).
2. Update `CHANGES.md`, `AGENTS.md`, `README.md`, `README.ar.md`, `PLATFORMS.md`, `releases/README.md`.
3. Run:
   ```bash
   flutter analyze
   flutter test
   ```
4. Build APK and Web.
5. Verify:
   ```bash
   aapt2 dump badging build/app/outputs/flutter-apk/app-release.apk | head -2
   unzip -l build/app/outputs/flutter-apk/app-release.apk | grep -E "best_deeds|sunnah|app_banner|audio/adhan"
   cat build/web/version.json
   ```
6. Package assets:
   ```bash
   cp build/app/outputs/flutter-apk/app-release.apk "releases/Siraaj-2.6.0+18-android-release.apk"
   (cd build/web && zip -qr "../../releases/Siraaj-2.6.0+18-web.zip" .)
   zip -qr "releases/Siraaj-2.6.0+18-source.zip" \
     lib assets android ios linux macos web windows tools test docs \
     pubspec.yaml pubspec.lock README.md README.ar.md CHANGES.md AGENTS.md PLATFORMS.md run.sh analysis_options.yaml \
     -x "*/build/*" "*/ephemeral/*" "*.log"
   sha256sum releases/Siraaj-2.6.0+18-*
   ```
7. Create the GitHub Release `v2.6.0+18` and upload APK/Web/Source assets (GitHub converts `+` to `.` in asset URLs).
8. Remove older release files from `releases/` and the Desktop, copy the new APK to the Desktop, and update docs with checksums.

### Platforms

| Platform | Source Folder | Build Output | Status |
|---|---|---|---|
| **Android** | `android/` | `build/app/outputs/flutter-apk/app-release.apk` | ✅ Built & released |
| **Web** | `web/` | `build/web/` | ✅ Built & released (offline assets) |
| **iOS** | `ios/` | `build/ios/ipa/*.ipa` | ⚙️ Config ready; needs macOS + Xcode |
| **macOS** | `macos/` | `build/macos/Build/Products/Release/Siraaj.app` | ⚙️ Config ready; needs macOS + Xcode |
| **Windows** | `windows/` | `build/windows/x64/runner/Release/siraaj.exe` | ⚙️ Config ready; needs Windows + VS Build Tools |
| **Linux** | `linux/` | `build/linux/x64/release/bundle/` | ⚙️ Config ready; needs Linux GTK toolchain |

See [`PLATFORMS.md`](PLATFORMS.md) for permissions, platform settings and build details.

---

## Multi-Device Sync

- The **web build automatically uses its own origin** as the sync URL.
- **Android/desktop** set the URL from `/sync` (or `--dart-define=SYNC_URL=...`).
- First connection to an uninitialized server can bootstrap state from the device.
- Content libraries and UI configuration are served in `/api/state` even to viewers who never logged in.
- Writes require the right permission (`manage_content`, `manage_ui`, `manage_users`, `manage_roles`, `manage_settings`).
- User preferences sync per account; the server only returns the token owner's preferences.
- Local edits go to the outbox (`siraaj_sync_outbox_v1`) and are retried when online.
- The state file `data/sync_state.json` is excluded from git.
- **Security:** no Supabase keys or cloud secrets are embedded; the sync server is self-hosted.

---

## Offline-First Architecture

| Resource | Offline Strategy |
|---|---|
| Qur'an (114 surahs + Tafsir Muyassar) | Bundled JSON under `assets/quran/` |
| Recitations | `assets/audio/reciters/` — 703 MP3 files for 19 reciters + `audio/quran/` & `audio/surahs/` |
| Adhan & Salawat | 8 adhan + 5 salawat audio files in `assets/audio/adhan/` and Android `res/raw/` |
| Tones | 4 chimes + 6 tick sounds in `assets/audio/tones/` |
| Fonts | 4 fonts bundled in `assets/fonts/` (no Google Fonts download) |
| Icons & images | `assets/icons/` and `assets/images/`; admin uploads use local base64 data only |
| Qibla | Sensor/DeviceOrientation + manual slider; no network required |
| Prayer times | Local calculation via `adhan` + cached/city coordinates |
| Reminders | Native notifications (Android/iOS/macOS) or in-app timer engine (Web/desktop) |
| Best Deeds & Sunnah | Dart constant data, daily progress in SharedPreferences |
| Sync | Optional; local outbox keeps working when server is missing |
| Assistant | Free online models optional; fast local fallback works without internet |

**No `Image.network`** is used for app content. The web build uses `--no-web-resources-cdn` so CanvasKit and all assets are served locally.

---

## Testing & Quality Assurance

```bash
flutter analyze   # target: 0 errors / 0 warnings (legacy infos only)
flutter test      # 41 tests — all passing
```

### Test Coverage Summary

| Test File | Focus |
|---|---|
| `test/auth_content_test.dart` | Password hashing, roles/permissions, last-admin protection, content defaults and sync hooks |
| `test/features_test.dart` | Reminders, assistant commands, appearance models, icon rules, new Best Deeds/Sunnah data, sync client |
| `test/offline_test.dart` | 114 surahs, Tafsir data, bundled offline assets |
| `test/qibla_prayer_test.dart` | Qibla angle math, prayer time generation and ordering |
| `test/reciter_audio_test.dart` | 19 reciters and all 703 audio files exist and resolve correctly |
| `test/widget_test.dart` | Home/contact rendering, dashboard fresh-login gate, permission rejection |

### Manual Verification Checklist

- [x] Home banner shows bundled background image with readable text.
- [x] Best Deeds and Live the Sunnah open offline and render content.
- [x] Admin icon picker offers upload from device; uploaded icon renders on home.
- [x] User appearance screen offers fixed bundled icon picker per section.
- [x] APK version `2.6.0` / `18`, new icons and sound assets present.
- [x] Web build `version.json` = `2.6.0 / 18`.
- [x] Local server `/api/health` OK and `/version.json` updated.

---

## Release Artifacts

All releases are published at:
<https://github.com/Islam412/Siraaj-App/releases>

### Latest: `v2.6.0+18`

| Artifact | Size | SHA-256 |
|---|---|---|
| **APK** — `Siraaj-2.6.0.18-android-release.apk` | 115,338,361 bytes | `77a126b7a9a72909c8ac39bc8adab298f67913efbd4e20430615c7795561ad34` |
| **Web ZIP** — `Siraaj-2.6.0.18-web.zip` | 58,339,245 bytes | `8b2f78b22950e6fcdb694829e2211587c01460f73fe7db622f0861fca4b41592` |
| **Source ZIP** — `Siraaj-2.6.0.18-source.zip` | 70,203,136 bytes | `9c4ece1e87b4f1ae8ff0706e1c67092b8216b3ab38574f70ceac2684b123e99d` |

> **Release page:** <https://github.com/Islam412/Siraaj-App/releases/tag/v2.6.0%2B18>
> Download URLs replace `+` with `.` in asset names (e.g. `Siraaj-2.6.0.18-android-release.apk`).

Local artifacts:

- `releases/Siraaj-2.6.0+18-android-release.apk`
- `releases/Siraaj-2.6.0+18-web.zip`
- `releases/Siraaj-2.6.0+18-source.zip`
- Desktop copy: `/home/islam/Desktop/Siraaj-2.6.0+18-android-release.apk`
- Details: [`releases/README.md`](releases/README.md)

---

## Developer Contact

**Eng. Islam Hamdy** — App Developer

| Channel | Link / Contact |
|---|---|
| Portfolio | <https://islam-portfolio-phi.vercel.app/> |
| GitHub | <https://github.com/Islam412> |
| LinkedIn | <https://www.linkedin.com/in/islam-hamdy-62a94826b/> |
| Facebook | <https://www.facebook.com/people/Islam-Hamdy/pfbid02FXF5z1XE1H55YmmTCX9WxEZLkw34uY44hGGp6n4fFQngG3QEWLjadRYtEBKde6SBl/> |
| Instagram | <https://www.instagram.com/islam_hamdy412> |
| WhatsApp / Phone | `01127782279` |
| Email | `islam.124.hamdy@gmail.com` |

---

## Credits & Notes

- **Religious content:** Qur'anic text and Tafsir Muyassar are bundled locally; Hadith and Azkar are referenced to their sources. If you find any content issue or typo, please open an issue.
- **Audio:** bundled recitations and notification sounds are local assets; the derived notification tones are generated from bundled CC0 sources (see `assets/audio/`).
- **Screenshots:** captured from the actual running web build of version 2.5.0+17 and stored in `docs/screenshots/`.
- **Bilingual docs:** use the buttons at the top to switch between [English](README.md) and [Arabic](README.ar.md).
- **Changelog:** see [`CHANGES.md`](CHANGES.md) for the full version history.
- **Roadmap:** see [`docs/ROADMAP.md`](docs/ROADMAP.md).
- **Platform guide:** see [`PLATFORMS.md`](PLATFORMS.md).
- **Contributor/agent rules:** see [`AGENTS.md`](AGENTS.md).
- **License:** No open-source license file is included in this repository yet; contact the developer before redistributing.
