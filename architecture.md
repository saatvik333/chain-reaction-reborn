# Chain Reaction Reborn - Technical Architecture

Version: 1.3.3+6  
Last updated: November 26, 2026

## 1. Purpose and Scope

This document is the implementation-accurate architecture reference for the current codebase in `lib/`.

It covers:
- Runtime bootstrap and platform wiring
- Module boundaries and dependency flow
- Routing and state management
- Core game engine and AI architecture
- Persistence
- Rendering, input and performance strategy
- Testing and known constraints

It intentionally describes what the code does today, not aspirational design.

User-facing text says "orb"; code identifiers still say `atom` (`placeAtom`, `FlyingAtom`, `AtomPainter`).

## 2. Architectural Style

The project uses a pragmatic Feature-First Clean Architecture variant:

- Feature-first module boundaries:
  - `features/game`
  - `features/home`
  - `features/settings`
- Layering inside features where it is useful:
  - `domain` for rules/entities/contracts
  - `data` for persistence/store integration
  - `presentation` for widgets/providers/screens
- Global cross-cutting modules in `core/`:
  - constants, theme, utilities, services

### 2.1 Dependency direction

Preferred direction:
- `presentation -> domain`
- `data -> domain`
- `core` is shared utility infrastructure

Practical deviations:
- Domain entities use `freezed` and import `flutter/foundation.dart` for immutable diagnostics and assertions. Domain is not strictly Flutter-free, but remains UI-framework agnostic in behavior.
- `home` has only a presentation layer.

## 3. Technology Stack

From `pubspec.yaml` (Dart SDK `^3.14.0`, Flutter 3.50.4 pinned in CI; `pubspec.lock` is committed and CI installs with `--enforce-lockfile`):

- Framework: Flutter, `flutter_localizations`, `intl`
- State management: `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`
- Routing: `go_router`
- Immutability/data classes: `freezed_annotation`, `freezed`
- Serialization: `json_annotation`, `json_serializable` (`build.yaml` sets `explicit_to_json: true`, so `GameState.toJson()` returns plain maps)
- Persistence:
  - `shared_preferences` (saved game, settings)
- UI: `hairline` (`packages/hairline`)
- App version: `package_info_plus`
- External links: `url_launcher`
- Desktop integration: `window_manager`
- Display mode tuning: `flutter_displaymode`
- Haptics: `vibration`
- Analysis: `very_good_analysis` (`analysis_options.yaml` excludes `*.g.dart`, `*.freezed.dart`, `lib/l10n/generated/**`)
- Tooling: `build_runner`, `flutter_launcher_icons`, `flutter_native_splash`

## 4. Runtime Bootstrap (`lib/main.dart`)

Startup sequence in `main()`:

1. `WidgetsFlutterBinding.ensureInitialized()`
2. Desktop window initialization on Windows/Linux/macOS (`isDesktopPlatform`, `core/services/platform_support.dart`):
   - `windowManager.ensureInitialized()`
   - window options: default `1024x768`, min `800x600`, centered
3. Open `SharedPreferences`. If the store cannot be read (corrupt file, blocked web storage) the app falls back to an in-memory instance, logs it, and runs with defaults that are not persisted.
4. Build a `ProviderContainer` with overrides:
   - `sharedPreferencesProvider`
   - `gameRepositoryProvider` -> `GameRepositoryImpl(prefs)`
5. `runApp(UncontrolledProviderScope(container: container, child: const MainApp()))`

`MainApp` (a `ConsumerStatefulWidget` and `WidgetsBindingObserver`):
- Orientation policy on mobile only, re-evaluated on every metrics change (so unfolding a foldable frees rotation): shortest side below 600 dp locks portrait up/down, otherwise unrestricted.
- Android: requests the high refresh rate through `flutter_displaymode`.
- Forwards OS brightness changes to `ThemeNotifier.syncPlatformBrightness`.
- `MaterialApp.router` with `goRouterProvider`, localization delegates (`en` only), `themeMode`, `theme` and `darkTheme` from `buildMaterialTheme(currentTheme, isDark: ...)` (a flat Material theme built from the palette, so the few Material widgets left, such as text fields, match; Flutter switches light/dark with the OS in System mode), and a `builder` that wraps the navigator in `AppPaletteScope` (the interface palette and haptic tick, section 17), `AnnotatedRegion` (status bar style) and `DesktopIntegrationWrapper`.
- Widget tests need no purchase fakes.

