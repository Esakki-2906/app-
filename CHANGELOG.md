# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [bcab672] - 2026-12-25 14:59:25 IST

- **Progression**: `59a7be6` --> `2e5c21a` --> `bcab672`
- **Old Commit Hash**: `59a7be6` (changelog commit: `2e5c21a`)
- **New Commit Hash**: `bcab672`
- **Timestamp (IST)**: `2026-12-25 14:59:25 IST`
- **Commit Message**: `test(settings): use phone-sized viewport in Insights and Settings widget tests`

### Progression Summary
Updated insights_and_settings_test.dart to use a phone-sized viewport (1080x2200) reset via addTearDown.
Removed scrollUntilVisible calls that caused SettingsScreen's 'Load sample entries' tile to sit off-edge.
Both PinLockDialog tests passed on CI (17/18); this fixes the last failing widget test.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-25__14-18-43.log grew from 2,610 to 3,494 bytes.
It records copying the 2e5c21a GitHub Actions test output from Edge and pasting it into VS Code.
It ends with typing commit to approve the test viewport fix.

---

## [59a7be6] - 2026-12-25 14:47:52 IST

- **Progression**: `092fe1a` --> `35e8150` --> `59a7be6`
- **Old Commit Hash**: `092fe1a` (changelog commit: `35e8150`)
- **New Commit Hash**: `59a7be6`
- **Timestamp (IST)**: `2026-12-25 14:47:52 IST`
- **Commit Message**: `fix(lock): allow PinKeypad error label to wrap without overflow`

### Progression Summary
Replaced SizedBox(height: 28) with ConstrainedBox(minHeight: 28) in PinKeypad's error area.
Centered wrapped error text so longer messages like 'Incorrect PIN. Please try again.' cannot overflow.
Follow-up fix to ensure both PinLockDialog widget tests pass cleanly in GitHub Actions.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-25__14-18-43.log grew from 2,186 to 2,610 bytes.
It records copying the GitHub Actions test output from Edge and pasting it into VS Code.
It ends with typing commit to approve the PinKeypad wrap fix.

---

## [092fe1a] - 2026-12-25 14:43:44 IST

- **Progression**: `2895760` --> `171011a` --> `092fe1a`
- **Old Commit Hash**: `2895760` (changelog commit: `171011a`)
- **New Commit Hash**: `092fe1a`
- **Timestamp (IST)**: `2026-12-25 14:43:44 IST`
- **Commit Message**: `fix(ci,ui): prevent PinLockDialog overflow and scroll widgets in tests`

### Progression Summary
Made PinLockDialog scrollable and compacted PinKeypad buttons to prevent vertical overflow in compact screens and tests.
Added scrollUntilVisible and ensureVisible in insights_and_settings_test.dart and pin_service_test.dart.
Updated build-apk.yml to log flutter --version and use flutter analyze --no-fatal-infos.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-25__14-18-43.log grew from 903 to 2,186 bytes.
It records checking the failed GitHub Actions run in Edge, pasting a screenshot, and asking how to solve it.
It ends with typing commit to approve the CI/UI fix checkpoint.

---

## [2895760] - 2026-12-25 14:30:20 IST

- **Progression**: `b138060` --> `d69a528` --> `2895760`
- **Old Commit Hash**: `b138060` (changelog commit: `d69a528`)
- **New Commit Hash**: `2895760`
- **Timestamp (IST)**: `2026-12-25 14:30:20 IST`
- **Commit Message**: `ci(android): add GitHub Actions workflow to build APK, AAB, and Release link`

### Progression Summary
Added .github/workflows/build-apk.yml to build release APK and AAB on GitHub Actions (Java 17 + Flutter stable).
Configured flutter analyze, flutter test, Actions artifact upload, and GitHub Release v1.0.0 publishing.
Provides a direct phone download link once pushed to origin/master without requiring local Android Studio.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-25__14-18-43.log (903 bytes) covers this session.
It records asking for the APK and phone download link, switching briefly to Chrome, and returning to VS Code.
It ends with typing commit to approve the CI workflow checkpoint.

---

## [b138060] - 2026-12-25 14:24:47 IST

- **Progression**: `bbba675` --> `769f604` --> `b138060`
- **Old Commit Hash**: `bbba675` (changelog commit: `769f604`)
- **New Commit Hash**: `b138060`
- **Timestamp (IST)**: `2026-12-25 14:24:47 IST`
- **Commit Message**: `feat(insights,settings): add InsightsScreen, SettingsScreen, sample loader, and widget tests`

### Progression Summary
Implemented SampleEntries (manual trigger only), InsightsScreen, and SettingsScreen.
Wired theme, reflection tone, PIN controls, auto-lock, JSON export, and delete-all into ShellScreen.
Added insights_and_settings_test.dart; final analyze/test, APK/AAB, and M6 screenshot pending local run.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-24__13-11-34.log grew from 473 to 807 bytes.
It records checking Repositories in Chrome and viewing pin_service.dart in VS Code.
It ends with typing commit to approve the M6 checkpoint.

