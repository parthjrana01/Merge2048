# Merge2048

A small, polished 2048-style puzzle game for Android, built with Flutter.
Swipe to slide the tiles; two equal tiles merge into one and add to your score.
Your best score is saved on the device, and merges and game over trigger
native vibrations through a Kotlin platform channel.

## Screenshots

<p align="center">
  <img src="docs/gameplay.jpeg" alt="Gameplay" width="280" />
  &nbsp;&nbsp;
  <img src="docs/game-over.jpeg" alt="Game over screen" width="280" />
</p>
<p align="center"><em>Gameplay &nbsp;·&nbsp; Game over</em></p>

## Running it

```bash
flutter pub get
flutter run            # with an Android device or emulator connected
flutter test           # engine unit tests + a widget smoke test
flutter build apk      # release APK in build/app/outputs/flutter-apk/
```

Requirements: Flutter stable (3.50+, Dart 3.14) and the Android SDK.

## Architecture

```
lib/
├── engine/      Pure Dart game rules (no Flutter imports)
│   ├── tile.dart          Tile model (id, value, row, col, isNew/isMerged flags)
│   └── game_engine.dart   Slide/merge, spawn, game-over detection
├── cubit/       State management (flutter_bloc)
│   ├── game_state.dart    Immutable state: tiles, score, best, game over
│   └── game_cubit.dart    Runs moves through the engine, saves best score, haptics
├── services/    Things that talk to the outside world
│   ├── haptics_service.dart  Only Dart code that uses the MethodChannel
│   └── score_storage.dart    Best score via shared_preferences
├── ui/          Widgets
│   ├── game_page.dart     Screen: header, scores, board, game-over overlay
│   ├── game_board.dart    Grid + AnimatedPositioned tiles
│   ├── tile_widget.dart   Tile look + "appear" / "merge pop" animations
│   ├── swipe_detector.dart Drag gesture → Direction
│   └── app_colors.dart    Color palette
└── main.dart    Wires dependencies together and provides the cubit
```

**Data flow:** `SwipeDetector` → `GameCubit.swipe(direction)` →
`GameEngine.move()` + `spawnTile()` → new `GameState` → `BlocBuilder` rebuilds
the board.

**Why this split?**

- `GameEngine` is plain Dart, so all the rules are covered by fast unit tests
  (`test/game_engine_test.dart`) with a seeded `Random` for repeatable results.
- `GameCubit` is the only place that combines rules, persistence and haptics.
  Its dependencies are passed in through the constructor, so they're easy to
  swap in tests.
- The UI only renders state and forwards gestures.

**Animations:** every tile has a stable `id`. The board keys each
`AnimatedPositioned` by that id, so when a tile's row/col changes Flutter
animates it to the new spot. When two tiles merge, the absorbed tile stays in the
state until the next move (`mergedAway`) and is drawn underneath, so you see it
slide into its partner. The surviving tile then "pops" (a `TweenAnimationBuilder`
keyed by id + value). New tiles scale in after the slide finishes.

## Native haptics: how the Kotlin platform channel works

```
Dart                                   Android (Kotlin)
HapticsService.merge()                 MainActivity.configureFlutterEngine()
  └─ MethodChannel("merge2048/haptics")   └─ MethodChannel(same name).setMethodCallHandler
       .invokeMethod("merge") ───────────────▶ "merge"    → short 25 ms tick
       .invokeMethod("gameOver") ────────────▶ "gameOver" → strong double pulse
```

1. **Dart side** (`lib/services/haptics_service.dart`): `HapticsService` owns
   the `MethodChannel('merge2048/haptics')`. No other Dart code touches the
   channel. Calls are fire-and-forget and catch `MissingPluginException` /
   `PlatformException`, so the game keeps working where haptics aren't
   available (unit tests, iOS, devices without a vibrator).
2. **Android side** (`android/app/src/main/kotlin/.../MainActivity.kt`):
   `MainActivity` registers a handler on the same channel name and switches
   on `call.method`.
   - Gets the `Vibrator` from `VibratorManager` on API 31+, or from the older
     `VIBRATOR_SERVICE` below that, and skips everything if `hasVibrator()` is
     false.
   - **API 26+:** uses `VibrationEffect.createOneShot` (merge) and
     `createWaveform` (game over), with custom amplitudes when the device
     supports amplitude control, otherwise `DEFAULT_AMPLITUDE`.
   - **Below API 26:** falls back to the deprecated `vibrate(ms)` /
     `vibrate(pattern, -1)`.
   - Unknown methods return `result.notImplemented()`.
3. **Permission:** `android.permission.VIBRATE` is declared in
   `AndroidManifest.xml`. It's a normal permission, so there's no runtime
   prompt.

## Tests

`test/game_engine_test.dart` covers:

- sliding left / right / up / down
- merges, e.g. `[2,2,2,2] → [4,4,0,0]`, merges across gaps, vertical merges
- no double merge (`[2,2,4,0] → [4,4,0,0]`, `[4,4,8,8] → [8,16,0,0]`)
- score gained per move
- "moved" detection (a swipe that changes nothing spawns no tile)
- spawning only on empty cells
- game-over detection (full board with and without possible merges)

`test/app_test.dart` is a widget smoke test: it loads the saved best score,
swipes in all four directions and restarts the game.

## What I'd add next

- **iOS haptics in Swift:** implement the same `merge2048/haptics` channel in
  `AppDelegate.swift` with `UIImpactFeedbackGenerator` (merge) and
  `UINotificationFeedbackGenerator(.error)` (game over). The Dart side
  wouldn't change at all.
- **A/B testing with Firebase Remote Config:** drive tunables like the 4-tile
  spawn chance, animation speed or haptic strength from Remote Config, and
  compare retention and session length between variants in Analytics.
- **Leaderboards:** Google Play Games Services (and Game Center on iOS) for
  global and friends' best scores, plus achievements for reaching 512 / 1024 / 2048.
- Undo last move, a "you reached 2048, keep going?" dialog, and a board-size
  setting (the engine already uses a single `size` constant).
