# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [e4283ee] - 2026-12-31 13:20:04 IST

- **Progression**: `7fdb6e8` --> `e0d1751` --> `e4283ee`
- **Old Commit Hash**: `7fdb6e8`
- **New Commit Hash**: `e4283ee`
- **Timestamp (IST)**: `2026-12-31 13:20:04 IST`
- **Commit Message**: `feat(ui): make CalloraLang responsive with NavigationRail on wide screens`

### Progression Summary
Updated `CalloraLangApp` (`Source-Code/lib/app.dart`) with a `LayoutBuilder` responsive shell: screens `>= 720px` render a `NavigationRail` + centered `maxWidth: 960` content area, while mobile screens (`< 720px`) keep the `NavigationBar` bottom navigation.
Verified all 49 Dart files pass Python static checks (`flutter` is not installed on this machine, so `flutter run -d chrome --web-port=8080` could not be started locally).

### Keylogger Report
Four untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, `2026-12-31__12-00-00.log`, and `2026-12-31__13-01-46.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [7fdb6e8] - 2026-12-31 13:18:28 IST

- **Progression**: `1afb188` --> `2f39132` --> `7fdb6e8`
- **Old Commit Hash**: `1afb188`
- **New Commit Hash**: `7fdb6e8`
- **Timestamp (IST)**: `2026-12-31 13:18:28 IST`
- **Commit Message**: `test(voice): test AI voice recognition, mic input, AI responses, and voice chat`

### Progression Summary
Added unit and widget tests in `Source-Code/test/widget_test.dart` covering AI voice recognition (`isCompleteSentence`, `formatSentence`), microphone input lifecycle (`stopListening`, `cancel`, `SpeechListenState.idle`), AI responses (`AiVoiceCoach.generateReply` across all 4 personas and `AiPhoneResponder.generateCallerReply`), and real-time voice conversations (`VoiceChatScreen` persona switching, message flow, TTS playback bar, and session saving).
Verified all 49 Dart files pass Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Four untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, `2026-12-31__12-00-00.log`, and `2026-12-31__13-01-46.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [1afb188] - 2026-12-31 13:07:10 IST

- **Progression**: `275726d` --> `707ef77` --> `1afb188`
- **Old Commit Hash**: `275726d`
- **New Commit Hash**: `1afb188`
- **Timestamp (IST)**: `2026-12-31 13:07:10 IST`
- **Commit Message**: `test(ui): verify all buttons, icons, mic, speaker, and menu controls`

### Progression Summary
Audited all 48 Dart files in `Source-Code/lib/` covering **161 interactive controls** (`FilledButton`, `OutlinedButton`, `TextButton`, `IconButton`, `InkWell`, chips, switches, checkboxes, `ListTile`, `PopupMenuButton`, `DropdownButton`, `SegmentedButton`).
Confirmed **0 empty handlers**, **0 explicit `onPressed: null`**, **6 mic/STT-wired files**, **11 speaker/TTS-wired files**, and **4 menu/dropdown/segmented files** with proper stop/dispose lifecycle handling.
Added a widget smoke test in `test/widget_test.dart` covering bottom-nav tab switching, theme toggling, and Profile menu controls, and updated `README.md`.
All Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Four untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, `2026-12-31__12-00-00.log`, and `2026-12-31__13-01-46.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [275726d] - 2026-12-31 13:05:45 IST

- **Progression**: `0c99860` --> `ec0f682` --> `275726d`
- **Old Commit Hash**: `0c99860`
- **New Commit Hash**: `275726d`
- **Timestamp (IST)**: `2026-12-31 13:05:45 IST`
- **Commit Message**: `feat(nav): wire centralized named routes and back navigation for all pages`

### Progression Summary
Created `AppRoutes` (`lib/routes/app_routes.dart`) with centralized named route constants and `generateRoute(...)` for all 16 sub-screens (Auth, Quiz, Flashcards, Sentence Builder, Phone Practice, Guided Call, AI Phone Role-Play, Daily Speaking, Speaking Session, AI Voice Chat, Pronunciation Coach, Daily Vocabulary, Progress Dashboard, Bookmarks, Edit Profile, and Lesson Detail), plus a graceful fallback route for unknown/missing-arg transitions.
Wired `onGenerateRoute` into `CalloraLangApp` (`lib/app.dart`), migrated all Home navigation callbacks to `Navigator.pushNamed(...)`, and wrapped the 5-tab shell in `PopScope` so pressing Back on a non-Home tab returns cleanly to Home.
Added named-route coverage tests in `test/widget_test.dart` and updated `README.md`; all 49 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Four untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, `2026-12-31__12-00-00.log`, and `2026-12-31__13-01-46.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [0c99860] - 2026-12-31 13:04:16 IST