---

## [bbba675] - 2026-12-24 13:17:01 IST

- **Progression**: `9c06792` --> `dec159a` --> `bbba675`
- **Old Commit Hash**: `9c06792` (changelog commit: `dec159a`)
- **New Commit Hash**: `bbba675`
- **Timestamp (IST)**: `2026-12-24 13:17:01 IST`
- **Commit Message**: `feat(lock): add salted SHA-256 PinService, PinKeypad, PinLockDialog, and Vault lock gates`

### Progression Summary
Implemented salted SHA-256 PinService, reusable PinKeypad, and PinLockDialog (create, verify, remove).
Gated locked entry opening and unlocking in VaultScreen and EntryDetailScreen behind the PIN modal.
Added pin_service_test.dart; flutter analyze/test and M5 screenshot pending local run (sandbox denied Flutter).

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-24__13-11-34.log (473 bytes) covers this session.
It records checking git status, staging the M5 files with git add ., and reviewing pin_service_test.dart.
It ends with typing commit in VS Code to approve the M5 checkpoint.

---

## [9c06792] - 2026-12-24 12:54:48 IST

- **Progression**: `a057858` --> `708550d` --> `9c06792`
- **Old Commit Hash**: `a057858` (changelog commit: `708550d`)
- **New Commit Hash**: `9c06792`
- **Timestamp (IST)**: `2026-12-24 12:54:48 IST`
- **Commit Message**: `feat(vault): add VaultScreen, VentEntryCard, EntryDetailScreen, and instant delete with undo`

### Progression Summary
Implemented styled EmptyState, VentEntryCard with locked redaction, VaultScreen, and EntryDetailScreen.
Wired VaultScreen into ShellScreen with search, emotion/locked filters, and instant delete with Undo.
Added vault_screen_test.dart (12/12 passing, 0 issues); M4 screenshot not captured in sandbox.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-24__12-21-39.log (146 bytes) covers both M3 and M4.
It records typing continue and yes in VS Code to approve committing these checkpoints.
All Vault and EntryDetail changes were generated cleanly and passed analyze and tests.

---

## [a057858] - 2026-12-24 12:53:35 IST

- **Progression**: `265336b` --> `9153eed` --> `a057858`
- **Old Commit Hash**: `265336b` (changelog commit: `9153eed`)
- **New Commit Hash**: `a057858`
- **Timestamp (IST)**: `2026-12-24 12:53:35 IST`
- **Commit Message**: `feat(voice): add VoiceRecorderService, RecordOrb, VentScreen studio, and M3 screenshot`

### Progression Summary
Added speech_to_text, VoiceRecorderService with typed fallback, and animated RecordOrb.
Wired live transcription, Android RECORD_AUDIO permission, and Save/Save locked/Discard into VentScreen.
Added vent_screen_test.dart (11/11 passing, 0 issues) and captured 03-voice-venting-active.png.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-24__12-21-39.log (146 bytes) covers this session.
It records typing continue and yes in VS Code to approve the M3 and M4 commit checkpoints.
All voice studio code, tests, and screenshot capture were verified before committing.

---

## [265336b] - 2026-12-23 15:22:49 IST

- **Progression**: `145e8a5` --> `e63e8de` --> `265336b`
- **Old Commit Hash**: `145e8a5` (changelog commit: `e63e8de`)
- **New Commit Hash**: `265336b`
- **Timestamp (IST)**: `2026-12-23 15:22:49 IST`
- **Commit Message**: `feat(data): add offline repository, controller, live VentScreen preview, and M2 screenshot`

### Progression Summary
Added shared_preferences, crypto, and intl plus LocalVentRepository and ThoughtDumpController.
Wired live emotion detection, calming reflection preview, and local save/discard into VentScreen.
Added repository/controller tests (10/10 passing, 0 issues) and captured 02-emotion-reflection-preview.png.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-23__15-03-11.log (956 bytes) covers this session.
It captures test typing inside the app followed by viewing 02-emotion-reflection-preview.png in VS Code.
It ends with replying yes to approve the M2 part 2 commit checkpoint.

---

## [145e8a5] - 2026-12-23 14:57:45 IST

- **Progression**: `8a3aa2d` --> `69c362d` --> `145e8a5`
- **Old Commit Hash**: `8a3aa2d` (changelog commit: `69c362d`)
- **New Commit Hash**: `145e8a5`
- **Timestamp (IST)**: `2026-12-23 14:57:45 IST`
- **Commit Message**: `feat(engine): add offline EmotionAnalyzer, ReflectionGenerator, emotion UI widgets, and unit tests`

### Progression Summary
Added deterministic on-device EmotionAnalyzer with negation handling, intensifiers, and normalized scores.
Added offline ReflectionGenerator with gentle, grounding, and brief calming tones plus Insights prompts.
Added EmotionChip, ReflectionCard, and 7 unit tests (8/8 passing, 0 analyzer issues).

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-23__14-23-06.log grew from 1,940 to 1,952 bytes.
It records typing yes in VS Code to approve the M2 part 1 commit checkpoint.
All analyzer, reflection, and widget code was generated and passed flutter test.

