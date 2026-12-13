<div align="center">

<a href="https://github.com/widushan/Instivra-Student-Mobile-App">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/images/footer-logo.png" />
    <source media="(prefers-color-scheme: light)" srcset="./assets/images/instivra-logo.png" />
    <img src="./assets/images/instivra-logo.png" alt="Instivra — Student Mobile App" width="300" />
  </picture>
</a>

<h3>Your Learning, Organized in One Place.</h3>

<p>
  <strong>The official cross-platform Student Companion Mobile App for Instivra</strong> — built with Flutter &amp; Dart and powered by the live Laravel 12 Sanctum REST API, TiDB Cloud, and Cloudinary CDN so students can check enrolled classes, delivering teachers, 12-month fee payment status, official receipts, and their scannable Digital Student ID Card anywhere.
</p>

<p>
  <a href="https://instivra.vercel.app/">
    <img src="https://img.shields.io/badge/Marketing%20Site-instivra.vercel.app-1FBF84?style=for-the-badge&logo=vercel&logoColor=white" alt="Marketing Site" />
  </a>
  <a href="https://instivra.onrender.com/">
    <img src="https://img.shields.io/badge/Live%20API-instivra.onrender.com-0F2A24?style=for-the-badge&logo=render&logoColor=1FBF84" alt="Live API" />
  </a>
  <a href="#-testing--verification">
    <img src="https://img.shields.io/badge/Flutter%20Analyze-0%20Issues-147a55?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter Analyze Clean" />
  </a>
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-Cross%20Platform-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.14+-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Auth-Sanctum%20Bearer%20Token-1FBF84?style=flat-square&logo=laravel&logoColor=white" alt="Sanctum Auth" />
  <img src="https://img.shields.io/badge/Database-TiDB%20Cloud-E30C34?style=flat-square&logo=mysql&logoColor=white" alt="TiDB Cloud" />
  <img src="https://img.shields.io/badge/Media-Cloudinary%20CDN-3448C5?style=flat-square&logo=cloudinary&logoColor=white" alt="Cloudinary" />
  <img src="https://img.shields.io/badge/Targets-Android%20APK%20%7C%20iOS%20PWA%20%7C%20Web-0F2A24?style=flat-square" alt="Android iOS PWA Web" />
</p>

<p>
  <a href="#-about-instivra-student-app">About</a> &bull;
  <a href="#-architecture-overview">Architecture</a> &bull;
  <a href="#-screens--navigation">Screens</a> &bull;
  <a href="#-connected-rest-api-v1">Student API</a> &bull;
  <a href="#-design-system">Design System</a> &bull;
  <a href="#-project-structure">Structure</a> &bull;
  <a href="#-getting-started">Getting Started</a> &bull;
  <a href="#-android-apk--ios-pwa-deployment">Deploy</a> &bull;
  <a href="#-roadmap">Roadmap</a>
</p>

</div>

---

## ✨ About Instivra Student App

