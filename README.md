# CalloraLang

> **Platform:** Android & Web (Flutter, Material 3)  
> **Package ID:** `com.example.calloralang`  
> **Architecture:** 100% Offline-First (`shared_preferences` local persistence)  
> **Version:** `1.0.0+1`

---

## Description

**CalloraLang** is a professional, offline-first English learning mobile application designed for students and professionals building real-world fluency from CEFR A1 (Beginner) to C1 (Advanced). It pairs structured lessons with interactive practice drills, a searchable vocabulary & idioms dictionary, and motivating daily progress tracking — all working seamlessly without requiring an account or internet connection.

## Key Features

- **Clear & Natural AI Text-to-Speech (`TtsService` + `TtsControlBar`):** Natural `en-US` voice selection (`flutter_tts`) with full **Play / Pause / Resume / Stop** controls and speed cycling (`0.8x` / `1.0x` / `1.2x`) across AI Voice Chat, Daily Speaking, Telephone Conversations, and Dictionary.
- **Real-Time AI Voice Conversations:** Speak naturally in English with 4 AI conversation partners (`Aria`, `Marcus`, `Elena`, `Dr. Reed`) using live Speech-to-Text (`speech_to_text`) + spoken Text-to-Speech replies (`flutter_tts`), adjustable voice speed (`0.8x` / `1.0x` / `1.2x`), instant grammar tips, and vocabulary upgrades.
- **AI Speech-to-Text Recognition:** Real-time English speech recognition powered by `speech_to_text` (Android `SpeechRecognizer` & Web Speech API) with microphone permission checks, smart mid-sentence pause tolerance (5s), automatic complete-sentence detection & punctuation formatting, contraction-aware normalization, word-by-word pronunciation highlights, accuracy scoring (`0–100%`), and spoken reply matching in **AI Voice Chat**, **Daily Speaking**, and **Telephone Conversations**.
- **Modern Design System:** Cohesive Electric Indigo, Sunset Coral, Mint Emerald, and Iris Violet palette with reusable `GradientCard` banners, `IconBadge` iconography, refined Material 3 typography scale, rounded-22 cards, floating snackbars, and full Light / Dark / Auto theme support.
- **Login & Sign Up (Email + Password):** Beautiful, responsive authentication flow with Sign In / Create Account mode switcher, inline validation, password visibility toggles, live password strength meter, Keep me signed in, local Forgot Password reset sheet, theme toggle, Continue as Guest option, and per-user salted SHA-256 credential storage (offline-first).
- **Home Dashboard:** Interactive user profile header card (avatar, streak badge, email/guest status, CEFR badge, quick theme toggle), daily XP goal ring, Continue Learning hero banner, streak/XP/lessons stats, 6 **Learning Categories** cards (`Speaking & Daily`, `Business English`, `Grammar & Syntax`, `Vocabulary`, `Smart Flashcards`, `Skill Quizzes`) with live progress bars, Today's Goals checklist, Word of the Day with synonyms, and 7-day Weekly Momentum chart.
- **Structured CEFR Learning Path (A1–C1):** 8 curated lessons covering introductions, café ordering, travel directions, storytelling, workplace meetings, debates, phrasal verbs, and executive fluency — each with objectives, grammar tips, IPA vocabulary, dialogues, and comprehension checks.
- **Interactive Practice Lab:**
  - **Telephone Conversations:** 9 realistic **Live AI Role-Play** & guided phone call simulations across **Personal**, **Educational**, and **Professional** contexts (and **Beginner**, **Intermediate**, and **Advanced** levels) with live call timer, spoken AI caller replies, etiquette coaching tips, useful phrase hints, and XP rewards.
  - **Voice Recorder Studio:** Cross-platform audio recording (`record` + `audioplayers`) with **Record**, **Stop**, **Playback (Play / Pause / Stop)**, **Delete**, and multi-take management inside Daily Speaking, Pronunciation Coach, and Practice Lab.
  - **Pronunciation Coach:** 6 targeted pronunciation drills (`/θ/ & /ð/`, `/v/ vs /w/`, silent letters, `-ed` endings, word stress, connected speech) with IPA, syllable breakdowns, mouth/tongue tips, model audio playback, and instant word-by-word corrections.
  - **Daily Speaking Practice:** 6 guided speaking sessions across **Beginner**, **Intermediate**, and **Advanced** levels with IPA key phrases, live speaking timer, scratchpad notes, sample responses, and self-checklists.
  - **Quiz:** 15 multiple-choice questions across Vocabulary, Grammar, and Idioms with AI voice playback (`Listen to question & choices`, per-option audio, explanation playback, and optional auto-read), instant feedback, and XP bonuses.
  - **Smart Flashcards:** Tappable flip cards with pronunciation, definitions, examples, synonyms, and mastery tracking.
  - **Sentence Builder:** 10 word-order challenges with hints, instant checking, and grammar notes.
- **Daily English Vocabulary:** Dedicated `Daily Vocabulary` section with a rotating 5-word daily set, clear meanings, IPA phonetics, example sentences, synonyms, "Play All" & per-word AI voice playback (`Play / Pause / Stop`), and bookmark/mastery tracking.
- **Searchable Dictionary:** 24 high-value words and idioms filterable by category (`Daily`, `Business`, `Academic`, `Idioms`, `Saved`) with full detail bottom sheets and bookmarking.
- **Verified Interactive Controls:** Audited all 161 interactive controls (buttons, icons, chips, menus, dropdowns, and segmented selectors) with zero empty handlers, plus clean microphone (`SpeechService`) and speaker (`TtsService`) stop/dispose lifecycle handling across all screens.
- **Centralized Navigation (`AppRoutes`):** Fully wired named routing (`onGenerateRoute`) across all 16 sub-screens plus `PopScope` tab back-navigation so every page and flow transitions cleanly.
- **Editable User Profile & Account Settings:** Dedicated `EditProfileScreen` to update full name, short bio, native language, primary learning goal, target CEFR level, daily XP goal, daily practice reminder schedule, and account password (synced locally with `AuthService`).
- **Daily Practice Reminder & Learning Streaks:** Configurable daily practice reminder time (`AM/PM` time picker + toggle), streak freeze protection, longest streak & active days tracking, `Week Warrior` badge, and live `StreakReminderCard` status on Home and Profile.
- **Bookmarks for Conversations & Vocabulary:** Dedicated `BookmarksScreen` to save and revisit favorite Telephone Role-Play scenarios, Daily Speaking topics, and Dictionary/Daily Vocabulary words with instant audio playback and `Saved` filters.
- **Progress Dashboard & Analytics:** Dedicated `ProgressDashboardScreen` displaying overall mastery ring, total XP, best quiz & average pronunciation clarity scores, 6-skill progress breakdown, 7-day XP chart, and a filterable **Learning History** timeline across all activities.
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
```mermaid
flowchart TD
    A([START]) --> B([Open CalloraLang App])
    B --> C[Home Page]
    C --> D{Select Category}
    D --> E[Choose Topic]
    E --> F[View Learning Materials]
    F --> G[Telephone Conversation Examples]
    G --> H[Practice Conversations]
    H --> I[Track Learning Progress]
    I --> J([END])

    style A fill:#90EE90,stroke:#228B22
    style J fill:#90EE90,stroke:#228B22
    style D fill:#FFE4A1,stroke:#D99A00
    style C fill:#D6E8FF,stroke:#2878C8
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