## 5. Module Map

### 5.1 Core (`lib/core`)

- `constants/`
  - `app_dimensions.dart` (spacing, font sizes, tap-target, orb outline tokens, `column` (the 560 dp page column), `headerHeight`, motion durations `controlMotionMs`/`pageMotionMs`/`themeMotionMs`, `gridSizes`, `flightDurationMs`, animation timing)
  - `breakpoints.dart` (`Breakpoint` enum xs < 600, sm < 840, md < 1200, lg < 1600, xl; `breakpointForWidth`, `supportsTwoPaneLayout`, `contentMaxWidth`)
  - `constants.dart` (`AppConstants.developerUrl` is `https://saatvik.me`; privacy and contact are under `https://crr.saatvik.me`, with a `PRIVACY_POLICY_URL` define; coffee stays `https://buymeacoffee.com/saatvik333`)
- `theme/`
  - `app_theme.dart` (`AppTheme`, `AppThemes.all`, per-mode canvas/text and player colours, `palette(isDark:)` as a `HairlinePalette`). Interface colours come from Hairline; player colours stay game content.
  - `material_theme.dart` (`buildMaterialTheme`, `systemOverlayStyleFor`)
  - `app_palette_scope.dart` (`AppPaletteScope`: feeds `themeProvider` into the design layer)
  - `providers/theme_provider.dart` (`ThemeState`, `ThemeNotifier`, `themeProvider`)