The **Instivra Student Mobile App** brings the full power of the [Instivra Web Management System](https://github.com/widushan/Institute-Management-System) Student Portal into a fast, pocket-ready Flutter experience for students across Android, iOS (PWA), and Web.

Students sign in using the exact email and password credentials provisioned by their Institute Admin — sharing one live database and authentication backbone across Web and Mobile:

- **Strict Student-Only Security:** Enforces `role == 'student'` on every Sanctum login and session restore; non-student tokens are immediately revoked.
- **Official Digital Student ID Card:** Renders the exact CR80 Instivra Student ID Card with institute logo & watermark, Cloudinary portrait, student code, and an authentic scannable **Code 39 Barcode** + landscape fullscreen scanner view.
- **12-Month Fee Clarity:** Interactive `< Year >` Jan–Dec grid per class so students can instantly verify paid vs. pending months and tap any paid month to inspect the verified payment receipt.
- **Zero-Friction Mobile UX:** Floating capsule 5-tab bottom navigation, pull-to-refresh on every screen, live class search/filtering, and tap-to-call teacher contacts.

---

## 🏗️ Architecture Overview

```mermaid
flowchart LR
    APP["Instivra Student App\n(Flutter — Android APK / iOS PWA / Web)"] -->|"Sanctum Bearer Token\n/api/v1/auth/* & /student/*"| API["Laravel 12 REST API\ninstivra.onrender.com"]
    WEB["Instivra Web Portal\n(Super Admin / Admin / Teacher / Student)"] -->|"Shared Auth & Data"| API
    API --> DB[("TiDB Cloud Starter\n(MySQL + TLS)")]
    API --> CDN["Cloudinary CDN\nInstitute Logos & Student Avatars"]
```

---

## 📱 Screens & Navigation

### Onboarding & Authentication
- **Curved Editorial Landing Screen:** Full-bleed 3D emerald desk illustration with an upward-curving white bottom arch, crisp transparent Instivra logo, Student-focused headline (*"Your Learning, Organized in One Place"*), **`Get Started →`** CTA pill, and clickable **`Powered by Instivra`** link (`https://instivra.vercel.app/`).
- **Branded Student Login Screen:** Mirrors the Instivra Web Login experience with concentric emerald backdrop rings, gradient-rimmed white card, Show/Hide password eye toggle, inline Laravel validation alerts, and automatic session persistence (`SharedPreferences`).

### Floating Capsule 5-Tab Bottom Navigation Bar

| Tab | Screen | Powered By | Key Capabilities |
| :--- | :--- | :--- | :--- |
| **🏠 Home** | `DashboardTab` | `GET /student/dashboard` | Institute logo & Student badge header, `< Month >` switcher, Dark Forest welcome hero with student avatar, `STU-xxxx` badge, **Circular Paid `%` Ring**, quick **My ID Card** button, 2×2 KPI cards (Enrolled Classes, Paid, Unpaid + Pending, Total Fees Paid), Enrolled Classes & Fee Status cards, and Recent Payment Receipts. |
| **🏫 Classes** | `ClassesTab` | `GET /student/classes` | `< Month >` switcher, live search, **`All \| Paid \| Unpaid`** filter pills, Grade & Subject tags, highlighted Mint **Delivering Teacher** sub-card with tap-to-call phone action, Full/Half/Free Card pill, monthly fee, and receipt number. |
| **🧾 Fees** | `PaymentsTab` | `GET /student/payments` | `< Year >` switcher, All-Time Total Fees Paid banner, and segmented toggle between the **12-Month Jan–Dec Tracker** per class (tap any paid month for the verified receipt sheet) and full **Receipts History**. |
| **🪪 ID Card** | `IdCardTab` & `StudentIdCardWidget` | `GET /student/profile` | Official CR80 **Digital Student ID Card** (Deep Navy header, Institute logo & uppercase serif title, overlapping student portrait, translucent Institute logo watermark, scannable **Code 39 Barcode**, issue date & diagonal accent) + **Fullscreen Landscape Scanner View** with pinch-to-zoom and verified identity summary. |
| **👤 Profile** | `ProfileTab` | `GET /student/profile`, `PUT /auth/password`, `POST /auth/logout` | Dark Forest student identity banner, Institute Workspace card, email/contact/NIC details, quick ID Card shortcut, **Change Password** dialog, Instivra link, and **Sign Out**. |

---

## 🔌 Connected REST API (`v1`)

Focused strictly on **Sanctum Authentication** and the **Student Portal** endpoints documented in Instivra's `/api-doc`:

| Method | Endpoint | Purpose |
| :---: | :--- | :--- |
| `POST` | `/api/v1/auth/login` | Authenticate student & issue Sanctum Bearer token (`device_name: instivra-student-mobile`) |
| `GET` | `/api/v1/auth/me` | Restore & validate active Student session on app startup |
| `PUT` | `/api/v1/auth/password` | Update student password from Profile screen |
| `POST` | `/api/v1/auth/logout` | Revoke current device Sanctum token on Sign Out |
| `GET` | `/api/v1/student/dashboard` | Enrolled classes count, Paid/Unpaid monthly KPIs, pending fees, and recent receipts |
| `GET` | `/api/v1/student/classes` | Detailed enrolled classes list with delivering teacher contact & monthly fee status |
| `GET` | `/api/v1/student/payments` | 12-month Jan–Dec payment tracker per class (`?year=YYYY`) & full receipt history |
| `GET` | `/api/v1/student/profile` | Student profile, institute branding & official Digital Student ID Card metadata |

---

## 🎨 Design System

100% aligned with the **Instivra** visual identity across [Marketing-Web](https://github.com/widushan/Instivra-Portfolio), [Web-Management-System](https://github.com/widushan/Institute-Management-System), and [Teacher Mobile App](https://github.com/widushan/Instivra-Teacher-Mobile-App):

| Token | Hex | Usage |
| :--- | :---: | :--- |
| **Primary Emerald** | `#1FBF84` | Primary CTAs, paid badges, active progress rings, verified indicators |
| **Deep Emerald** | `#179B6B` | Accent typography, gradient endpoints, links |
| **Dark Forest** | `#0F2A24` | Hero cards, active bottom nav pill, `Get Started` button, profile header |
| **ID Card Navy** | `#0A356B` | Official CR80 Digital Student ID Card header, accents & typography |
| **Soft Mint** | `#E8F8F1` | Teacher info cards, login canvas gradients, subtle surfaces |
| **Canvas Neutral** | `#F7FAF8` | App scaffold background for crisp card elevation |

- **Display / Headings:** `Playfair Display` (Editorial Serif via `google_fonts`)
- **Body / Interface:** `Plus Jakarta Sans` (Geometric Sans via `google_fonts`)

---

## 📁 Project Structure

```text
instivra_student_mobile_app/
├── assets/
│   └── images/
│       ├── instivra-logo.png             # Primary light-background brand logo
│       ├── footer-logo.png               # White-text dark-background logo
│       ├── instivra-icon.png             # Square Instivra emblem icon
│       ├── instivra-app-icon.png         # Android/iOS launcher icon artwork
│       └── landing-bg.jpg                # 3D emerald desk landing artwork
├── scripts/
│   └── vercel-build.sh                   # Automated Flutter Web build script for Vercel
├── vercel.json                           # Vercel SPA rewrites & PWA manifest headers
├── web/
│   ├── index.html                        # Branded "Instivra - Student" iOS PWA & favicons
│   ├── manifest.json                     # Instivra Student PWA manifest (#1FBF84 theme)
│   ├── favicon.ico                       # Instivra browser tab favicon
│   └── icons/favicon/                    # Full SVG / PNG / Apple Touch icon suite
├── lib/
│   ├── main.dart                         # App entry & Sanctum session gate
│   ├── core/
│   │   ├── config/api_config.dart        # Live Render API base URL & Student route constants
│   │   ├── theme/app_colors.dart         # Instivra brand & ID Card color tokens
│   │   ├── theme/app_theme.dart          # Material 3 theme & Playfair/Jakarta typography
│   │   └── utils/formatters.dart         # LKR currency, month math & date helpers
│   ├── models/
│   │   └── student_user.dart             # StudentUser & InstituteSummary models
│   ├── services/
│   │   ├── api_client.dart               # Sanctum Bearer HTTP client & error extractor
│   │   ├── auth_service.dart             # Login, strict Student role guard, password & logout
│   │   └── student_api_service.dart      # Typed client for all 4 Student Portal endpoints
│   ├── widgets/
│   │   ├── student_id_card_widget.dart   # Official CR80 Digital ID Card + Code 39 Barcode Painter
│   │   └── student_ui_components.dart    # Month/Year switchers, progress ring, badges, avatars
│   └── screens/
│       ├── landing_screen.dart           # Curved hero landing + Get Started + Instivra link
│       ├── login_screen.dart             # Branded Student login card with eye toggle
│       ├── student_home_screen.dart      # 5-tab floating capsule bottom navigation shell
│       └── tabs/
│           ├── dashboard_tab.dart        # Home overview, KPIs, enrolled classes & recent receipts
│           ├── classes_tab.dart          # Searchable enrolled classes & delivering teacher cards
│           ├── payments_tab.dart         # 12-month Jan–Dec tracker & full receipts history
│           ├── id_card_tab.dart          # Digital Student ID Card & fullscreen scanner mode
│           └── profile_tab.dart          # Student profile, Institute card, password & sign out
└── test/
    └── widget_test.dart                  # Landing → Login navigation widget tests
```

---

## ⚡ Getting Started

### Prerequisites
- **Flutter SDK** (`3.x`, Dart `^3.14.0`)
- Chrome (for Web mobile preview) or Android Studio / Xcode (for Android / iOS emulators)

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/widushan/Instivra-Student-Mobile-App.git
cd Instivra-Student-Mobile-App

# 2. Install Flutter dependencies
flutter pub get

# 3. Run against the live Render production API (default: https://instivra.onrender.com/api/v1)
flutter run -d chrome
# or on an Android / iOS device:
flutter run
```

### Pointing to a Local Laravel Backend (Optional)

Override `API_BASE_URL` at launch time without editing source files:

```bash
# Chrome / iOS Simulator
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1

# Android Emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

---

## 📦 Android APK & iOS PWA Deployment

### 1. Android Direct Install APK (`com.instivra.student`)

```bash
# Generate branded launcher icons (already included)
dart run flutter_launcher_icons

# Build production release APK
flutter build apk --release
```

Install the generated APK directly on any Android device:
```text
build/app/outputs/flutter-apk/app-release.apk
```

### 2. iPhone / iPad Instant App (Vercel PWA — No Mac Required)

This repository is pre-configured with [`vercel.json`](./vercel.json), [`scripts/vercel-build.sh`](./scripts/vercel-build.sh), `web/manifest.json`, and iOS `apple-touch-icon.png`:

1. Import **`widushan/Instivra-Student-Mobile-App`** into [Vercel](https://vercel.com/new) (select **Framework Preset: Other** — `vercel.json` automatically handles the Flutter Web build and outputs `build/web`).
2. Deploy to get a live HTTPS URL (e.g., `https://instivra-student.vercel.app`).
3. Open the URL in **iPhone Safari** → tap **Share** (`↑`) → tap **Add to Home Screen** → launch **Instivra Student** full-screen with the Instivra home screen icon.

---

## 🧪 Testing & Verification

```bash
# Static analysis (0 issues)
flutter analyze --no-pub

# Widget test suite
flutter test --no-pub

# Production Web bundle check
flutter build web --release
```

---

## 🗺️ Roadmap

- [x] **Phase 1:** Instivra Brand Identity, Favicons, Curved Landing Page & Sanctum Student Login
- [x] **Phase 2:** 5-Tab Floating Bottom Nav Shell — Dashboard, My Classes, 12-Month Fee Tracker & Receipts, Digital Student ID Card (Code 39 Barcode), Profile & Password Update
- [x] **Phase 3:** Production Android Release APK (`com.instivra.student`) & iOS Full-Screen PWA (Vercel Ready)
- [ ] **Phase 4:** Push Notifications (Fee Payment Confirmations, New Class Enrollments & Announcements)
- [ ] **Phase 5:** Read-Only Admin & Teacher Broadcast Inbox with Study Material / PDF Downloads

---

<div align="center">

Part of the **Instivra Ecosystem** — [Marketing Showcase](https://github.com/widushan/Instivra-Portfolio) &bull; [Web Management System &amp; API](https://github.com/widushan/Institute-Management-System) &bull; [Teacher Mobile App](https://github.com/widushan/Instivra-Teacher-Mobile-App) &bull; [Student Mobile App](https://github.com/widushan/Instivra-Student-Mobile-App)

Built with ❤️ for modern education institutes by <a href="https://pasindu-widushan.vercel.app/"><strong>Pasindu Widushan</strong></a>

</div>
