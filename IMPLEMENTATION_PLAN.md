# Implementation Plan — CalloraLang

## Goal
Build **CalloraLang**, a professional, offline-first English learning mobile application using Flutter and Material 3. Learners can follow structured CEFR lessons (A1–C1), practice with interactive quizzes, smart flashcards, and sentence-building drills, explore a searchable dictionary, and track daily XP, streaks, weekly activity, and achievements — all persisted locally with zero login required.

## Screens & Bottom Navigation
| Tab / Route | Purpose |
|---|---|
| **Home** (`HomeScreen`) | Daily greeting, CEFR badge, daily goal ring, Continue Learning hero card, streak/XP/lessons stats, Quick Practice shortcuts, Word of the Day card, and overall course progress |
| **Learn** (`LearnScreen`) | Filterable CEFR learning path (All, A1–C1) with completion state and progress summary |
| **Lesson Detail** (`LessonDetailScreen`) | Objectives, grammar tip, key vocabulary with IPA & examples, dialogue, comprehension check, and lesson completion (+XP) |
| **Practice** (`PracticeScreen`) | Interactive practice hub linking to Quiz, Flashcards, and Sentence Builder |
| **Quiz** (`QuizScreen`) | Topic-filtered multiple-choice quiz (Vocabulary, Grammar, Idioms) with instant feedback, explanations, summary card, and XP bonus |
| **Flashcards** (`FlashcardsScreen`) | Category-filtered flip cards with IPA, definition, example sentence, synonyms, and mastery tracking |
| **Sentence Builder** (`SentenceBuilderScreen`) | Word-order challenge builder with hints, validation, grammar notes, and XP reward |
| **Dictionary** (`VocabularyScreen`) | Searchable, category-filterable English dictionary & idioms list with bookmarks, mastery toggles, and full word bottom sheets |
| **Profile** (`ProfileScreen`) | Editable learner profile, weekly XP activity chart, Light/Dark/Auto theme toggle, target CEFR level, daily XP goal slider, 8 achievement badges, and reset option |

## Data Model & Offline Persistence
- **Models** (`lib/models/`): `Lesson`, `LessonVocab`, `DialogueLine`, `LessonCheck`, `VocabWord`, `QuizQuestion`, `SentenceChallenge`, `Achievement`, `LearnerProgress`.
- **Bundled Curriculum** (`lib/data/learning_content.dart`): 8 structured lessons (A1–C1), 24 vocabulary words/idioms, 15 quiz questions, and 10 sentence-builder challenges.
- **Persistence** (`lib/services/progress_store.dart` + `lib/providers/app_state.dart`): `ChangeNotifier` backed by `shared_preferences` JSON storage (`calloralang_progress_v1`).

## Theme & Folder Structure (`Source-Code/lib/`)
- **Material 3 Theme** (`lib/theme/app_theme.dart`): Deep indigo seed (`#2845B8`), coral accent (`#E86A33`), emerald success (`#1D9A6C`), crisp light mode and rich midnight dark mode.
- **Layout**:
  - `lib/main.dart`, `lib/app.dart`
  - `lib/theme/app_theme.dart`
  - `lib/models/learning_models.dart`, `lib/models/learner_profile.dart`
  - `lib/data/learning_content.dart`
  - `lib/services/progress_store.dart`
  - `lib/providers/app_state.dart`
  - `lib/widgets/stat_pill.dart`, `section_header.dart`, `progress_ring.dart`, `xp_chart.dart`
  - `lib/screens/` (9 screen files)

## Risks & Environment Note
- `flutter` and `adb` are not currently installed on this workstation, so `flutter analyze`, `flutter test`, and APK/AAB builds should be run once the Flutter SDK is installed.
- Uses only existing dependencies (`flutter`, `material_ui`, `shared_preferences`) so no extra package resolution is needed.
