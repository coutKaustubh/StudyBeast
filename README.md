<p align="center">
  <img src="assets/app_icon.png" width="120" alt="StudyBeast Logo" />
</p>

<h1 align="center">StudyBeast</h1>
<p align="center"><b>Study Smarter, Not Harder</b></p>

<p align="center">
  AI-powered exam preparation Android app built for Indian students.<br/>
  Scan your notes → Gemini AI generates quiz questions & flashcards → Practice & track progress — all offline.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.41.6-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.11.4-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Gemini_AI-2.5_Flash-4285F4?logo=google&logoColor=white" alt="Gemini" />
  <img src="https://img.shields.io/badge/SQLite-Offline_First-003B57?logo=sqlite&logoColor=white" alt="SQLite" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/License-MIT-yellow?logo=opensourceinitiative&logoColor=white" alt="License" />
</p>

---

## 📖 Table of Contents

- [About](#-about)
- [Features](#-features)
- [Architecture](#-architecture)
- [Tech Stack](#-tech-stack)
- [Database Schema](#-database-schema)
- [Project Structure](#-project-structure)
- [Getting Started (Clone & Run)](#-getting-started-clone--run)
- [Building APK](#-building-apk)
- [Configuration](#-configuration)
- [How It Works](#-how-it-works)
- [Edge Cases & Known Behaviors](#-edge-cases--known-behaviors)
- [Android Permissions](#-android-permissions)
- [Screenshots](#-screenshots)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🧠 About

**StudyBeast** is an AI-powered exam preparation app purpose-built for Indian students. The core idea is dead simple — take a photo of **any textbook page, handwritten notes, or whiteboard**, and the app instantly converts it into **quiz questions, flashcards, and study material** using **Google Gemini AI**. No manual typing needed.

### The Problem It Solves

Students spend hours manually creating notes and question banks before exams. StudyBeast eliminates this completely. Just scan your notes and Gemini AI does everything — reads the content, understands it, and creates exam-ready questions automatically.

### Target Audience

Indian school and college students preparing for exams like **JEE**, **NEET**, **Board exams**, **Semester exams**, or **any subject test** across any board (CBSE, ICSE, State boards, etc.)

### What Makes StudyBeast Special

| Feature | Why It Matters |
|---|---|
| 📝 Handwritten note recognition | Most apps fail on handwriting — StudyBeast's Gemini vision handles it |
| 🇮🇳 Hindi + English mixed content | Supports Hinglish/bilingual notes common in Indian classrooms |
| 📴 Fully offline after generation | SQLite stores everything locally — no internet needed to review |
| 🧠 Spaced repetition for flashcards | Weak cards appear more frequently using known/unknown scoring |
| 🤖 AI coaching insights | Not just raw data — Gemini generates personalized study advice |
| 📚 Works for ANY subject/exam | Subject-agnostic — Physics, History, Law, Medicine, anything |
| ⏱️ Exam countdown system | Per-subject exam dates with live countdown on dashboard |
| 🔥 Streak tracking | Daily study streak system with 7-day activity visualization |

---

## ✨ Features

### Core AI Features
- **📸 Scan & Extract** — Take photos of notes/textbooks or upload images; Gemini vision OCR extracts all text including handwritten content
- **⚡ AI Question Generation** — Automatically generates MCQs, True/False, and Fill-in-the-Blank questions from extracted text
- **🃏 Auto Flashcards** — Generates front/back flashcards from study material in the same API call
- **🤖 Doubt Solver** — Chat with Gemini AI as a personal tutor; supports Hinglish and India-relevant examples
- **📊 AI Analytics Insights** — Gemini analyzes your performance data and provides actionable study advice
- **💬 Motivational Messages** — AI generates personalized encouragement after each quiz based on your score

### Study & Practice
- **🎯 Animated Quiz Mode** — Timed quizzes with per-question countdown timer, circular timer animation, color-coded answer feedback
- **🔄 3D Flip Flashcards** — Perspective-transformed card flip animation with swipe gestures (left = don't know, right = know)
- **📋 Question Type Filters** — Choose MCQ, True/False, Fill-in-the-Blank individually or in combination
- **⚙️ Quiz Customization** — Configurable difficulty (Easy/Medium/Hard/Mixed), question count slider (5-30), material-specific quizzes
- **♻️ Retry Unknown Cards** — After completing a flashcard deck, retry only the cards you marked as unknown

### Progress Tracking
- **📈 Analytics Dashboard** — Pie chart for overall accuracy, bar chart for per-subject performance
- **🔥 Streak System** — Consecutive study day tracking with 7-day dot visualization on dashboard
- **📉 Weak Topic Detection** — Surfaces questions you consistently get wrong (≥2 incorrect attempts)
- **🏆 Best Subject & Most Improved** — Identifies your strongest subject and tracking improvement
- **📅 Time Filters** — Filter analytics by This Week / This Month / All Time
- **📊 Study Minutes Chart** — Line chart showing daily study minutes for the past 7 days

### User Experience
- **🎨 Dark Mode UI** — Sleek, purpose-built dark theme with curated color palette
- **🔔 Daily Reminders** — Configurable local notifications for daily study at custom time
- **⏰ Exam Countdown** — Live days/hours/minutes countdown to your next exam on home screen
- **👤 Profile Customization** — Editable name, email, password, avatar accent color
- **📱 Material Design 3** — Built with Flutter's latest Material 3 design system
- **🏠 5-Tab Navigation** — Home, Subjects, Scan, Analytics, Account

---

## 🏗 Architecture

The app follows a clean **Provider-based MVVM** pattern:

```
┌─────────────────────────────────────────────────────┐
│                    UI Layer                          │
│  Screens (15) → Widgets (11) → Animations           │
├─────────────────────────────────────────────────────┤
│                State Management                     │
│  Provider (8 ChangeNotifierProviders)                │
│  AuthProvider · SubjectProvider · QuizProvider       │
│  FlashcardProvider · AnalyticsProvider               │
│  DashboardProvider · HomeNavProvider                 │
│  ScanContextProvider                                │
├─────────────────────────────────────────────────────┤
│                 Service Layer                       │
│  GeminiService (Vision + Text AI)                   │
│  ImageService (Camera + Gallery)                    │
│  NotificationService (Local Notifications)          │
├─────────────────────────────────────────────────────┤
│                  Data Layer                         │
│  DbHelper (SQLite via sqflite)                      │
│  SharedPreferences (session + settings)             │
│  Models (8 data classes)                            │
└─────────────────────────────────────────────────────┘
```

### Key Design Decisions

| Decision | Rationale |
|---|---|
| **SQLite (sqflite)** over Firebase | Zero-cost, offline-first, no internet dependency for content already generated |
| **Provider** over Riverpod/BLoC | Simpler API, sufficient for this app's complexity, lower learning curve |
| **SHA-256 password hashing** | Local-only auth (no server), hashed via `crypto` package, never stored in plaintext |
| **Session via SharedPreferences** | `user_id` persisted locally; auto-restored on app launch |
| **Gemini API key via `--dart-define`** | Compile-time injection prevents accidental exposure in source |
| **Timezone: Asia/Kolkata default** | Target audience is Indian students; UTC fallback if TZ data fails |

---

## 🛠 Tech Stack

| Category | Technology |
|---|---|
| **Framework** | Flutter 3.41.6 (Dart 3.11.4) |
| **AI Engine** | Google Gemini 2.5 Flash (`google_generative_ai: ^0.4.3`) |
| **Database** | SQLite via `sqflite: ^2.3.0` |
| **State Management** | Provider (`provider: ^6.1.2`) |
| **Charts** | `fl_chart: ^0.68.0` |
| **Notifications** | `flutter_local_notifications: ^17.0.0` |
| **Camera/Gallery** | `image_picker: ^1.1.0` + `camera: ^0.11.0` |
| **Permissions** | `permission_handler: ^11.3.0` |
| **Animations** | Lottie (`lottie: ^3.1.0`) + Shimmer (`shimmer: ^3.0.0`) |
| **Crypto** | SHA-256 via `crypto: ^3.0.3` |
| **Timezone** | `timezone: ^0.9.4` |
| **Date Formatting** | `intl: ^0.19.0` |
| **Session Storage** | `shared_preferences: ^2.2.0` |

---

## 🗃 Database Schema

The app uses a single SQLite database (`studybeast.db`) with 8 tables:

```sql
-- User accounts (local auth)
users (id, name, email, password_hash, avatar_color, created_at)

-- Subject categories
subjects (id, user_id, name, emoji, color, exam_date, created_at)

-- Raw extracted text from scans
study_materials (id, user_id, subject_id, title, raw_text, image_path, created_at)

-- AI-generated quiz questions
questions (id, material_id, subject_id, user_id, question_text,
           option_a..d, correct_answer, question_type, difficulty,
           times_seen, times_correct, last_seen, created_at)

-- AI-generated flashcards
flashcards (id, material_id, subject_id, user_id, front_text, back_text,
            known_count, unknown_count, last_reviewed, created_at)

-- Quiz attempt records
quiz_sessions (id, user_id, subject_id, total_questions, correct_answers,
               time_taken_seconds, difficulty, created_at)

-- Daily study activity
study_streaks (id, user_id, date, minutes_studied)

-- Exam date tracking
exam_countdowns (id, user_id, subject_id, exam_date, exam_name)
```

**Relationships:**
- `questions` and `flashcards` → linked to both `study_materials.id` and `subjects.id`
- All user data is scoped to `user_id` — multi-user capable
- Material creation is atomic (material + questions + flashcards inserted in a single DB transaction)

---

## 📁 Project Structure

```
studybeast/
├── lib/
│   ├── main.dart                    # App entry point, MultiProvider setup
│   ├── constants.dart               # Design tokens, colors, strings, API config
│   │
│   ├── database/
│   │   └── db_helper.dart           # SQLite schema, CRUD, queries (700 lines)
│   │
│   ├── models/                      # Data classes (fromMap/toMap)
│   │   ├── user_model.dart
│   │   ├── subject_model.dart
│   │   ├── material_model.dart
│   │   ├── question_model.dart
│   │   ├── flashcard_model.dart
│   │   ├── quiz_session_model.dart
│   │   ├── streak_model.dart
│   │   └── exam_countdown_model.dart
│   │
│   ├── providers/                   # State management (ChangeNotifier)
│   │   ├── auth_provider.dart       # Login, register, session persistence
│   │   ├── subject_provider.dart    # Subject CRUD
│   │   ├── quiz_provider.dart       # Quiz state machine, scoring
│   │   ├── flashcard_provider.dart  # Deck loading, spaced repetition
│   │   ├── analytics_provider.dart  # Performance aggregation
│   │   ├── dashboard_provider.dart  # Home screen data
│   │   ├── home_nav_provider.dart   # Bottom nav index
│   │   └── scan_context_provider.dart # Pre-selected subject for scan
│   │
│   ├── screens/                     # Full-page UI screens
│   │   ├── splash_screen.dart       # Animated splash + session check
│   │   ├── login_screen.dart        # Email/password login
│   │   ├── register_screen.dart     # Account creation
│   │   ├── home_screen.dart         # 5-tab NavigationBar host
│   │   ├── dashboard_screen.dart    # Stats, streak, recent activity
│   │   ├── subjects_screen.dart     # Subject grid with CRUD
│   │   ├── subject_detail_screen.dart # Materials, quiz launch, flashcards
│   │   ├── scan_screen.dart         # Camera/gallery/text → AI pipeline
│   │   ├── quiz_screen.dart         # Timed quiz with MCQ/TF/Fill
│   │   ├── quiz_result_screen.dart  # Score, accuracy, AI motivation
│   │   ├── flashcard_screen.dart    # Swipeable 3D flip cards
│   │   ├── analytics_screen.dart    # Charts, weak topics, AI insight
│   │   ├── doubt_solver_screen.dart # Chat interface with Gemini
│   │   ├── exam_countdown_screen.dart # Exam date picker
│   │   └── account_screen.dart      # Profile, settings, data wipe
│   │
│   ├── services/                    # Business logic / external APIs
│   │   ├── gemini_service.dart      # All Gemini AI calls (5 methods)
│   │   ├── image_service.dart       # Camera + photo permission wrapper
│   │   └── notification_service.dart # Daily reminder scheduling
│   │
│   ├── utils/                       # Helpers
│   │   ├── app_page_route.dart      # Slide-fade page transition
│   │   ├── app_permissions.dart     # Runtime permission request helpers
│   │   └── password_util.dart       # SHA-256 password hashing
│   │
│   └── widgets/                     # Reusable UI components
│       ├── animated_card.dart       # Scale/fade in animation
│       ├── circular_timer.dart      # Quiz countdown ring
│       ├── count_up_text.dart       # Animated number counter
│       ├── dashboard_streak_card.dart # 7-day streak visualization
│       ├── flashcard_widget.dart     # 3D perspective flip card
│       ├── gradient_bounce_button.dart # Animated CTA button
│       ├── question_card.dart       # Question display card
│       ├── shimmer_card.dart        # Loading placeholder
│       ├── stat_card.dart           # Dashboard statistic tile
│       ├── streak_widget.dart       # Streak dot row
│       └── subject_card.dart        # Subject grid tile
│
├── assets/
│   └── app_icon.png                 # App launcher icon
│
├── android/                         # Android platform config
│   └── app/
│       ├── build.gradle.kts         # Min SDK, app ID, desugaring
│       └── src/main/AndroidManifest.xml # Permissions
│
├── .env                             # Local Gemini API key (git-ignored)
├── .gitignore                       # Ignores .env, build/, .dart_tool/
├── pubspec.yaml                     # Dependencies & project config
└── analysis_options.yaml            # Lint rules
```

---

## 🚀 Getting Started (Clone & Run)

### Prerequisites

| Requirement | Version | Check |
|---|---|---|
| **Flutter SDK** | ≥ 3.5.0 (tested on 3.41.6) | `flutter --version` |
| **Dart SDK** | ≥ 3.5.0 (bundled with Flutter) | `dart --version` |
| **Android SDK** | API 21+ (Android 5.0 Lollipop) | Android Studio SDK Manager |
| **JDK** | 17 | `java -version` |
| **Gemini API Key** | Free from [Google AI Studio](https://aistudio.google.com/apikey) | — |
| **Physical device or Emulator** | Android 5.0+ | — |

> ⚠️ **Camera features** require a physical device. Emulators can simulate gallery picks but not real camera captures.

### Step-by-Step Setup

```bash
# 1. Clone the repository
git clone https://github.com/YOUR_USERNAME/StudyBeast.git
cd StudyBeast

# 2. Install Flutter dependencies
flutter pub get

# 3. Create your environment file
#    Create a file named .env in the project root:
echo GEMINI_API_KEY=your_api_key_here > .env

# 4. Verify your Flutter installation
flutter doctor

# 5. Connect an Android device or start an emulator
flutter devices

# 6. Run the app (with API key injection)
flutter run --dart-define-from-file=.env
```

### Alternative: Pass API Key Directly

If you don't want to use a `.env` file:

```bash
flutter run --dart-define=GEMINI_API_KEY=AIzaSyYOUR_API_KEY_HERE
```

### Get Your Gemini API Key

1. Go to [Google AI Studio](https://aistudio.google.com/apikey)
2. Sign in with your Google account
3. Click **"Create API Key"**
4. Copy the key and paste it into your `.env` file

> 💡 The free tier of Gemini API is sufficient for development and personal use.

---

## 📦 Building APK

### Debug APK (for testing)

```bash
flutter build apk --debug --dart-define-from-file=.env
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK

```bash
# Single fat APK
flutter build apk --release --dart-define-from-file=.env

# Split by architecture (recommended — smaller APKs)
flutter build apk --release --split-per-abi --dart-define-from-file=.env
```

Output: `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (and others)

> ⚠️ **Important:** The `--dart-define-from-file=.env` flag is **required** in all build commands. Without it, the Gemini API key won't be compiled into the app and all AI features will show a "Gemini API key" hint instead.

### Release Signing

The current `build.gradle.kts` uses debug signing for release builds. For Play Store distribution, you must:

1. Generate a keystore: `keytool -genkey -v -keystore ~/studybeast-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias studybeast`
2. Create `android/key.properties` with your keystore path, password, and alias
3. Update `android/app/build.gradle.kts` to reference the keystore in the release signing config

---

## ⚙️ Configuration

### Environment Variables

| Variable | Required | Description |
|---|---|---|
| `GEMINI_API_KEY` | ✅ Yes | Google Gemini API key for all AI features |

### App Constants (`lib/constants.dart`)

| Constant | Default | Description |
|---|---|---|
| `kGeminiModel` | `gemini-2.5-flash` | Gemini model identifier |
| `kAppName` | `StudyBeast` | Display name used in notifications |
| `kAvatarColorPresets` | 8 hex colors | User avatar accent color options |
| `kSubjectEmojiPicker` | 20 emojis | Available emojis for subject creation |
| `kSubjectAccentColors` | 8 hex colors | Subject card accent colors |

### Android Configuration

| Setting | Value | File |
|---|---|---|
| Application ID | `com.example.studybeast` | `android/app/build.gradle.kts` |
| Min SDK | Flutter default (21) | `android/app/build.gradle.kts` |
| Java Version | 17 | `android/app/build.gradle.kts` |
| Core Library Desugaring | Enabled | Required for `flutter_local_notifications` |

---

## 🔄 How It Works

### The Scan → Generate → Practice Pipeline

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  📸 Capture   │ ──→ │  🔍 Extract  │ ──→ │  🤖 Generate │
│  Photo/Upload │     │  Gemini      │     │  Questions + │
│  /Type Text   │     │  Vision OCR  │     │  Flashcards  │
└──────────────┘     └──────────────┘     └──────────────┘
                                                 │
                     ┌──────────────┐     ┌──────┴───────┐
                     │  📊 Track    │ ←── │  💾 SQLite   │
                     │  Performance │     │  Transaction │
                     └──────────────┘     └──────────────┘
```

1. **Input**: Student captures a photo (camera/gallery) or types/pastes text
2. **OCR**: Gemini Vision analyzes the image and extracts all text (handles handwriting + mixed languages)
3. **Generation**: Gemini text model generates questions + flashcards from the extracted content; response is structured JSON
4. **Storage**: Material, questions, and flashcards are saved atomically in a single SQLite transaction
5. **Practice**: Student takes quizzes (timed, with types/difficulty filters) or reviews flashcards (3D flip, spaced repetition)
6. **Analytics**: Quiz results + streak data → visualized via charts + AI-generated insights

### Gemini AI Calls (5 methods)

| Method | Purpose | Input → Output |
|---|---|---|
| `extractTextFromImage()` | Vision OCR | Image bytes → extracted text |
| `generateQuestionsAndFlashcards()` | Content generation | Study text → JSON `{questions[], flashcards[]}` |
| `solveDoubt()` | Personal tutor | Chat messages → AI response |
| `generateAnalyticsInsight()` | Study coaching | Performance JSON → coaching sentence |
| `generateMotivationalMessage()` | Post-quiz motivation | Score/total → motivational sentence |

---

## ⚠️ Edge Cases & Known Behaviors

### AI / Gemini

| Edge Case | Behavior |
|---|---|
| **No API key configured** | All AI features show a yellow hint tile with instructions. Non-AI features (quizzes with existing questions, flashcards) work normally. |
| **API key invalid or quota exhausted** | Snackbar "AI unavailable, try again" is shown. Operations silently fail; no crash. |
| **Gemini returns malformed JSON** | `_stripCodeFence()` removes markdown fences. `jsonDecode` failure is caught and re-thrown — user sees error toast. |
| **Gemini returns no questions** | "No questions returned. Try again." toast. Material is NOT saved to DB. |
| **Very short/ambiguous text input** | Gemini may return generic or low-quality questions. No minimum text length is enforced beyond empty check. |
| **Non-English / Hinglish content** | Gemini supports Hindi + English mixed content. Prompts explicitly instruct Hinglish responses in the doubt solver. |
| **Image with no readable text** | Gemini returns an empty or minimal string. The extracted text box appears empty; user can still manually type. |
| **Large images** | Image quality is capped at 85% via `ImagePicker(imageQuality: 85)`. Very large images may still hit Gemini's token limits. |

### Authentication

| Edge Case | Behavior |
|---|---|
| **Duplicate email registration** | Check via `emailExists()` before insert + SQLite UNIQUE constraint as fallback. Returns "This email is already registered." |
| **Case-insensitive email** | All email lookups use `LOWER(email) = LOWER(?)`. Emails are compared case-insensitively. |
| **Password requirements** | ≥ 6 characters + at least one digit. Enforced only on registration and password change. |
| **Session persistence** | `user_id` stored in SharedPreferences. Survives app kills. Cleared on explicit logout. |
| **User row deleted externally** | If the persisted `user_id` no longer exists in DB, `_loadUserRow` sets user to null, effectively logging out. |

### Quiz

| Edge Case | Behavior |
|---|---|
| **No questions exist for a subject** | "No questions loaded." empty state in quiz screen. |
| **Timer reaches 0** | Auto-submits with `timedOut: true`. Answer is recorded as incorrect. |
| **No question types selected** | "Pick at least one question type." toast. Generation blocked. |
| **Fill-in-the-blank empty submission** | Treated as skipped. Recorded as incorrect. |
| **Question count exceeds available** | `pickQuestionsForQuiz` uses `LIMIT` — returns whatever is available. Quiz proceeds with fewer questions. |
| **Random question order** | Queries use `ORDER BY RANDOM()`. Every quiz session gets shuffled questions. |

### Flashcards

| Edge Case | Behavior |
|---|---|
| **No flashcards for a subject** | "No flashcards yet. Generate from Scan." empty state. |
| **All cards known** | After retry, if no unknown cards remain, the full deck is reloaded. |
| **Spaced repetition sort** | Cards sorted by `(unknownCount - knownCount)` descending. Cards you struggle with appear first. |
| **Swipe gesture sensitivity** | Drag threshold is 60px horizontally. Smaller drags are ignored. |

### Database

| Edge Case | Behavior |
|---|---|
| **First app launch** | SQLite database + all 8 tables created automatically via `onCreate`. |
| **Subject deletion** | Cascading delete: removes all questions, flashcards, materials, quiz sessions, and exam countdowns linked to that subject. |
| **"Clear all data" in Account** | Deletes all study data rows for the user but preserves the user account row. |
| **Concurrent access** | SingleTon `DbHelper.instance` ensures one DB connection. SQLite handles limited concurrency. |

### Notifications

| Edge Case | Behavior |
|---|---|
| **Notification permission denied** | Reminder silently fails to schedule. No crash. `debugPrint` logs the error. |
| **Scheduled time already passed today** | Automatically schedules for the next day. |
| **App not running at scheduled time** | `exactAllowWhileIdle` + `RECEIVE_BOOT_COMPLETED` ensures delivery even if phone was restarted. |

### Network

| Edge Case | Behavior |
|---|---|
| **No internet during scan** | Gemini API call fails. "AI unavailable" toast. Existing offline content is unaffected. |
| **No internet for doubt solver** | Same "AI unavailable" toast. Chat messages typed before the error are preserved in local state. |
| **Slow network** | No explicit timeout is set (uses `google_generative_ai` defaults). Large images may take 5-15 seconds. |

---

## 🔐 Android Permissions

Declared in `AndroidManifest.xml`:

| Permission | Purpose |
|---|---|
| `CAMERA` | Capturing photos of notes/textbooks |
| `READ_MEDIA_IMAGES` | Picking images from gallery (Android 13+) |
| `READ_EXTERNAL_STORAGE` | Picking images from gallery (Android ≤ 12, `maxSdkVersion=32`) |
| `POST_NOTIFICATIONS` | Daily study reminder notifications |
| `RECEIVE_BOOT_COMPLETED` | Re-scheduling reminders after device reboot |
| `VIBRATE` | Notification vibration feedback |
| `SCHEDULE_EXACT_ALARM` | Precise daily reminder scheduling |

All permissions are requested **at runtime** when the feature is first used. The app gracefully degrades if permissions are denied.

---

## 🖼 Screenshots

> _Screenshots coming soon. Build and run the app to see the full UI!_

---

## 🤝 Contributing

Contributions are welcome! Here's how to get started:

### Development Setup

```bash
# Fork and clone
git clone https://github.com/YOUR_USERNAME/StudyBeast.git
cd StudyBeast

# Install dependencies
flutter pub get

# Create local env
echo GEMINI_API_KEY=your_key > .env

# Run in debug mode
flutter run --dart-define-from-file=.env
```

### Code Style

- Follow the existing patterns in the codebase
- Use `AppColors` and `AppStrings` from `constants.dart` — no hardcoded colors or strings
- All new screens should use `buildSlideFadeRoute()` for navigation transitions
- All new providers should be registered in `main.dart`'s `MultiProvider`
- Database operations go in `DbHelper` — screens should never call `sqflite` directly

### Adding a New Feature

1. **Model** → Create in `lib/models/` with `fromMap()` / `toMap()`
2. **Database** → Add table in `DbHelper._init()` and CRUD methods in `DbHelper`
3. **Provider** → Create `ChangeNotifier` in `lib/providers/`, register in `main.dart`
4. **Service** → External API calls go in `lib/services/`
5. **Screen** → Create in `lib/screens/`, use Provider for state
6. **Widget** → Reusable components go in `lib/widgets/`

### Commit Convention

```
feat: add spaced repetition algorithm
fix: handle empty Gemini response gracefully
docs: update README with build instructions
refactor: extract quiz timer into separate widget
```

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

<p align="center">
  Built with ❤️ for Indian students preparing for their exams.<br/>
  <b>StudyBeast — Study Smarter, Not Harder 🚀</b>
</p>
