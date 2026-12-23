# ThoughtDump — Implementation Plan

## 1. Goal

- **App Name:** `ThoughtDump`
- **Project / Package ID:** `thought_dump` / `com.example.thought_dump` (confirm org if different)
- **Statement:** A voice-based venting space where users speak freely about their day, and the app transcribes and privately stores the entry. It identifies the dominant emotions, offers a short calming reflection, and lets users delete or lock any recording instantly, making it a judgement-free release valve.
- **Outcome:** Users release stress privately by speaking freely about their day. Emotion detection and a calming reflection, with instant delete and lock, make it a safe, judgement-free outlet.

> **Core principles:** 100% offline-first, zero login/cloud/telemetry, calm & judgement-free tone, instant delete and lock everywhere an entry appears.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Items (4 tabs in `ShellScreen`)
1. **Vent** (`Icons.mic_rounded`) — Default home screen for recording/transcribing a thought dump, previewing detected emotions, and saving/locking/discarding instantly.
2. **Vault** (`Icons.lock_outline_rounded`) — Private chronological list of saved entries with search, emotion filter chips, locked-entry redaction, and instant lock/delete actions.
3. **Insights** (`Icons.auto_graph_rounded`) — Calm emotion distribution summary, weekly venting rhythm, and gentle reflection prompts with zero guilt-tripping streaks.
4. **Settings** (`Icons.tune_rounded`) — Light/Dark/System theme, reflection tone, local Vault PIN management, auto-lock toggle, local JSON export, and one-tap delete all entries.

### Additional Screens / Modals
- **Entry Detail** (`EntryDetailScreen`) — Full transcript, audio playback bar (when a local audio clip exists), dominant + secondary emotion score bars, calming reflection card, and instant Lock/Unlock + Delete buttons.
- **PIN Lock Gate** (`PinLockDialog` / `PinKeypad`) — 4-digit local passcode keypad for setting, changing, unlocking locked entries, or unlocking the Vault.
- **Privacy First-Run Sheet** (`PrivacyIntroSheet`) — One-time brief note explaining that all transcripts and emotions stay exclusively on-device (dismissible, no account required).

---

## 3. Data Model & Local Persistence (Offline-First)

All data lives locally on-device with no backend, no login, and no network calls.

### Core Models
- **`EmotionType`** (enum)
  - Values: `overwhelmed`, `anxious`, `frustrated`, `sad`, `tired`, `calm`, `hopeful`, `grateful`, `neutral`
  - Metadata: display label, calm semantic color (light & dark tuned), Material icon, and short supportive subtitle.
- **`EmotionResult`**
  - `dominant`: `EmotionType`
  - `scores`: `Map<EmotionType, double>` (normalized `0.0–1.0`)
  - `matchedKeywords`: `List<String>`
- **`VentEntry`**
  - `id`: `String` (unique timestamp/UUID-style key)
  - `createdAt`: `DateTime`
  - `durationMs`: `int`
  - `transcript`: `String`
  - `audioPath`: `String?` (local file path on supported platforms; `null` for typed fallback or web)
  - `dominantEmotion`: `EmotionType`
  - `emotionScores`: `Map<EmotionType, double>`
  - `reflection`: `String`
  - `isLocked`: `bool`
  - `updatedAt`: `DateTime?`
- **`AppSettings`**
  - `themeMode`: `ThemeMode` (`system`, `light`, `dark`)
  - `reflectionTone`: `ReflectionTone` (`gentle`, `grounding`, `brief`)
  - `pinHash`: `String?` (salted SHA-256 hex digest, never plaintext)
  - `pinSalt`: `String?`
  - `autoLockOnPause`: `bool`
  - `hasSeenPrivacyIntro`: `bool`

### On-Device Services & Persistence
- **`EmotionAnalyzer`** — Deterministic, privacy-preserving keyword/phrase analyzer with basic negation handling (e.g., *"not angry"*, *"no longer anxious"*) and intensity boosters (*"really"*, *"so"*, *"very"*). Runs instantaneously offline and is thoroughly unit-tested.
- **`ReflectionGenerator`** — Curated offline library of short, calming, non-judgemental reflections keyed by `EmotionType` and `ReflectionTone`, selected deterministically by entry id so reflections feel varied without randomness bugs in tests.
- **`VoiceRecorderService`** — Thin abstraction around speech-to-text / local recording (`speech_to_text` + optional `record` on Android) with graceful offline/typed fallback when microphone permission or browser speech recognition is unavailable.
- **`PinService`** — Salted SHA-256 hashing & constant-time comparison using `crypto` (`package:crypto/crypto.dart`), with session unlock state managed by the controller.
- **`VentRepository` / `LocalVentRepository`** — Offline repository interface backed by `shared_preferences` storing JSON-encoded `entries` and `settings` keys (works seamlessly across both Android and Web). Supports CRUD, instant lock/unlock, bulk wipe, and local JSON export.

