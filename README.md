# ArvyaX — Immersive Session App

A calm, minimal Flutter app for guided mindfulness sessions with ambient audio, journaling, and session history.

---

## Setup

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Add the ambient audio file (required for audio playback)

Download any royalty-free ambient loop (MP3) from:
- https://pixabay.com/music/search/ambient/
- https://freesound.org/

Rename it to `ambient_loop.mp3` and place it at:
```
assets/audio/ambient_loop.mp3
```

The app will run without this file — the timer and all UI work — but audio will be silent and a small hint will show on the player screen.

### 3. Run
```bash
flutter run                        # debug on connected device
flutter build apk --release        # release APK
flutter build apk --debug          # debug APK
```

---

## Architecture

### Folder structure

```
lib/
├── main.dart                  # Entry point: Hive init, ProviderScope, SystemUI
├── app.dart                   # MaterialApp.router
│
├── core/
│   ├── theme/app_theme.dart   # Color tokens, ThemeData, tag/mood helpers
│   └── router/app_router.dart # GoRouter: ShellRoute + all routes
│
├── data/
│   ├── models/
│   │   ├── ambience.dart          # Ambience value object (fromJson)
│   │   ├── journal_entry.dart     # JournalEntry (toMap/fromMap)
│   │   └── session_state.dart     # SessionState (copyWith, progress, persistence)
│   └── repositories/
│       ├── ambience_repository.dart  # Loads ambiences.json via rootBundle
│       ├── journal_repository.dart   # Hive box: journal_entries
│       └── session_repository.dart   # Hive box: session_state (last active session)
│
├── features/
│   ├── ambience/
│   │   ├── providers/ambience_providers.dart  # ambiencesProvider, searchQueryProvider,
│   │   │                                      # selectedTagProvider, filteredAmbiencesProvider
│   │   ├── screens/
│   │   │   ├── home_screen.dart               # Search + filter chips + 2-col grid
│   │   │   └── ambience_detail_screen.dart    # Hero image + sensory recipe + Start Session
│   │   └── widgets/
│   │       ├── ambience_card.dart             # Stacked image card with gradient overlay
│   │       └── tag_filter_chips.dart          # Animated filter pills
│   │
│   ├── player/
│   │   ├── providers/session_provider.dart    # SessionNotifier: audio + timer + persistence
│   │   ├── screens/session_player_screen.dart # Full-screen player with seek bar
│   │   └── widgets/
│   │       ├── breathing_gradient.dart        # Radial gradient animation (inhale/exhale)
│   │       ├── seek_bar.dart                  # Custom slider showing session elapsed/total
│   │       └── mini_player.dart               # Persistent bottom bar during active session
│   │
│   └── journal/
│       ├── providers/journal_providers.dart   # JournalNotifier (AsyncNotifier over Hive)
│       ├── screens/
│       │   ├── reflection_screen.dart         # Post-session text + mood input
│       │   ├── history_screen.dart            # Chronological list of entries
│       │   └── journal_detail_screen.dart     # Full entry view
│       └── widgets/journal_card.dart          # Card with mood color accent bar
│
└── shared/
    └── widgets/empty_state_widget.dart        # Reusable empty/error state
```

### State management — Riverpod

| Provider | Type | Responsibility |
|---|---|---|
| `ambiencesProvider` | `AsyncNotifierProvider` | Load + cache ambiences from JSON |
| `searchQueryProvider` | `StateProvider<String>` | Live search text |
| `selectedTagProvider` | `StateProvider<String?>` | Active tag filter |
| `filteredAmbiencesProvider` | `Provider` | Derives filtered list from above three |
| `sessionProvider` | `NotifierProvider` | Session lifecycle: audio, timer, persistence |
| `journalProvider` | `AsyncNotifierProvider` | Load + save journal entries via Hive |

### Data flow

```
JSON asset ──► AmbienceRepository ──► ambiencesProvider ──► HomeScreen / DetailScreen
                                                              │
                                                              ▼
                                                        SessionNotifier
                                                        ├── AudioPlayer (just_audio)
                                                        ├── Timer (1s tick)
                                                        └── SessionRepository (Hive)
                                                              │
                                                              ▼
                                                        ReflectionScreen
                                                              │
                                                              ▼
                                                        JournalNotifier ──► Hive ──► HistoryScreen
```

The `ShellRoute` in `app_router.dart` wraps Home, Ambience Detail, History, and Journal Detail screens inside `_MainScaffold`, which stacks the `MiniPlayer` below the page content. The Player and Reflection screens are outside the shell so no mini-player appears there.

---

## Packages used

| Package | Why |
|---|---|
| `flutter_riverpod ^2.5` | Clean, testable state management. Notifiers compose naturally; providers are lazy by default, which suits async JSON + Hive loading. |
| `hive_flutter ^1.1` | Fast, no-code-generation local storage. Used for journal entries and session state — both stored as plain Maps. |
| `just_audio ^0.9` | Reliable audio playback with looping support. Handles local assets and graceful error recovery when the file is absent. |
| `go_router ^14` | Declarative routing with ShellRoute for the persistent mini-player scaffold. Type-safe path parameters for ambience/journal IDs. |
| `uuid ^4.5` | RFC-compliant unique IDs for journal entries without platform dependencies. |

---

## What I'd improve with two more days

1. **Background audio service** — Wrap `just_audio` with `audio_service` so the session continues (with lock-screen controls) when the app is backgrounded. Right now audio pauses on background.

2. **Onboarding / personalisation** — A first-run flow asking for a name and preferred session length would make the greeting feel alive instead of generic.

3. **Richer animations** — The breathing gradient is functional but subtle. A particle-drift or fluid-wave canvas animation (using `CustomPainter`) would make the player feel more immersive without being distracting.

4. **Offline-first images** — Cache the ambience images with `cached_network_image` so cards load instantly and work offline.

5. **Widget tests** — Golden tests for cards, an integration test for the full session → reflection → history flow, and unit tests for `SessionNotifier` timer logic.

6. **Accessibility** — Semantic labels on icon buttons, respect `textScaleFactor` in the player, and ensure all tap targets meet 48×48 dp minimums.