---

## [8a3aa2d] - 2026-12-23 14:54:15 IST

- **Progression**: `2029755` --> `325be53` --> `8a3aa2d`
- **Old Commit Hash**: `2029755` (changelog commit: `325be53`)
- **New Commit Hash**: `8a3aa2d`
- **Timestamp (IST)**: `2026-12-23 14:54:15 IST`
- **Commit Message**: `chore(flutter): scaffold android/web project, migrate material_ui imports, and capture M1 shell screenshot`

### Progression Summary
Ran flutter create for android and web in Source-Code/ and replaced widget_test.dart with a 4-tab ThoughtDumpApp test.
Migrated 18 imports from package:flutter/material.dart to package:material_ui/material_ui.dart (0 analyzer issues).
Captured M1 screenshot at assets/screenshots/01-vent-home-shell.png (1920x1080) from Chrome on port 8080.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-23__14-23-06.log grew from 1,432 to 1,940 bytes.
It records viewing ThoughtDump in Google Chrome and replying yes in VS Code to approve this commit.
Flutter scaffold, test, and screenshot were generated and verified with zero analyzer issues.

---

## [2029755] - 2026-12-23 14:43:34 IST

- **Progression**: `48cc6b7` --> `8e60b0b` --> `2029755`
- **Old Commit Hash**: `48cc6b7` (changelog commit: `8e60b0b`)
- **New Commit Hash**: `2029755`
- **Timestamp (IST)**: `2026-12-23 14:43:34 IST`
- **Commit Message**: `feat(theme,models): add Material 3 light/dark theme and core data models`

### Progression Summary
Implemented calm Material 3 light and dark themes in app_theme.dart with rounded card and control styles.
Added EmotionPalette with light/dark semantic color pairs and Material icons for all 9 emotions.
Implemented EmotionType, EmotionResult, VentEntry, ReflectionTone, and AppSettings with JSON serialization.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-23__14-23-06.log grew from 1,346 to 1,432 bytes.
It records asking to install Flutter (now installed at C:\src\flutter, v3.50.4) and replying yes.
No manual edits to the theme or model files appear in the log.

---

## [48cc6b7] - 2026-12-23 14:32:54 IST

- **Progression**: `bec36d3` --> `56aef56` --> `48cc6b7`
- **Old Commit Hash**: `bec36d3` (changelog commit: `56aef56`)
- **New Commit Hash**: `48cc6b7`
- **Timestamp (IST)**: `2026-12-23 14:32:54 IST`
- **Commit Message**: `chore(scaffold): create lib folder and file skeleton for ThoughtDump`

### Progression Summary
Created all 28 Dart stub files under Source-Code/lib/ matching IMPLEMENTATION_PLAN.md.
Added folder layout for theme, models, services, data, state, widgets, and screens.
Left flutter create pending because the flutter CLI is not installed on PATH yet.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-23__14-23-06.log (1,346 bytes) covers this session.
It records reviewing IMPLEMENTATION_PLAN.md in VS Code and typing yes to approve the commit.
The Source-Code/lib/ skeleton files were generated cleanly with no manual edits logged.

---

## [bec36d3] - 2026-12-23 11:28:05 IST

- **Progression**: `b457356` --> `eb73fde` --> `bec36d3`
- **Old Commit Hash**: `b457356` (changelog commit: `eb73fde`)
- **New Commit Hash**: `bec36d3`
- **Timestamp (IST)**: `2026-12-23 11:28:05 IST`
- **Commit Message**: `docs(plan): add implementation plan for ThoughtDump`

### Progression Summary
Added IMPLEMENTATION_PLAN.md defining the full architecture for ThoughtDump.
Documented screens, 4-tab bottom navigation, offline-first models, and Material 3 light/dark theme.
Planned milestones M1 through M6 with verification steps, screenshot targets, and open risks.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-23__11-00-21.log grew from 2,229 to 3,059 bytes.
It records checking OpenCode in Chrome and VS Code, running opencode --version, and replying yes.
No manual edits to IMPLEMENTATION_PLAN.md appear in the log; it was authored for Step 2 and approved here.

---

## [b457356] - 2026-12-23 11:12:56 IST

- **Progression**: `None (Initial Commit)` --> `b457356`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `b457356`
- **Timestamp (IST)**: `2026-12-23 11:12:56 IST`
- **Commit Message**: `first commit`

### Progression Summary
Created the initial baseline commit containing the 19 staged template files.
Included repository docs, .gitignore, opencode.json, Source-Code/, apk/, and assets/ folders.
Included the setup/ commit-progression-changelog-builder skill and Windows keylogger scripts.

### Keylogger Report
Latest log setup/keylogger/Windows/logs/2026-12-23__11-00-21.log (2,229 bytes) covers this session.
It records editing PROMPT.md in VS Code and copying notes from Edge and Notepad.
It ends with running git add . and typing first commit before this baseline commit.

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