### Planned Dependencies (added in Step 3/4 as needed)
- `shared_preferences` — cross-platform offline local persistence (Android & Web)
- `crypto` — salted SHA-256 PIN hashing
- `speech_to_text` — live voice-to-text transcription (with graceful typed fallback)
- `intl` — clean local date/time formatting

---

## 4. Theme & `lib/` Folder Structure

### Material 3 Theme (Light + Dark)
- **Mood & Palette:** Calm sanctuary tones — soft sage/teal primary (`#3F6B66` light / `#8EC5BE` dark), muted lavender secondary (`#6D6A8A` light / `#B9B5DA` dark), warm stone/slate surfaces (`#F7F5F2` light / `#121618` dark), gentle rounded cards (`20px` radius), generous spacing, and high-contrast accessible typography.
- **Emotion Accents:** Muted pastel-to-deep tints for each `EmotionType` so chips and bars read clearly in both light and dark modes.

### Planned `lib/` Layout
```text
Source-Code/lib/
├── main.dart                         # App entry point, initializes repository & controller
├── app.dart                          # MaterialApp with Material 3 light/dark themes
├── theme/
│   ├── app_theme.dart                # ThemeData builders for light & dark modes
│   └── emotion_palette.dart          # Semantic colors & icons per EmotionType
├── models/
│   ├── emotion_type.dart             # EmotionType enum & EmotionResult
│   ├── vent_entry.dart               # VentEntry model + JSON serialization
│   └── app_settings.dart             # AppSettings & ReflectionTone + JSON serialization
├── services/
│   ├── emotion_analyzer.dart         # Offline keyword/negation/intensity emotion detector
│   ├── reflection_generator.dart     # Offline calming reflection library (3 tones)
│   ├── voice_recorder_service.dart   # Speech-to-text / mic abstraction + typed fallback
│   └── pin_service.dart              # Salted SHA-256 PIN hashing & verification
├── data/
│   ├── vent_repository.dart          # Abstract repository contract
│   ├── local_vent_repository.dart    # SharedPreferences JSON persistence
│   └── sample_entries.dart           # Optional demo entries loader (manual trigger only)
├── state/
│   └── thought_dump_controller.dart  # ChangeNotifier coordinating entries, filters, lock, settings
├── widgets/
│   ├── empty_state.dart              # Calm reusable empty-state card
│   ├── emotion_chip.dart             # Styled pill badge for dominant/filter emotions
│   ├── record_orb.dart               # Animated tap-to-vent microphone orb
│   ├── reflection_card.dart          # Soft calming reflection display card
│   ├── vent_entry_card.dart          # Vault list item (handles locked redaction & quick actions)
│   └── pin_keypad.dart               # Reusable 4-digit passcode keypad widget
└── screens/
    ├── shell_screen.dart             # Bottom NavigationBar shell + auto-lock observer
    ├── vent_screen.dart              # Voice-venting studio (record, transcribe, preview, save/lock/discard)
    ├── vault_screen.dart             # Searchable/filterable private entry vault
    ├── entry_detail_screen.dart      # Full transcript, emotion breakdown, reflection, lock/delete
    ├── insights_screen.dart          # Emotion distribution bars, gentle rhythm stats, prompts
    ├── settings_screen.dart          # Theme, tone, PIN, export, sample data toggle, wipe all
    └── pin_lock_dialog.dart          # Modal flow for creating, verifying, or removing PIN
```

---

## 5. Milestones (M1 – M6)

Each milestone is broken into focused, working commits (target: 20+ organic commits total with zero padding) and ends with `flutter analyze`, `flutter test`, and one real Chrome screenshot saved to `assets/screenshots/`.