- **Progression**: `f38c67d` --> `24ffd60` --> `0c99860`
- **Old Commit Hash**: `f38c67d`
- **New Commit Hash**: `0c99860`
- **Timestamp (IST)**: `2026-12-31 13:04:16 IST`
- **Commit Message**: `feat(profile): add editable user profile with account settings`

### Progression Summary
Added `bio`, `nativeLanguage`, and `learningGoal` persistence to `LearnerProgress` (`lib/models/learner_profile.dart`), `updateAccountName` to `AuthService`, and `updateProfileDetails` + `changePassword` to `AppState`.
Built `EditProfileScreen` (`lib/screens/edit_profile_screen.dart`) with live initials avatar preview, full name, short bio, native language dropdown, primary learning goal & CEFR level chips, daily XP goal slider, reminder toggle/time picker, email display, and **Change Password** dialog.
Wired `EditProfileScreen` into `ProfileScreen` from both the edit button and **Edit Profile & Account Settings** action.
Added widget/unit tests in `test/widget_test.dart` and updated `README.md`; all 48 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Four untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, `2026-12-31__12-00-00.log`, and `2026-12-31__13-01-46.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [f38c67d] - 2026-12-31 13:01:56 IST

- **Progression**: `985e3e5` --> `d99a00d` --> `f38c67d`
- **Old Commit Hash**: `985e3e5`
- **New Commit Hash**: `f38c67d`
- **Timestamp (IST)**: `2026-12-31 13:01:56 IST`
- **Commit Message**: `feat(streak): add daily practice reminder and learning streaks`

### Progression Summary
Added `longestStreakDays`, `activeDaysCount`, `streakFreezeAvailable`, `reminderEnabled`, `reminderHour`, and `reminderMinute` persistence to `LearnerProgress` (`lib/models/learner_profile.dart`).
Enhanced `AppState` (`lib/providers/app_state.dart`) with 1-day streak freeze protection, 7-day freeze recharge, `Week Warrior` achievement, reminder setters (`setReminderEnabled`, `setReminderTime`), `isDailyGoalMetToday`, `isReminderDueNow`, and `formattedReminderTime`.
Built `StreakReminderCard` (`lib/widgets/streak_reminder_card.dart`) and integrated it into `HomeScreen`, `ProfileScreen` (with `SwitchListTile` and `showTimePicker` reminder scheduler), and `ProgressDashboardScreen`.
Added unit & widget tests in `test/widget_test.dart` and updated `README.md`; all 47 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [985e3e5] - 2026-12-31 12:58:20 IST

- **Progression**: `13510a5` --> `cf64d15` --> `985e3e5`
- **Old Commit Hash**: `13510a5`
- **New Commit Hash**: `985e3e5`
- **Timestamp (IST)**: `2026-12-31 12:58:20 IST`
- **Commit Message**: `feat(bookmarks): add bookmarks for favorite conversations and vocabulary`

### Progression Summary
Added `bookmarkedCallIds` and `bookmarkedSpeakingIds` persistence to `LearnerProgress` (`lib/models/learner_profile.dart`) alongside `savedWordIds`, plus `toggleBookmarkedCall`, `toggleBookmarkedSpeaking`, and `totalBookmarksCount` in `AppState`.
Built `BookmarksScreen` (`lib/screens/bookmarks_screen.dart`) with `All` / `Conversations` / `Vocabulary` tabs, direct replay of saved phone calls and speaking topics, inline `TtsControlBar` playback for saved words, and instant unbookmark actions.
Added bookmark toggles and `Saved` filters across `PhonePracticeScreen`, `AiPhoneRoleplayScreen`, `PhoneCallScreen`, `SpeakingPracticeScreen`, and `SpeakingSessionScreen`, and linked `BookmarksScreen` from `HomeScreen`, `PracticeScreen`, and `ProfileScreen`.
Added widget tests in `test/widget_test.dart` and updated `README.md`; all 46 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [13510a5] - 2026-12-31 12:49:47 IST

- **Progression**: `fafd9cc` --> `bb13022` --> `13510a5`
- **Old Commit Hash**: `fafd9cc`
- **New Commit Hash**: `13510a5`
- **Timestamp (IST)**: `2026-12-31 12:49:47 IST`
- **Commit Message**: `feat(progress): add progress dashboard with learning history and performance`

### Progression Summary
Added `LearningHistoryEntry` and `learningHistory` persistence to `LearnerProgress` (`lib/models/learner_profile.dart`) and logged timestamped entries across lessons, vocabulary, quizzes, sentence syntax, telephone calls, daily speaking, voice chat, and pronunciation drills in `AppState` (`averagePronunciationScore`, `overallMasteryRatio`).
Built `ProgressDashboardScreen` (`lib/screens/progress_dashboard_screen.dart`) with an overall mastery ring, best quiz / average clarity / AI chat metrics, 6-skill progress breakdown, 7-day XP chart, and filterable learning history timeline.
Linked `ProgressDashboardScreen` from `HomeScreen` (`Weekly Momentum -> Dashboard`) and `ProfileScreen` (`Weekly Activity -> Full dashboard`).
Added widget & unit tests in `test/widget_test.dart` and updated `README.md`; all 45 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [fafd9cc] - 2026-12-31 12:45:06 IST

- **Progression**: `579da1e` --> `7753b34` --> `fafd9cc`
- **Old Commit Hash**: `579da1e`
- **New Commit Hash**: `fafd9cc`
- **Timestamp (IST)**: `2026-12-31 12:45:06 IST`
- **Commit Message**: `feat(audio): add audio recording with record, stop, playback, and delete`

### Progression Summary
Added `record: ^5.2.0` and `audioplayers: ^6.1.0` to `pubspec.yaml` and created `AudioRecordingService` (`lib/services/audio_recording_service.dart`) with cross-platform conditional temp-file helpers (`temp_path.dart`, `temp_path_io.dart`, `temp_path_stub.dart`) for Android & Web.
Built `AudioRecorderCard` (`lib/widgets/audio_recorder_card.dart`) with **Record**, **Stop**, **Playback (Play / Pause / Stop)**, **Delete**, live `MM:SS` recording timer, and multi-take management.
Integrated `AudioRecorderCard` into `SpeakingSessionScreen`, `PronunciationScreen`, and a **Voice Recorder Studio** sheet in `PracticeScreen`.
Added widget tests in `test/widget_test.dart` and updated `README.md`; all 44 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [579da1e] - 2026-12-31 12:43:11 IST

- **Progression**: `71c439f` --> `a7ed2ad` --> `579da1e`
- **Old Commit Hash**: `71c439f`
- **New Commit Hash**: `579da1e`
- **Timestamp (IST)**: `2026-12-31 12:43:11 IST`
- **Commit Message**: `feat(roleplay): add realistic AI telephone role-play conversations`

### Progression Summary
Added `AiPhoneResponder` and `AiPhoneTurnReply` (`lib/services/ai_voice_coach.dart`) to power realistic multi-turn telephone role-plays across all 9 Personal, Educational, and Professional scenarios with etiquette coaching tips, contextual hints, and natural call closings.
Built `AiPhoneRoleplayScreen` (`lib/screens/ai_phone_roleplay_screen.dart`) featuring a live call timer, auto-spoken caller voice (`TtsControlBar`), real-time STT microphone with pause/sentence handling, typed fallback, live transcript bubbles, and a call wrap-up scorecard.
Added a `Live AI Role-Play` vs `Guided Call` mode switcher to `PhonePracticeScreen` and updated `PracticeScreen`.
Added unit and widget tests in `test/widget_test.dart` and updated `README.md`; all 39 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [71c439f] - 2026-12-31 12:35:40 IST

- **Progression**: `09b3545` --> `cbf01d7` --> `71c439f`
- **Old Commit Hash**: `09b3545`
- **New Commit Hash**: `71c439f`
- **Timestamp (IST)**: `2026-12-31 12:35:40 IST`
- **Commit Message**: `feat(quiz): add AI voice playback and auto-read to multiple-choice quizzes`

### Progression Summary
Upgraded `QuizScreen` (`lib/screens/quiz_screen.dart`) with `TtsService` and `TtsControlBar` for full AI voice playback across multiple-choice quizzes.
Added an **Auto-read questions & feedback** toggle on the setup screen (and mute/unmute button in the quiz AppBar), a **Listen to question & choices** player bar, per-option speaker buttons, a **Hear explanation** player bar on feedback cards, and a spoken **Listen to summary** bar on quiz completion.
Added widget tests for `QuizScreen` multiple-choice answering & voice controls in `test/widget_test.dart` and updated `README.md`; all 38 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [09b3545] - 2026-12-31 12:32:29 IST

- **Progression**: `7787f40` --> `f3ba887` --> `09b3545`
- **Old Commit Hash**: `7787f40`
- **New Commit Hash**: `09b3545`
- **Timestamp (IST)**: `2026-12-31 12:32:29 IST`
- **Commit Message**: `feat(vocab): add daily English vocabulary section with meanings and voice playback`

### Progression Summary
Added `LearningContent.dailyVocabularySet(count: 5)` to rotate a 5-word Daily English Vocabulary set each day offline.
Built `DailyVocabScreen` (`lib/screens/daily_vocab_screen.dart`) with a gradient progress header, "Play all" `TtsControlBar`, category/saved filter chips, word meanings, IPA phonetics, examples, synonyms, per-word voice playback (`Play / Pause / Stop`), and Save / Learn (+10 XP) actions.
Integrated `Daily English Vocabulary` into `HomeScreen`, `PracticeScreen`, `VocabularyScreen` ("Today's 5" shortcut), and `app.dart`.
Updated `test/widget_test.dart` and `README.md`; all 38 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [7787f40] - 2026-12-31 12:30:33 IST

- **Progression**: `4df5c15` --> `dbfe664` --> `7787f40`
- **Old Commit Hash**: `4df5c15`
- **New Commit Hash**: `7787f40`
- **Timestamp (IST)**: `2026-12-31 12:30:33 IST`
- **Commit Message**: `feat(practice): add pronunciation practice with instant feedback and corrections`

### Progression Summary
Added `PronunciationDrill` model and 6 targeted English pronunciation drills (`/θ/ & /ð/`, `/v/ vs /w/`, silent letters, `-ed` endings, executive word stress, connected speech) across Beginner, Intermediate, and Advanced levels.
Extended `SpeechService` with `PronunciationCorrection`, `PronunciationAnalysis`, and `analyzePronunciation(...)` to detect mispronounced or missed words and generate instant phonetic/articulation fixes.
Built `PronunciationScreen` (`lib/screens/pronunciation_screen.dart`) with difficulty filters, IPA & syllable breakdowns, `TtsControlBar` model audio, live AI STT checking, word-by-word color-coded chips, instant corrections, and mouth/tongue tips.
Persisted `completedPronunciationIds` and `bestPronunciationScores` in `LearnerProgress`/`AppState`, unlocked `Clear Speaker` badge, and integrated into `HomeScreen` and `PracticeScreen`; all 37 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [4df5c15] - 2026-12-31 12:28:30 IST

- **Progression**: `c8bd6d3` --> `de16f42` --> `4df5c15`
- **Old Commit Hash**: `c8bd6d3`
- **New Commit Hash**: `4df5c15`
- **Timestamp (IST)**: `2026-12-31 12:28:30 IST`
- **Commit Message**: `fix(speech): handle pauses, permissions, and complete sentence detection`

### Progression Summary
Upgraded `SpeechService` (`lib/services/speech_service.dart`) with explicit microphone permission checks (`hasPermission`), user-friendly error messages, `SpeechListenState` (`idle`, `listening`, `paused`), 60s listen window, 5s pause tolerance, and automatic buffered-speech finalization on engine `done`/`notListening`.
Added `isCompleteSentence` (detecting terminal punctuation and avoiding premature cutoffs after dangling connectors like `and`, `because`, `to`, `the`) and `formatSentence` (capitalization + `.`/`?` punctuation), backed by a 1.8s–2.0s silence debounce timer.
Updated `VoiceChatScreen`, `SpeakingSessionScreen`, and `PhoneCallScreen` to stop TTS before opening the mic, display live pause status, and finalize buffered speech when tapping Stop.
Added unit tests in `test/widget_test.dart` and updated `README.md`; all 36 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [c8bd6d3] - 2026-12-31 12:18:34 IST

- **Progression**: `3d2de28` --> `63ec2ac` --> `c8bd6d3`
- **Old Commit Hash**: `3d2de28`
- **New Commit Hash**: `c8bd6d3`
- **Timestamp (IST)**: `2026-12-31 12:18:34 IST`
- **Commit Message**: `feat(tts): add natural AI text-to-speech with play, pause, and stop controls`

### Progression Summary
Upgraded `TtsService` (`lib/services/tts_service.dart`) into a reactive `ChangeNotifier` with natural `en-US` voice selection, `TtsPlaybackState` (`idle`, `playing`, `paused`), `play`, `pause`, `resume`, `stop`, `togglePlayPause`, and speed cycling (`0.8x` / `1.0x` / `1.2x`).
Created reusable `TtsControlBar` widget (`lib/widgets/tts_control_bar.dart`) with accessible Play/Pause/Resume, Stop, status text, and speed toggle controls.
Integrated `TtsControlBar` and Play/Pause/Stop buttons across `VoiceChatScreen`, `SpeakingSessionScreen`, `PhoneCallScreen`, and `VocabularyScreen`.
Updated `test/widget_test.dart` and `README.md`; all 36 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [3d2de28] - 2026-12-31 12:15:24 IST

- **Progression**: `10c0e81` --> `122f135` --> `3d2de28`
- **Old Commit Hash**: `10c0e81`
- **New Commit Hash**: `3d2de28`
- **Timestamp (IST)**: `2026-12-31 12:15:24 IST`
- **Commit Message**: `feat(voice): add real-time AI voice conversations with spoken responses`

### Progression Summary
Added `flutter_tts: ^4.2.0` to `pubspec.yaml` and created `TtsService` (`lib/services/tts_service.dart`) for natural `en-US` spoken AI responses with adjustable speech rate (`0.8x` / `1.0x` / `1.2x`).
Built `AiVoiceCoach` (`lib/services/ai_voice_coach.dart`) with 4 AI conversation partners (`Aria`, `Marcus`, `Elena`, `Dr. Reed`), intent/topic detection, common ESL grammar coaching tips, and vocabulary upgrades.
Created `VoiceChatScreen` (`lib/screens/voice_chat_screen.dart`) combining live Speech-to-Text, auto-spoken Text-to-Speech replies, replay buttons, sound meter, and typed fallback, integrated into `HomeScreen`, `PracticeScreen`, `AppState`, and `ProfileScreen` (`AI Conversationalist` badge).
Updated `test/widget_test.dart` and `README.md`; all 35 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [10c0e81] - 2026-12-31 12:12:09 IST

- **Progression**: `05230fd` --> `95f282e` --> `10c0e81`
- **Old Commit Hash**: `05230fd`
- **New Commit Hash**: `10c0e81`
- **Timestamp (IST)**: `2026-12-31 12:12:09 IST`
- **Commit Message**: `feat(speech): implement AI speech-to-text recognition and accuracy scoring`

### Progression Summary
Added `speech_to_text: ^7.0.0` to `pubspec.yaml` and configured `RECORD_AUDIO`, `INTERNET`, and `android.speech.RecognitionService` query intent in `AndroidManifest.xml`.
Implemented `SpeechService` (`lib/services/speech_service.dart`) with English locale auto-selection (`en_US`), partial/final dictation streaming, sound-level updates, contraction-aware normalization, word-by-word Levenshtein alignment, accuracy scoring (`0-100%`), and spoken reply matching.
Integrated live **AI Speech-to-Text Coach** into `SpeakingSessionScreen` (target phrase selector, live transcript, sound meter, accuracy badge, and word-level match chips) and **Speak Reply** voice matching into `PhoneCallScreen`.
Updated `test/widget_test.dart` and `README.md`; all 32 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [05230fd] - 2026-12-31 12:05:47 IST

- **Progression**: `8f89bcc` --> `b998ead` --> `05230fd`
- **Old Commit Hash**: `8f89bcc`
- **New Commit Hash**: `05230fd`
- **Timestamp (IST)**: `2026-12-31 12:05:47 IST`
- **Commit Message**: `feat(practice): add personal, educational, and professional telephone scenarios`

### Progression Summary
Added `CallCategory` (`Personal`, `Educational`, `Professional`) to `PhoneScenario` and categorized all telephone call simulations.
Added 3 new **Educational** telephone scenarios (`Campus Library & Study Room Help`, `Course Registration & Advisor Call`, `Scholarship & Research Interview`) alongside the **Personal** and **Professional** calls (9 total scenarios across Beginner, Intermediate, and Advanced).
Updated `PhonePracticeScreen` with context filter chips (`All Contexts`, `Personal`, `Educational`, `Professional`) and category badges, plus direct context quick-launch chips on `HomeScreen`.
Updated `test/widget_test.dart` and `README.md`; all 31 Dart files and 72 content IDs passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Three untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log`, `2026-12-31__11-00-00.log`, and `2026-12-31__12-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [8f89bcc] - 2026-12-31 11:56:53 IST

- **Progression**: `24450dc` --> `87089fe` --> `8f89bcc`
- **Old Commit Hash**: `24450dc`
- **New Commit Hash**: `8f89bcc`
- **Timestamp (IST)**: `2026-12-31 11:56:53 IST`
- **Commit Message**: `feat(practice): add daily English speaking practice across 3 difficulty levels`

### Progression Summary
Added `SpeakingPhrase` and `SpeakingTopic` models with 6 curated daily speaking sessions across **Beginner** (morning routine, shopping help), **Intermediate** (weekend plans, explaining work/study), and **Advanced** (storytelling with nuance, persuasive 60-second pitch).
Built `SpeakingPracticeScreen` (with Beginner/Intermediate/Advanced filters) and `SpeakingSessionScreen` (warm-up question, tap-to-practice IPA key phrases, live speaking timer, scratchpad notes, sample response toggle, self-check list, and XP completion).
Persisted `completedSpeakingIds` in `LearnerProgress` / `AppState`, unlocked a new `Daily Speaker` achievement badge, and integrated quick-launch pills on `HomeScreen` and a drill card in `PracticeScreen`.
Updated `test/widget_test.dart` and `README.md`; all 31 Dart files and 69 content IDs passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Two untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log` and `2026-12-31__11-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [24450dc] - 2026-12-31 11:50:53 IST

- **Progression**: `8afa403` --> `4bb1c08` --> `24450dc`
- **Old Commit Hash**: `8afa403`
- **New Commit Hash**: `24450dc`
- **Timestamp (IST)**: `2026-12-31 11:50:53 IST`
- **Commit Message**: `feat(practice): add telephone conversation practice across 3 difficulty levels`

### Progression Summary
Added `CallDifficulty`, `CallExchange`, and `PhoneScenario` models with 6 curated telephone conversation drills across **Beginner** (clinic booking, takeout order), **Intermediate** (client rescheduling, hotel check-in), and **Advanced** (service escalation, executive phone screen).
Built `PhonePracticeScreen` (with Beginner/Intermediate/Advanced filters) and interactive `PhoneCallScreen` (live call header, useful phrases toggle, call transcript, spoken response cards, tone feedback, and XP summary).
Persisted `completedCallIds` in `LearnerProgress` / `AppState`, unlocked a new `Phone Pro` achievement badge, and integrated quick-launch pills on `HomeScreen` and a drill card in `PracticeScreen`.
Updated `test/widget_test.dart` and `README.md`; all 29 Dart files and 63 content IDs passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Two untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log` and `2026-12-31__11-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [8afa403] - 2026-12-31 11:45:00 IST

- **Progression**: `f687807` --> `680bcc0` --> `8afa403`
- **Old Commit Hash**: `f687807`
- **New Commit Hash**: `8afa403`
- **Timestamp (IST)**: `2026-12-31 11:45:00 IST`
- **Commit Message**: `style(theme): apply modern palette, gradients, icon badges, and typography`

### Progression Summary
Upgraded `AppTheme` with an Electric Indigo, Sunset Coral, Mint Emerald, Iris Violet, and Sky Cyan palette, 6 reusable signature gradients, a refined Material 3 typography scale, rounded-22 cards, floating snackbars, and rounded-24 dialogs for light and dark modes.
Added reusable `GradientCard` (with decorative glass orbs) and `IconBadge` (solid tint or gradient fill) widgets.
Unified hero headers, icon badges, metric pills, and cards across `HomeScreen`, `LearnScreen`, `LessonDetailScreen`, `PracticeScreen`, `QuizScreen`, `VocabularyScreen`, `ProfileScreen`, `AuthScreen`, `CategoryCard`, and `StatPill`.
Updated `README.md`; all 27 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Two untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log` and `2026-12-31__11-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [f687807] - 2026-12-31 11:39:20 IST

- **Progression**: `69ba875` --> `b968228` --> `f687807`
- **Old Commit Hash**: `69ba875`
- **New Commit Hash**: `f687807`
- **Timestamp (IST)**: `2026-12-31 11:39:20 IST`
- **Commit Message**: `feat(ui): redesign Home dashboard with user profile and learning categories`

### Progression Summary
Redesigned `HomeScreen` with an interactive user profile header card (gradient-ringed initials avatar, active streak dot, greeting, email/guest status, CEFR badge, and quick Light/Dark theme toggle).
Added reusable `CategoryCard` and a 2x3 Learning Categories grid (`Speaking & Daily`, `Business English`, `Grammar & Syntax`, `Vocabulary`, `Smart Flashcards`, `Skill Quizzes`) with live progress bars and direct navigation.
Added topic filter chips to `LearnScreen` backed by `AppState.selectedLearnCategory`, plus a live Today's Goals checklist, synonym chips on Word of the Day, and an inline Weekly Momentum XP chart preview.
Updated `test/widget_test.dart` and `README.md`; all 25 Dart files passed Python static checks (`flutter` and `adb` are not installed locally).

### Keylogger Report
Two untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log` and `2026-12-31__11-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [69ba875] - 2026-12-31 11:32:21 IST

- **Progression**: `4506f2e` --> `63bba45` --> `69ba875`
- **Old Commit Hash**: `4506f2e`
- **New Commit Hash**: `69ba875`
- **Timestamp (IST)**: `2026-12-31 11:32:21 IST`
- **Commit Message**: `feat(auth): add Login and Sign Up pages with email and password`

### Progression Summary
Added `AuthScreen` with a responsive Material 3 Login and Sign Up card, animated Sign In / Create Account mode switcher, inline email/password validation, visibility toggles, password strength indicator, Forgot Password reset sheet, theme toggle, and Continue as Guest option.
Implemented offline-first `AuthService` with per-user salted pure-Dart SHA-256 hashing stored in `shared_preferences` (no extra dependencies or plaintext passwords).
Wired `AppState` and `CalloraLangApp` with an auth gate, cold-start splash view, Profile email/guest label, and Sign Out confirmation dialog preserving learning progress.
Updated `test/widget_test.dart` and `README.md`; all 24 Dart files and SHA-256 FIPS 180-4 test vectors passed Python verification (`flutter` and `adb` are not installed locally).

### Keylogger Report
Two untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log` and `2026-12-31__11-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [4506f2e] - 2026-12-31 11:13:04 IST

- **Progression**: `7201e31` --> `aa970f5` --> `4506f2e`
- **Old Commit Hash**: `7201e31`
- **New Commit Hash**: `4506f2e`
- **Timestamp (IST)**: `2026-12-31 11:13:04 IST`
- **Commit Message**: `feat(app): create CalloraLang offline-first English learning app`

### Progression Summary
Replaced the RainWater template shell with **CalloraLang** (`com.example.calloralang`), a Material 3 offline-first English learning app with light and dark themes.
Implemented 9 screens across 5 bottom-nav tabs: Home, Learn (CEFR A1-C1 path + Lesson Detail), Practice Lab (Quiz, Smart Flashcards, Sentence Builder), Dictionary, and Profile (weekly XP chart, theme/goal settings, achievements).
Bundled 8 lessons, 24 vocabulary/idiom entries, 15 quiz questions, and 10 sentence-builder challenges with `shared_preferences` local persistence and unit/widget tests.
Added `IMPLEMENTATION_PLAN.md` and updated `README.md`; all 22 Dart files and 57 content IDs passed Python static checks (note: `flutter` and `adb` are not installed locally).

### Keylogger Report
Two untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log` and `2026-12-31__11-00-00.log`.
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [7201e31] - 2026-12-31 11:02:45 IST

- **Progression**: `a95a8d8` --> `7201e31`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `7201e31`
- **Timestamp (IST)**: `2026-12-31 11:02:45 IST`
- **Commit Message**: `first commit`

### Progression Summary
Connected the local template repository commit (`a95a8d8`) to the existing GitHub repository history (`d38e5d4`) on `origin/main`.
Merged the unrelated remote history without force-pushing so the existing remote commit is preserved.
Resolved the `README.md` add/add conflict by keeping the full local template `README.md`.
No code files were altered and the two untracked keylogger session logs were left uncommitted.

### Keylogger Report
Two untracked `.log` files exist in `setup/keylogger/Windows/logs/`: `2026-12-31__10-59-22.log` (258 bytes) and `2026-12-31__11-00-00.log` (65 bytes).
Per privacy and repository instructions, keylogger log contents were not read or accessed.
Neither `.log` file was staged or committed to GitHub.
No comparison between keylogger content and this commit was performed.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
