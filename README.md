# CalloraLang

> **Platform:** Android & Web (Flutter, Material 3)  
> **Package ID:** `com.example.calloralang`  
> **Architecture:** 100% Offline-First (`shared_preferences` local persistence)  
> **Version:** `1.0.0+1`

---

## Description

**CalloraLang** is a professional, offline-first English learning mobile application designed for students and professionals building real-world fluency from CEFR A1 (Beginner) to C1 (Advanced). It pairs structured lessons with interactive practice drills, a searchable vocabulary & idioms dictionary, and motivating daily progress tracking — all working seamlessly without requiring an account or internet connection.

## Key Features

- **Login & Sign Up (Email + Password):** Beautiful, responsive authentication flow with Sign In / Create Account mode switcher, inline validation, password visibility toggles, live password strength meter, Keep me signed in, local Forgot Password reset sheet, theme toggle, Continue as Guest option, and per-user salted SHA-256 credential storage (offline-first).
- **Home Dashboard:** Daily greeting, CEFR track badge, daily XP goal ring, Continue Learning hero card, streak & XP stats, Quick Practice shortcuts, and rotating Word of the Day.
- **Structured CEFR Learning Path (A1–C1):** 8 curated lessons covering introductions, café ordering, travel directions, storytelling, workplace meetings, debates, phrasal verbs, and executive fluency — each with objectives, grammar tips, IPA vocabulary, dialogues, and comprehension checks.
- **Interactive Practice Lab:**
  - **Quiz:** 15 multiple-choice questions across Vocabulary, Grammar, and Idioms with instant feedback, explanations, and XP bonuses.
  - **Smart Flashcards:** Tappable flip cards with pronunciation, definitions, examples, synonyms, and mastery tracking.
  - **Sentence Builder:** 10 word-order challenges with hints, instant checking, and grammar notes.
- **Searchable Dictionary:** 24 high-value words and idioms filterable by category (`Daily`, `Business`, `Academic`, `Idioms`, `Saved`) with full detail bottom sheets and bookmarking.
- **Profile & Analytics:** Editable learner name, 7-day XP activity chart, Light / Dark / Auto theme switcher, target CEFR level, daily XP goal slider, 8 unlockable achievement badges, and safe progress reset.

## Project Structure

```text
Source-Code/
  lib/
    main.dart
    app.dart
    theme/app_theme.dart
    models/
      learning_models.dart
      learner_profile.dart
    data/learning_content.dart
    services/progress_store.dart
    providers/app_state.dart
    widgets/
      progress_ring.dart
      section_header.dart
      stat_pill.dart
      xp_chart.dart
    screens/
      home_screen.dart
      learn_screen.dart
      lesson_detail_screen.dart
      practice_screen.dart
      quiz_screen.dart
      flashcards_screen.dart
      sentence_builder_screen.dart
      vocabulary_screen.dart
      profile_screen.dart
  test/widget_test.dart
```

## Running the App

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # web preview
flutter run                              # Android device / emulator
flutter analyze                          # static analysis
flutter test                             # unit & widget tests
flutter build apk --release              # release APK
```

> **Note:** Flutter SDK and `adb` were not installed in the authoring environment, so run `flutter analyze`, `flutter test`, and release builds on a machine with Flutter installed.