| Milestone | Scope / Delivers | Screenshot | Splits (for clean commits) |
| :--- | :--- | :--- | :--- |
| **M1 — Foundation, Theme & Shell** | Material 3 light/dark theme, core models & JSON serialization, 4-tab `ShellScreen` with empty-state stubs | `01-vent-home-shell.png` | (1) theme + models; (2) navigation shell + stub screens |
| **M2 — Emotion Engine & Local Persistence** | On-device `EmotionAnalyzer`, `ReflectionGenerator` (3 tones), `LocalVentRepository`, unit tests, controller wiring | `02-emotion-reflection-preview.png` | (1) analyzer + reflection engine + tests; (2) local repository + controller |
| **M3 — Voice Venting Studio** | Animated `RecordOrb`, `VoiceRecorderService` (STT + typed fallback), live transcript & emotion preview, calming reflection card, Save / Save Locked / Discard | `03-voice-venting-active.png` | (1) voice service + `RecordOrb`; (2) `VentScreen` end-to-end save/discard flow |
| **M4 — Private Vault, Detail & Instant Delete** | `VaultScreen` chronological list, search + emotion filter chips, `EntryDetailScreen` with emotion bars & reflection, instant delete with Undo | `04-private-vault-list.png` | (1) `VaultScreen` + filtering + `VentEntryCard`; (2) `EntryDetailScreen` + instant delete |
| **M5 — Instant Lock & Local PIN Protection** | `PinService` (salted SHA-256), `PinKeypad` & `PinLockDialog`, instant lock/unlock toggles, locked entry redaction, auto-lock on pause | `05-locked-entry-pin-gate.png` | (1) `PinService` + keypad/dialog + tests; (2) Vault/Vent/Detail lock integration + auto-lock |
| **M6 — Insights, Settings & Polish** | `InsightsScreen` (emotion distribution, gentle stats, prompts), `SettingsScreen` (theme, tone, PIN controls, export JSON, delete all, optional sample entries), final test & polish pass | `06-insights-and-settings.png` | (1) `InsightsScreen` + widgets; (2) `SettingsScreen` + privacy intro + widget tests |

---

## 6. Verification Plan (Every Milestone)

At the end of every milestone M1 – M6:
1. Run `flutter analyze` and confirm **0 errors** (fix all errors/warnings before committing).
2. Run `flutter test` and confirm **all unit and widget tests pass** (real output pasted in chat).
3. Launch on Chrome (`flutter run -d chrome --web-port=8080`), capture the milestone screenshot to `assets/screenshots/NN-short-name.png`, or explicitly report `"screenshot not captured"` if capture fails.
4. Wait for commit checkpoint approval, then commit via `commit-progression-changelog-builder` (2 commits: primary change + `docs(changelog): record progression for <hash>`) and push to `origin`.

---

## 7. Risks & Open Questions

1. **Missing SDK tools (from Step 1 audit):** `flutter` and `adb` are currently missing from `PATH` (and common install folders). Flutter SDK and Android SDK must be installed / added to `PATH` before Step 3 (`flutter create`), Step 4 (Chrome run, analyze, test), and Step 5 (APK/AAB release builds).
2. **Git not initialized & no `origin` remote (from Step 1 audit):** There is no `.git` directory yet. Please confirm when to run `git init` and provide the remote `origin` URL (never invented).
3. **Python PATH alias:** Bare `python` resolves to the blocked WindowsApps alias; `C:\Users\Esakki\AppData\Local\Python\bin\python.exe` (Python 3.14.3) works and will be used when running `update_changelog.py`.
4. **Web speech-to-text & microphone availability:** Browser STT support varies by environment/permissions. `VoiceRecorderService` will support live STT when available and seamlessly offer a typed venting fallback so the app remains 100% usable offline and testable in Chrome.
5. **Package ID confirmation:** Confirm whether `com.example.thought_dump` is acceptable or if you want a custom organization ID.
6. **Lock security level:** Plan uses salted SHA-256 PIN verification + UI redaction/lock state stored locally (offline-first). Confirm whether full on-disk payload encryption (e.g., AES-GCM) is also needed or if local PIN redaction is sufficient.
7. **Empty first launch vs. demo data:** First launch starts as a clean private space (no fake entries injected automatically). Confirm if you want a manual *"Load sample entries"* button in Settings for quick demoing/screenshots.
8. **OpenCode / Keylogger:** Repo `opencode.json` is wired up, though the `opencode` CLI is not installed locally. Windows keylogger status will be checked in Step 5 via `setup\keylogger\Windows\check.ps1`.