- `presentation/widgets/`
  - `pill_button.dart` (`PillButton`: primary filled accent / secondary outlined, `compact`), `game_selector.dart` (`GameSelector`), `segmented_pill.dart` (`SegmentedPill<T>`: pill-shaped single choice with a sliding thumb; options are radio buttons for assistive technology, take keyboard focus, and stack vertically when labels don't fit; used for Appearance in Settings and the mode on Home)
  - `desktop_integration_wrapper.dart` (menu bar, Esc/F11/Ctrl+Q shortcuts, mouse back button)
- `services/`
  - `haptic/haptic_service.dart`
  - `platform_support.dart` (`isDesktopPlatform`, `isMobilePlatform`)
- `errors/`
  - `domain_exceptions.dart` (`DomainException`, `AIException`)
- `utils/`
  - `app_version.dart` (`appVersionProvider`)

### 5.2 Game Feature (`lib/features/game`)

- `domain/`
  - `entities/`: `GameState`, `Cell`, `Player` (with `PlayerType`, `AIDifficulty`), `FlyingAtom`
  - `logic/game_rules.dart`: `GameRules`, the only place that resolves chains
  - `usecases/place_atom.dart`: `PlaceAtomUseCase`, the animated explosion stream
  - `ai/`: `AIService`, `AIStrategy`, `strategies/{random,greedy,strategic,extreme,god}_strategy.dart`
  - `repositories/game_repository.dart`: contract
- `data/repositories/game_repository_impl.dart`
- `presentation/`
  - `providers/game_state_provider.dart` (`GameNotifier`, `canHumanPlace`)
  - `providers/game_providers.dart` (DI providers, `savedGameProvider`, `isResumableGame`)
  - `providers/player_names_provider.dart`
  - `screens/game_screen.dart`, `screens/winner_screen.dart`
  - `widgets/`: `game_grid`, `scoped_cell_widget`, `cell_widget`, `atom_widget`, `atom_painter`, `flying_atom_widget`, `pause_menu`

### 5.3 Home Feature (`lib/features/home`)

- One Hairline instrument page: the orb, mode segmented control (local 2–8 players or vs computer), Players or Difficulty stepper, grid-size stepper, Continue, and Start. `HomeNotifier`/`HomeState` hold the mode, player count, difficulty and grid size index.
- **Continue game** appears only when `savedGameProvider` holds a save: it is the primary pill with a summary under it, and Start is outlined. Without a save, Continue is absent and Start is primary. **Start game** pushes `NewGameArgs`.
- Bottom bar: Settings and Info. There is no Shop.
- `info_screen.dart`: How to play, Version, Developer, Privacy policy, Contact, and one quiet Buy Me a Coffee link.

### 5.4 Settings Feature (`lib/features/settings`)

- Settings repository contract + SharedPreferences implementation; every getter is synchronous (the store is open before the app starts).
- `SettingsScreen` is a Hairline page; its rows, in order:
  - Appearance (System / Light / Dark)
  - haptic feedback (shown only where haptics exist)
  - orb spin, orb shake, orb pulse and cell highlight
  - the eight players: a colour dot and the name; pressing a row turns the name into a text field in the same place (Enter or leaving the field saves, Escape cancels)
  - Reset settings (in-place accessible two-pill confirmation with outlined `Cancel` and filled `Reset`, announcing `Settings reset` via `liveRegion`; the colour theme is kept). The appearance control matches the separator width.
  - Theme: every swatch is free and selectable.

## 6. Routing (`lib/routing`)

Files:
- `routes.dart`: `AppRoutes` (paths) and `AppRouteNames` (names)
- `route_args.dart`: typed `extra` arguments
- `app_router.dart`: `goRouterProvider`

Route tree (every page except Home is a child of Home, so `go`, `push` and deep links all leave a `[home, page]` stack and back always has a destination):
- `/` -> `HomeScreen`
  - `game` -> `GameScreen(args: GameRouteArgs)`
  - `winner` -> `WinnerScreen(args: WinnerRouteArgs)`
  - `settings` -> `SettingsScreen`
  - `info` -> `InfoScreen`

There is no Themes page: the theme is chosen in Settings. `/palette` is an unknown location and shows `RouteErrorScreen`.

Route arguments (`route_args.dart`):
- `sealed class GameRouteArgs`: `NewGameArgs(playerCount, gridSize, aiDifficulty?)` starts a game (`gridSize` is a key of `AppDimensions.gridSizes`); `ResumeGameArgs` resumes the save.
- `WinnerRouteArgs(winnerPlayerIndex, winnerName, totalMoves, gameDuration, territoryPercentage, playAgain)`; `playAgain` is a `NewGameArgs`.

Redirects: `game` redirects to Home when `state.extra` is not a `GameRouteArgs`, and `winner` when it is not a `WinnerRouteArgs` (the extra is lost on refresh and deep links).

Navigation:
- Home starts with `pushNamed(game, extra: NewGameArgs(...))` or `ResumeGameArgs()`.
- Game to winner and winner "Play again" use `pushReplacementNamed`, which builds a fresh screen each time. Exit and "Main menu" use `goNamed(home)`.
- Pages cross-fade (`AppDimensions.pageMotionMs`, 280 ms) with no transition when the OS asks to reduce motion. An unknown location renders `RouteErrorScreen`.
- The pause menu is not a router page: `GameScreen` pushes `PauseMenu` (`pause_menu.dart`) onto the navigator as a `CanvasPageRoute`, and it pops with a `PauseMenuAction` (`newGame`, `exit`) or null (resume).

## 7. State Management

The app uses Riverpod with both manual providers and code-generated providers (`@riverpod`).

### 7.1 Key providers by responsibility

- App/theme/settings:
  - `themeProvider` (`NotifierProvider<ThemeNotifier, ThemeState>`)
  - `ThemeState` holds `currentTheme`, `themeMode` (`ThemeMode`, default `system`), `isDarkMode` (the resolved mode), visual/haptic toggles, `palette` (the interface tokens, section 17) and `playerColors` (game content)
  - `ThemeNotifier`: `setTheme`, `setThemeMode`, the `set*On` toggles, `syncPlatformBrightness`, `resetSettings`. `build` loads the saved settings synchronously (`_load`), so the first frame already has the user's theme.
  - derived selectors: `isDarkModeProvider`, `isHapticOnProvider`
- Home setup:
  - `homeProvider` (`HomeNotifier`, `@riverpod`): mode, player count, difficulty, grid size index (one step; no wizard state)
- Game runtime:
  - `gameProvider` (`GameNotifier`, `@riverpod`, state is `GameState?`)
  - `savedGameProvider` (`Provider.autoDispose<GameState?>`, synchronous): the resumable save; `GameNotifier` invalidates it after every save and clear
  - DI providers in `game_providers.dart`: `gameRulesProvider`, `gameRepositoryProvider` (must be overridden), `aiServiceProvider`, `hapticServiceProvider`, `placeAtomUseCaseProvider`
  - `playerNamesProvider` (`PlayerNamesNotifier`, `PlayerNamesState.displayName(index, l10n)`, names trimmed and cut to `kMaxPlayerNameLength = 16`)
- Settings infra:
  - `sharedPreferencesProvider` (must be overridden)
  - `settingsRepositoryProvider`

### 7.2 Game state update path

For a human move:

1. A cell tap or Enter/Space -> `GameNotifier.placeAtom(x, y)`. It is ignored while paused or unless `canHumanPlace` allows it (a state exists, nothing is processing, a human is to move and the cell is legal).
2. The pre-move state is pushed on the undo history (human turns only, at most 50), a light haptic fires, and `PlaceAtomUseCase` is subscribed to. `isProcessing` is set at once to block input.
3. Each emitted state (orb placed, wave departing with `flyingAtoms`, wave landed) becomes the provider state. An explosion start triggers the explosion haptic for human moves.
4. On completion `_advanceTurn` calls `GameRules.nextTurn`. If the game is over, the save is deleted (and a heavy haptic fires for human moves); otherwise the turn boundary is saved and, if the next player is a computer, `_playAITurn` runs.

Computer turn: `AIService.getMove` is awaited; the move is validated with `GameRules.isValidMove` and played through the same `_runMove`. A computer move that fails, is invalid, or whose stream is rejected is skipped (the turn advances) so the game cannot stall. A human move whose stream is rejected or errors restores the pre-move state and drops its undo entry.

Other behaviors:
- `pause()` pauses the move stream and holds a computer move that finishes meanwhile; `resume()` continues both. The game screen pauses while the pause page is open.
- `undo()` restores the previous human-turn state (and so also removes any computer move after it). It is disabled while paused, processing, or after game over.
- `restart()` replaces the game with a new one for the same players and grid.
- `loadSavedGame()` returns a `bool`: it restores the save (clearing `isProcessing` and `flyingAtoms`) and lets the computer move at once if it is its turn, or returns false, leaving the state untouched, when nothing resumable is saved.
- An epoch counter and `ref.mounted` checks drop async work started for an earlier game or after dispose.
- `reduceMotion` (set by `GameScreen` from `MediaQuery.disableAnimationsOf`) makes chain reactions resolve with zero flight duration.

## 8. Domain Model and Rules

### 8.1 Entities

- `Cell`
  - `capacity`: stable max orbs (`1` corner, `2` edge, `3` center)
  - `isAtCriticalMass`: `atomCount > capacity` (critical mass is capacity + 1: 2, 3, 4)
- `Player`
  - `type`: human/ai
  - `difficulty`: `easy|medium|hard|extreme|god` (null for humans)
- `GameState`
  - full grid snapshot, players, turn pointers, totals, winner/game-over flags, start/end times
  - `isProcessing` gates input while chain/AI logic runs
  - `gridSizeKey` (key of `AppDimensions.gridSizes` matching the board, null for a custom size), `isOpeningRound` (`turnCount < players.length`), `formattedDuration` (`MM:SS`, `H:MM:SS` from one hour)
  - JSON-serializable; `fromJson(toJson())` round-trips without `jsonEncode`

### 8.2 GameRules: the single chain resolver

`GameRules` is a pure `const` class; no method mutates its arguments. The game engine and every AI simulation resolve chains through it, so they cannot disagree:
- `calculateCapacity`, `isValidMove`, `getValidMoves`, `getNeighbors`, `soleOwnerId`
- `placeOrb`: copy of the grid with one more orb
- `explodeWave`: every critical cell explodes together; returns the sources, targets, the board with the orbs departed and the board with them landed (null when stable)
- `resolveChain(grid, playerId:, stopWhenSoleOwner:)`: waves until stable, optionally stopping when one owner remains
- `simulateMove(state, move)`: place, resolve instantly, advance via `nextTurn`; used by the AI
- `nextTurn(state, now:)`: increments `turnCount`, skips eliminated players after the opening round, and ends the game when one owner remains after it
- `checkWinner`, `initializeGame(players, gridSize: key)` (throws `ArgumentError` for an unknown key)
- Dates enter through `now:`/`clock`; the rules never read the clock themselves except as the `nextTurn` fallback.

### 8.3 Explosion propagation (`PlaceAtomUseCase`)

`PlaceAtomUseCase(GameRules, {clock})` returns a `Stream<GameState>` and is empty for an invalid move. Per move it emits:
1. the board with the orb placed (`isProcessing`, `totalMoves + 1`)
2. per explosion wave, one state with the exploded cells emptied and all of that wave's orbs in `flyingAtoms` (ids `fly_<move>_<wave>_<x>_<y>_<k>`, unique within a move), then a delay of `flightDuration` (default `AppDimensions.flightDurationMs`; no timer at all when zero), then one state with the orbs landed and `flyingAtoms` empty
3. winner short-circuit: after each landing, if one player owns the board (never during the opening round) the final state has `isGameOver`, `winner` and `endTime` (from `clock`) set, and the stream ends

### 8.4 Versioned persistence of `GameState`

See section 11.1: the repository stores `{version, state}` and rejects anything inconsistent.

## 9. AI Architecture (`lib/features/game/domain/ai`)

Strategies are synchronous and deterministic for a given `Random`: `Point<int> getMove(GameState, Player, Random)`. They simulate through `GameRules.simulateMove`, never mutate the input, and only return legal moves (`AIException` when none exists).

`AIService.getMove(state, player)`:
- throws `AIException` if the game is over
- seeds `Random` with `totalMoves * 31 + turnCount * 17 + stableHash(player.id)`, a platform-independent hash (`String.hashCode` differs between the VM and web), so the same position always gives the same move
- runs `_computeMove` through `compute(...)` with `AIComputeParams` (plain data only: no closures, no `Ref`)
- `_computeMove` first waits 300-700 ms (a "thinking" pause drawn from the seeded `Random`), then calls `moveWithFallback`
- fallback: any unexpected strategy failure is logged and replaced by a random legal move; `AIException` (no legal move) is rethrown, and a failure of the computation itself is wrapped in an `AIException`

Difficulty mapping (`strategyFor`):
- `easy` -> `RandomStrategy`
- `medium` (and a player without a difficulty) -> `GreedyStrategy`
- `hard` -> `StrategicStrategy`
- `extreme` -> `ExtremeStrategy`
- `god` -> `GodStrategy`

### 9.1 Strategy behavior summary

- Easy (`RandomStrategy`): uniform random legal move.
- Medium (`GreedyStrategy`):
  - prefers moves that explode immediately (`atomCount == capacity`)
  - avoids cells adjacent to enemy primed cells (`atomCount >= capacity`)
  - reinforces its own cells, otherwise random among candidates
- Hard (`StrategicStrategy`):
  - one-move simulation scoring material, cells, captures, vulnerability and edge position, plus random jitter
  - plays a random move 25% of the time (`_difficultyFactor = 0.75`)
- Extreme (`ExtremeStrategy`):
  - its own move plus the next player's best reply, with alpha-beta style cut-off at the reply layer (cuts only on strictly worse values)
  - takes an immediate win; equal best moves (`BestMoves`) are picked uniformly
- God (`GodStrategy`):
  - minimax with alpha-beta pruning and score-based move ordering; equal best root moves are picked uniformly
  - depth 2 or 3, chosen from a node budget (`_searchBudget = 8000`) over the average branching factor of all players; always takes an immediate win
  - no intentional blunder factor

Important correctness note:
- "God" is maximum-strength in this app, but not mathematically perfect in all states because search is depth-limited.

## 10. Rendering and Performance

### 10.1 Grid update granularity

- `GameGrid` builds board layout and the animation master clock (one `AnimationController` driving every orb animation; stopped while paused, under reduced motion, or when all animation toggles are off).
- `ScopedCellWidget` watches only its cell via `gameProvider.select`, plus `canHumanPlace` and the owner, so a move rebuilds just the cells it changes.
- The cell grid sits in a `RepaintBoundary`.

### 10.2 Orb rendering

- Stable cell orbs are rendered by `AtomWidget`/`AtomPainter`; each orb has a thin contrasting outline.
- Flying projectiles are separate overlay widgets (`FlyingAtomWidget`) in a `_FlyingAtomsLayer` that rebuilds without touching the cells.

### 10.3 Input model

- Pointer taps and keyboard: the board is a single focus stop; arrows move the selection (shown only in keyboard-highlight mode), Enter/Space places an orb.
- `GameScreen` shortcuts: Ctrl+Z and Cmd+Z undo, Esc opens the pause page; the pause button and the platform back gesture do the same (`PopScope(canPop: false)`).
- Input is blocked while `isProcessing`, paused, or during a computer turn.

### 10.4 Accessibility and reduced motion

- Cells, the board, the turn line (live region), and every control carry semantics labels; text scales without clipping (pages scroll, rows wrap, `SegmentedPill` stacks).
- Every control is a `Pressable` (or a component built on it) with a name, role and state, at least 48 dp. There are no tooltips: the names are semantics labels (`GameSelector`'s chevrons take their names through parameters still called `previousTooltip`/`nextTooltip`).
- `MediaQuery.disableAnimationsOf` is honored by the board animations, flight duration, page and pause-page transitions, and every design-layer control through `context.motion`.

## 11. Persistence and Data Management

### 11.1 Game persistence

- Contract: `GameRepository` (`saveGame`, synchronous `loadGame`, `clearGame`). Storage errors are logged and swallowed.
- Impl: `GameRepositoryImpl` + SharedPreferences, key `active_game_state`.
- Value: `{"version": 1, "state": {...}}` (`schemaVersion`). Data that is corrupt, from another version, has a ragged board, misplaced cells, or an unknown owner loads as null and is deleted (in the background; `loadGame` does not wait for the delete).
- `GameNotifier` saves at every turn boundary and deletes the save when the game ends. Leaving the game keeps the save.
- Continue game: `savedGameProvider` exposes the save when it exists, is not finished, and is on a preset board (`isResumableGame`); Home shows **Continue game** for it and pushes `ResumeGameArgs`. If nothing resumable remains, `GameScreen` returns to Home (which no longer offers it) without a message.

### 11.2 Settings persistence

- Contract: `SettingsRepository`
- Impl: `SettingsRepositoryImpl` + SharedPreferences
- Stores the theme name, `themeMode` (`system|light|dark`; a legacy boolean `isDarkMode` is still read when no mode is stored, and removed the next time a mode is saved) and the haptic, orb spin/shake/pulse and cell-highlight toggles.
- `ThemeNotifier` reads the stored values synchronously in `_load` (at build and after a reset), so nothing changes colour or position after launch.

### 11.3 Player names

- Managed by `playerNamesProvider`; loaded synchronously at build from `SettingsRepository.getPlayerNames()` (SharedPreferences key `playerNames`, a JSON map of 1-based index to name) so a game started right after launch uses them, and saved on every change.
- "Reset settings" clears them after in-place confirmation (`resetNames()` and `clearSettings()`).

## 12. Free content and support

Every theme is free. There is no shop, purchase, restore, or lock. Info shows one optional outbound Buy Me a Coffee link for Saatvik (`https://buymeacoffee.com/saatvik333`). Developer opens `https://saatvik.me`. Privacy and contact use `https://crr.saatvik.me`. If a link cannot open, the URL is copied and the row says so. Theme names (`Default`, `Earthy`, `Aurum`, `Ambra`, `Rosa`, `Celeste`, `Salvia`, `Notte`) are data in `AppTheme` and are not localized. The last six are the Hairline built-ins. A saved name that is no longer in the set loads as Default.

## 13. Platform-Specific Behavior

### 13.1 Mobile (Android/iOS)

- Orientation locked to portrait for phones only (shortest side < 600 dp).
- Haptics via the `vibration` package (`lightImpact`, `heavyImpact`, explosion pattern); no-ops without a vibrator and off platforms where the plugin does not exist (the setting is hidden there).
- Android: high-refresh-rate request via `flutter_displaymode`; `targetSdk` follows Flutter's default (`flutter.targetSdkVersion`); predictive back is opted in (`enableOnBackInvokedCallback`); signing is described in section 13.4 and backup rules in section 12.6.

### 13.2 Desktop (Windows/Linux/macOS)

- Native window configuration through `window_manager`.
- The desktop wrapper adds:
  - a platform menu bar (About, Quit where the platform provides it, fullscreen toggle)
  - keyboard shortcuts: `Esc` back (all platforms), `Ctrl+Q` and `F11` (desktop only)
  - mouse back-button handling (desktop only; browsers handle their own history)
- Esc and the back button pop one route; at the root nothing happens, so the window is never minimized.
- Identity on every platform: `xyz.saatvik.chain_reaction_reborn`, "Chain Reaction Reborn".

### 13.3 Web

- The web build runs the same code.
- SharedPreferences falls back to in-memory storage if the browser blocks storage.

### 13.4 Build and release

- Android signing: a release is signed only when `KEYSTORE_PATH` (relative to `android/app/`), `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD` are all set. Otherwise local release builds use the debug key and release builds with `CI` set fail with a `GradleException`.
- `.github/actions/setup-flutter` pins Flutter 3.50.4, runs `flutter pub get --enforce-lockfile` and `build_runner`. `.github/actions/build-android-release` checks the four secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`), decodes the keystore into `$RUNNER_TEMP`, builds obfuscated per-ABI APKs (arm, arm64, x64) and deletes the keystore.
- `android.yml` (push and pull request to `main`/`develop`): analyze, test with coverage, then a signed release APK build on push or a debug APK build on pull requests.
- `release.yml` (tags `v*`): quality gate (tag must equal the pubspec version name; the release must not already exist; analyze; test), then Android, Linux (Ubuntu 22.04, so glibc 2.35+), Windows (VC++ runtime DLLs bundled), macOS (unsigned, zipped with `ditto`) and Web builds, then one GitHub release. Only the release job has `contents: write`.

## 14. Testing Strategy and Coverage

Tests use hand-written fakes (no mocking packages). Current automated tests in `test/`:

- `test/features/game/domain/`:
  - `logic/` `game_rules_test.dart`, `game_rules_extended_test.dart`: capacity, legal moves, `explodeWave`/`resolveChain`/`simulateMove` (against a one-at-a-time oracle on random boards), turns, winner rules
  - `usecases/place_atom_test.dart`: wave batching, delays, zero-duration, winner short-circuit, opening-round guard, id uniqueness
  - `entities/` `game_state_test.dart`, `domain_assertion_test.dart`
  - `determinism_test.dart`
  - `ai/` `ai_strategy_test.dart` (all five strategies: legal moves, immediate wins, determinism, no input mutation, exact scores for Extreme and God, `BestMoves`), `ai_service_test.dart` (`compute` end to end, fallback, `stableHash`)
- `test/features/game/data/repositories/game_repository_impl_test.dart`: round trip, versioned envelope, unreadable saves dropped, storage errors swallowed
- `test/features/game/presentation/`: `providers/game_notifier_test.dart` (start/resume, moves, computer, undo, pause, haptics), `providers/saved_game_provider_test.dart` (the save is there on the first synchronous read; a finished game is not offered), `widgets/atom_painter_test.dart`; fakes in `game_fakes.dart`
- `test/screens/`: `game_screen_test.dart` (top line keeps its layout across turns, pause page, resume, game over, 320×640 at 200% text), `winner_screen_test.dart`; harness `game_test_app.dart`
- `test/core/theme/`: `theme_provider_test.dart`, `app_theme_contrast_test.dart`, `palette_test.dart`
- `test/core/presentation/`: harness `test_app.dart` (options for reduced motion, text scale and view size)
- `test/features/home/`: home screen (switching mode moves nothing, actions, Tab order, semantics, layout, 320×640 at 200% text), provider, orb, info screen (including the in-place link failure); router helper `home_test_router.dart`
- `test/features/settings/`: `settings_repository_impl_test.dart`, `settings_screen_test.dart` (row order, switches, appearance, inline name editing, in-place reset, theme swatches, 320×640 at 200% text); fake in `fake_settings_repository.dart`
- `test/routing/`: `app_router_test.dart` (every page a child of Home, no Shop, redirects, reduced motion), `desktop_integration_wrapper_test.dart`; harness `test_app.dart`
- `test/widget_test.dart`: the real `MainApp` on in-memory storage

Shared helpers: `test/utils/test_helpers.dart` (`createTestPlayers`, `createTestState`, `boardState`/`layoutOf` text boards, `randomGame`, `resolveOneAtATime`, fixed `testStartTime`).

CI runs `flutter analyze --no-fatal-infos` and `flutter test` (with `--coverage` in `android.yml`); there is no coverage threshold.

## 15. Known Constraints and Tradeoffs

- AI correctness vs latency:
  - Stronger strategies are depth-limited for responsiveness.
- Domain purity tradeoff:
  - entities rely on Flutter foundation utilities.
- Localization scope:
  - only English (`en`) is shipped; `lib/l10n/generated/` is committed.
- Every theme is free on every platform.

## 16. How to Extend Safely

Recommended extension patterns:

- New AI difficulty:
  1. Add an enum case to `AIDifficulty` (`player.dart`) and regenerate (`dart run build_runner build --delete-conflicting-outputs`); saved games serialize it by name
  2. Implement an `AIStrategy` in `features/game/domain/ai/strategies/` (synchronous `getMove(state, player, random)`, simulate through `rules.simulateMove`, use `requireValidMoves`)
  3. Add the case to `strategyFor` in `ai_service.dart` (the switch is exhaustive)
  4. Add the label: an ARB key (`difficultyXxx` in `app_en.arb`) and the `AIDifficultyLabel` switch in `home_labels.dart`; add tests next to `ai_strategy_test.dart`
- New setting toggle:
  1. Add getter/setter and key in `SettingsRepository` + `SettingsRepositoryImpl` (and remove the key in `clearSettings`)
  2. Add the field to `ThemeState` (constructor, `copyWith`), read it in `ThemeNotifier._load` (synchronous), and add a `setXxxOn` mutator
  3. Add ARB strings and a `SwitchRow` to `SettingsScreen`; update the fake in `test/features/settings/fake_settings_repository.dart`
- New route/screen:
  1. Add the path and name to `AppRoutes` and `AppRouteNames`
  2. Register a child `GoRoute` of Home in `app_router.dart` (add a `redirect` and a typed args class in `route_args.dart` if it needs an `extra`)
  3. Build the page from Hairline (`HairlinePage`, section 17) and navigate using named routes (`pushNamed`/`goNamed`)
- New theme:
  1. Add an `AppTheme` with an `accentRole` to `AppThemes` (and to `AppThemes.all`). Its Settings swatch appears on its own, and `palette_test.dart` checks its contrast.
- Changing `@riverpod`, `@freezed` or `@JsonSerializable` code: run `dart run build_runner build --delete-conflicting-outputs` and commit the regenerated files in the same change. Bump `GameRepositoryImpl.schemaVersion` when `GameState`'s JSON changes incompatibly.

## 17. Design system (`packages/hairline`)

Every screen uses Hairline 0.1.0. `AppPaletteScope` wraps the navigator in `HairlineAnimatedScope`. Game palettes are derived with `deriveHairlinePalette`.

- **Flat colour.** Surfaces are the canvas colour. Board cells keep their ownership tint as game content.
- **Hairlines.** Structure is 1 dp rules. No cards or shadows.
- **One accent.** Accent marks what is on, chosen, or live. Player colours appear only on the board.
- **Circles and pills.** Hairline pills, steppers, segmented controls, toggles, and swatches.
- **One centred column.** Home is a `HairlineInstrumentPage`. Settings and Info are `HairlinePage`s. Game and pause use `HairlineSurface` and `HairlineHud`.
- **Calm motion.** Pages and themes cross-fade. Reduced motion skips animation.
- **Nothing shifts.** Continue, HUD slots, and in-place questions keep reserved space. UI states are explicit (`HairlineUiState`).
- **Fewest elements.** Questions appear in place. No snackbars, ads, or purchase chrome.
- **Fully free.** Every theme swatch is selectable. The only support control is the optional Buy Me a Coffee link on Info.
