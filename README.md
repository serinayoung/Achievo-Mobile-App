# Achievo 🤖✅

**A gamified to-do app where your tasks feed an adorable robot mascot, Achi.**

Achievo turns productivity into a game: complete tasks to earn coins, then spend them dressing up Achi and decorating its room. Achi reacts to your progress with Lottie-powered animations — sad when your list is empty, waving while you work, and celebrating when everything is done.

## ✨ Features

- **Task management** — add, edit, complete, and delete tasks with priorities (Low / Medium / Urgent) and categories (Business, Fitness, Academic, Personal Goals)
- **Reactive mascot** — Achi's mood and animations change based on your task list
- **Coins & rewards** — earn 10 coins per completed task; spend them in the shop
- **Mascot shop** — 10 accessories (caps, headphones, glasses, jackets…) and 10 room decorations (Tech Lab, Cozy Room, Space Station…)
- **Camera OCR** — capture printed text with your camera and turn it into a task, or update an existing one (Google ML Kit text recognition)
- **Daily login streaks** — check in on your profile each day to grow your streak
- **Stats dashboard** — overview of total, completed, and incomplete tasks with category and priority breakdowns
- **Daily motivational quotes** — swipeable quotes on the home screen
- **Light & dark mode**
- **Login with saved history** — username autofill from previous logins

## 🛠 Tech Stack

| Layer | Packages |
|---|---|
| State management | `provider` |
| Animations | `lottie` |
| Persistence | `shared_preferences` |
| OCR | `google_mlkit_text_recognition`, `image_picker` |
| Speech | `speech_to_text` |
| UI | `google_fonts`, `cupertino_icons` |

Built with Flutter (Dart SDK `^3.7.2`).

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.29 or later)

### Run the app

```bash
git clone <your-repo-url>
cd achievo_mobile_app
flutter pub get
flutter run
```

### Supported platforms

Android · iOS · Web · Windows · macOS · Linux

> Camera OCR and speech features work best on mobile devices.

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry, routing, providers
├── models/                   # Data models
├── providers/                # User, settings, mascot, task state
├── screens/
│   ├── login_screen.dart
│   ├── home_screen.dart          # Tasks, mascot, quotes, OCR capture
│   ├── profile_screen.dart       # Avatar, login streak
│   ├── settings_screen.dart      # Dark mode, notifications
│   ├── user_overview_screen.dart # Stats dashboard
│   └── mascot_decoration_screen.dart  # Shop
├── services/
│   └── text_scan_service.dart    # Camera + ML Kit OCR
├── voice_input_widget.dart       # Speech-to-text input
└── widgets/                  # Reusable UI components
```

## 📸 Screenshots

<!-- Add screenshots here, e.g.:
| Home | Shop | Profile |
|---|---|---|
| ![Home](screenshots/home.png) | ![Shop](screenshots/shop.png) | ![Profile](screenshots/profile.png) -->
_Coming soon._

## 📄 License

This project is open source. See the repository for license details.
