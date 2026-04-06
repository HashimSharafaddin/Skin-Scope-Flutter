# 📱 Skin Scope

> **Tagline:** ✨ Your pocket companion for skin awareness—capture, analyze, and learn with a bilingual, mobile-first experience.

---

## 💡 Project idea and aim

**Skin Scope** is a **Flutter** mobile app that talks to a **Skin Check** backend so users can **📸 photograph skin areas**, get **AI-assisted analysis** (limitations apply—see [Disclaimer](#disclaimer)), read **news** and **localized health tips**, manage **profile & history**, and use the app in **Arabic or English**. The goal is **awareness** and **organized follow-up**, not replacing professional care.

---

## ✨ Features

| Emoji | Feature |
|-------|---------|
| 🎓 | **Onboarding & auth** — first-run onboarding, register/login, password show/hide, confirm password where used |
| 🔬 | **Diagnosis flow** — camera/gallery, crop, API submit, results with **hero** transitions, **ratings**, history **delete** |
| 📜 | **History** — list, pull-to-refresh, delete, open result details |
| 🏠 | **Home** — greeting, **random health tips** (horizontal cards), recent diagnosis strip, **news** feed + details |
| 👤 | **Profile** — profile & **edit profile**, **About** & **Privacy** from JSON, exit **confirm** on main back |
| 🌍 | **i18n** — **easy_localization** AR/EN; **Cairo** fonts for Arabic |
| ✨ | **UX** — **shimmer** loaders, **cached** network images, bottom nav shell, **Auto Route** |

---

## 🧰 Tech stack

| Layer | Technology |
|--------|------------|
| 📱 Framework | **Flutter** (Dart SDK ≥ 3.4.4) |
| 🧭 Navigation | **auto_route** + codegen |
| 🔄 State | **flutter_bloc** |
| 🌐 Networking | **Dio** (`RequestManager` / repository) |
| 💉 DI | **get_it** |
| 🌍 i18n | **easy_localization** |
| 🖼️ Images | **cached_network_image**, **image_picker**, **image_cropper** |
| 🎨 UI | **Material**, theme, **shimmer**, **stylish_bottom_bar**, **persistent_bottom_nav_bar_v2** |
| 📦 Assets | **flutter_gen** (`ProjectAssets`) |

---

## 🏗️ Architecture

- 🧱 **Layers:** `presentation` (screens, blocs, widgets) → `domain` (models, repo) → `data` (Dio, endpoints, DTOs).
- 🧭 **Routing:** `AppRouter` + generated `app_router.gr.dart`; custom transitions per route.
- 🔄 **State:** **Bloc** per feature (`AuthBloc`, `MainBloc`, `DiagnoseBloc`, `HistoryBloc`, …) via **GetIt** (`injection_container.dart`).
- 🔌 **API:** **`AppRepository`** + **Bearer** token in **SharedPreferences**.
- ⚙️ **Config:** `lib/config/` — theme, colors, strings, dimensions, endpoints.

---

## 📂 Project structure

```
lib/
├── main.dart
├── config/                 # 🎨 Theme, colors, strings, generated assets/fonts
├── config/app/
├── data/network/           # 🌐 Dio, endpoints, serializers
├── domain/
│   ├── models/
│   ├── repository/
│   ├── request/
│   └── response/
├── injection_container.dart
├── presentation/
│   ├── screens/            # 🖥️ splash, onboarding, auth, main, home, diagnose, history, profile, news, tips, about, privacy…
│   └── sharedWidgets/
├── routes/                 # 🧭 app_router.dart, app_router.gr.dart
└── utils/                  # 🛠️ helpers, health tips loader, prefs
assets/
├── translations/
├── data/                   # 📄 health_tips.json, about.json, privacy_policy.json…
├── img/
└── fonts/
```

---

## ⚙️ Installation and setup

### 📋 Prerequisites

- 📱 **Flutter SDK** (Dart `>=3.4.4 <4.0.0`)
- 🛠️ **Android Studio** / **Xcode** (emulators or devices)
- 🔌 **Backend API** reachable from the device (set base URL in config)

### 💻 Local build

1. 📥 **Clone** and enter the folder:
   ```bash
   cd SkinCheckAppFlutter
   ```

2. 📦 **Dependencies:**
   ```bash
   flutter pub get
   ```

3. 🔧 **Codegen** (routes, assets):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   flutter gen-l10n   # optional if you use generated l10n
   ```

4. 🔗 **API URL** — point `lib/config/constants.dart` (or your env) to your Django backend.

5. 🚀 **Run:**
   ```bash
   flutter run
   ```

### 📲 Release builds (overview)

- 🤖 **Android:** signing in `android/app/build.gradle` → `flutter build apk` / `flutter build appbundle`
- 🍎 **iOS:** `ios/Runner.xcworkspace`, signing team → `flutter build ios`

---

## 📷 Screenshots

> 📌 *Add screenshots here: splash, home, diagnose, results, history, profile…*

| Placeholder | Description |
|-------------|-------------|
| 🖼️ | *(empty — add images later)* |

---

## Disclaimer

⚠️ Skin Scope is **not a medical device** and does **not** replace professional examination, diagnosis, or treatment. AI-assisted results may be **wrong or incomplete**. **Always** see a **licensed dermatologist** for skin concerns. Use is at **your own risk**; developers are **not liable** for decisions based on the app or API.

---

*📄 Skin Scope Flutter client — update API URLs and store metadata before production.*
