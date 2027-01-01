# Chain Reaction Reborn - Technical Architecture

Version: 1.3.2+5  
Last updated: November 26, 2026

## 1. Purpose and Scope

This document is the implementation-accurate architecture reference for the current codebase in `lib/`.

It covers:
- Runtime bootstrap and platform wiring
- Module boundaries and dependency flow
- Routing and state management
- Core game engine and AI architecture
- Persistence and in-app purchase systems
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
  - `features/shop`
- Layering inside features where it is useful:
  - `domain` for rules/entities/contracts
  - `data` for persistence/store integration
  - `presentation` for widgets/providers/screens
- Global cross-cutting modules in `core/`:
  - constants, the design system (`design/`, section 17), theme, shared widgets, utilities, services

### 2.1 Dependency direction

Preferred direction:
- `presentation -> domain`
- `data -> domain`
- `core` is shared utility infrastructure

Practical deviations:
- Domain entities use `freezed` and import `flutter/foundation.dart` for immutable diagnostics and assertions. Domain is not strictly Flutter-free, but remains UI-framework agnostic in behavior.
- `home` has only a presentation layer.
- `shop` keeps its services in `data/services` and its small domain types in `domain/`.

## 3. Technology Stack

From `pubspec.yaml` (Dart SDK `^3.12.0`, Flutter 3.44.1 pinned in CI; `pubspec.lock` is committed and CI installs with `--enforce-lockfile`):

- Framework: Flutter, `flutter_localizations`, `intl`
- State management: `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`
- Routing: `go_router`
- Immutability/data classes: `freezed_annotation`, `freezed`
- Serialization: `json_annotation`, `json_serializable` (`build.yaml` sets `explicit_to_json: true`, so `GameState.toJson()` returns plain maps)
- Persistence:
  - `shared_preferences` (saved game, settings)
  - `flutter_secure_storage` (purchase ledger)
- IAP: `in_app_purchase`, `in_app_purchase_android` (explicit consumption and Play acknowledgement results)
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
5. Read `iapServiceProvider` and `themeOwnershipGuardProvider` once, before the first frame (inside a try/catch that logs). The store drops purchase updates nobody listens to, and an unowned premium theme must be reverted at startup.
6. `runApp(UncontrolledProviderScope(container: container, child: const MainApp()))`

`MainApp` (a `ConsumerStatefulWidget` and `WidgetsBindingObserver`):
- Orientation policy on mobile only, re-evaluated on every metrics change (so unfolding a foldable frees rotation): shortest side below 600 dp locks portrait up/down, otherwise unrestricted.
- Android: requests the high refresh rate through `flutter_displaymode`.
- Forwards OS brightness changes to `ThemeNotifier.syncPlatformBrightness`.
- `MaterialApp.router` with `goRouterProvider`, localization delegates (`en` only), `themeMode`, `theme` and `darkTheme` from `buildMaterialTheme(currentTheme, isDark: ...)` (a flat Material theme built from the palette, so the few Material widgets left, such as text fields, match; Flutter switches light/dark with the OS in System mode), and a `builder` that wraps the navigator in `AppPaletteScope` (the interface palette and haptic tick, section 17), `AnnotatedRegion` (status bar style) and `DesktopIntegrationWrapper`.
- `MainApp` never touches IAP, so widget tests need no IAP fakes.

## 5. Module Map

### 5.1 Core (`lib/core`)

- `constants/`
  - `app_dimensions.dart` (spacing, font sizes, tap-target, orb outline tokens, `column` (the 560 dp page column), `headerHeight`, motion durations `controlMotionMs`/`pageMotionMs`/`themeMotionMs`, `gridSizes`, `flightDurationMs`, animation timing)
  - `breakpoints.dart` (`Breakpoint` enum xs < 600, sm < 840, md < 1200, lg < 1600, xl; `breakpointForWidth`, `supportsTwoPaneLayout`, `contentMaxWidth`)
  - `constants.dart` (`AppConstants.developerUrl`, `privacyPolicyUrl` with a `PRIVACY_POLICY_URL` define)
- `design/`: the design system (section 17): `palette`, `scope`, `pressable`, `glyphs`, `controls`, `layout`, `type`, exported by `design.dart`
- `theme/`
  - `app_theme.dart` (`AppTheme`, `AppThemes.all`, per-mode canvas/text and player colours, `palette(isDark:)` built from the theme's `accentRole`, `productId`/`isPremium`). Interface colours come only from `context.palette`; there is no surface, subtitle, border or danger colour any more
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

- One step, no header: the orb (flat and still), a `SegmentedPill` for the mode (local multiplayer / against the computer), one `GameSelector` that is Players (2 to 8) or Difficulty (the same height, so switching mode moves nothing), the grid size `GameSelector`, then the actions. `HomeNotifier`/`HomeState` hold the mode, player count, difficulty and grid size index; each mode keeps its own setting while the other is selected.
- Actions: **Start game** pushes `NewGameArgs`. When `savedGameProvider` holds a game (read synchronously, so the first frame is final), **Continue game** is the primary pill with a dim summary line under it and Start game is outlined; without a save, Start game is the primary pill.
- Bottom bar (`home_bottom_bar.dart`): dim `GlyphButton`s for settings, shop and info, each pushed on top of Home. There is no Themes destination.
- Layout: one centred column on xs/sm; md and wider keep two panes (orb left, controls right). Either way the content is centred on the screen's vertical centre line (the bar's height is reserved above it), the controls are at most 400 dp wide, and the page scrolls when the window or the text size leaves too little room.
- `info_screen.dart`: an `AppPage` of ruled rows: How to play (three paragraphs), Version (tabular value, `…` until `package_info_plus` answers), Developer, Privacy policy and Contact (link rows). A link that cannot be opened is copied to the clipboard and the row's own second line says so in `accentText` (and is announced to screen readers).

### 5.4 Settings Feature (`lib/features/settings`)

- Settings repository contract + SharedPreferences implementation; every getter is synchronous (the store is open before the app starts).
- `SettingsScreen` is an `AppPage`; its rows, in order:
  - Appearance (System / Light / Dark `SegmentedPill`; the group is named once for assistive technology)
  - haptic feedback switch (shown only where haptics exist)
  - orb spin, orb shake, orb pulse and cell highlight switches (`SwitchRow`)
  - the eight players: a colour dot and the name; pressing a row turns the name into a text field in the same place (Enter or leaving the field saves, Escape cancels, at most `kMaxPlayerNameLength` characters; an empty name restores the default)
  - Reset settings (`ConfirmRow`: asks in place with Keep / Reset, then says "Settings reset" on the row; the colour theme is kept)
  - Theme (last row): the current theme's name and every theme as a `ThemeSwatch`. Ownership comes from `ownedThemesProvider` and `debugUnlockAllThemesProvider`; a locked premium swatch opens the Shop (`pushNamed(shop)`), so back returns to Settings.

### 5.5 Shop Feature (`lib/features/shop`)

- `data/services/`: `iap_service.dart`, `purchase_ledger.dart`, `purchase_validation_service.dart`
- `domain/`: `shop_products.dart` (product IDs), `entities/shop_event.dart` (`ShopEvent`, `ShopFailure`, `PurchaseFlowStatus`)
- `presentation/`: `providers/shop_provider.dart` and `screens/purchase_screen.dart` only. The page is an `AppPage` and owns everything it shows (see 12.3): there are no shop widgets, no dialogs and no snackbars.
  - Rows exist from the first frame: when purchases are unsupported a first text row says so; then one row per premium theme pack (decorative swatch, "<Name> theme pack", a second line with its state: Loading…, Locked, Owned, In use, Purchasing…, Pending, Unavailable, or an outcome or error in `accentText`; a compact pill at the end: the price, "Use", or nothing), the coffee row, and a Restore purchases row.
  - Each row reserves room for its widest fixed pill label, so a row keeps its size while products load.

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
  - `shop` -> `PurchaseScreen`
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
- Shop (`shop_provider.dart`, all `@riverpod`):
  - `iapServiceProvider` (keep-alive), `ownedThemesProvider` (keep-alive), `themeOwnershipGuardProvider` (keep-alive), `debugUnlockAllThemesProvider` (keep-alive), `shopProvider` (`ShopNotifier`)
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
- "Reset settings" (the `ConfirmRow` in Settings) clears them (`resetNames()` and `clearSettings()`).

## 12. Shop and IAP Architecture

### 12.1 Entitlement model

- Premium themes are identified by product ID (`AppTheme.productId`): `theme_earthy`, `theme_pastel`, `theme_amoled`. `kThemeProductIds` is derived from `AppThemes.all`.
- Support tip: `support_coffee` (a consumable).
- Owned themes are read from the on-device `PurchaseLedger` by `ownedThemesProvider`; it never waits on the network and reloads when a purchase is granted or restored.

### 12.2 Services and stores

- `IAPService`: one keep-alive instance (`iapServiceProvider`), created in `main()`. `start()` subscribes to the purchase stream immediately, then re-queries owned purchases; it is safe to call more than once. The query runs again every time the app resumes (`AppLifecycleListener`).
- `PurchaseLedger` (`flutter_secure_storage`, key `theme_entitlements`): purchase key to product ID. The purchase key is the Play purchase token (the purchase ID on iOS). Bad entries are skipped; an unreadable ledger reads as empty and rebuilds from the next store sync.
- Unsupported platforms: purchases work on Android and iOS only (web is checked first). Elsewhere the service never touches `InAppPurchase.instance` or secure storage and reports nothing owned; `ShopState.isSupported` is false and the Shop page's first row says purchases are unavailable. iOS has no store setup in this repository.

### 12.3 Purchase pipeline

- Store updates are handled one batch at a time, each purchase in its own try/catch; owned-purchase queries also run one at a time.
- Granting a theme: validate -> record in the ledger -> only then complete (acknowledge) with the store. A failed validation or failed save leaves the purchase uncompleted, so the store delivers it again on a later sync (Google Play refunds purchases that are never acknowledged), and the user is told. A failed acknowledgement is only logged; the next sync retries.
- `PurchaseValidationService`: on-device check only: local and server verification data must be non-empty.
- Coffee: bought with auto-consume off on Android and consumed explicitly after validation, including tips the store redelivers; StoreKit auto-consumes.
- Pending payments: Google Play's restore marks every owned purchase `restored`, including unpaid orders, so `IAPService` checks the Play purchase state and treats `pending` orders as pending (not granted). Pending products are tracked in `flowStatuses`; on Android a product is cleared once a later query no longer lists it.
- Outcomes are `ShopEvent`s on `IAPService.events` (completed, restored, pending, cancelled, failed with a `ShopFailure`, restore completed/failed). `PurchaseScreen` subscribes itself and keeps the latest outcome per product: it appears in `accentText` on that row's second line until the row is used again (a completed theme purchase turns the row into Owned with a "Use" pill). Restore results ("Restored 2 theme packs", "Nothing to restore") appear on the Restore row. Cancellations and errors that Play reports without a product ID go to the row last bought. "Item already owned" triggers an automatic restore.
- `ShopNotifier` (`@Riverpod(retry: _noRetry)`) holds the store products, per-product flow status and restore progress. A load failure is not retried silently: each theme pack row says so, and the Restore row offers a compact Retry in place of Restore until the shop loads. Restore stays disabled until the shop has loaded.

### 12.4 Ownership guard and debug semantics

- `themeOwnershipGuardProvider` (read in `main()`): once the startup sync has settled and ownership has reloaded, an active premium theme the user does not own is reverted to `AppThemes.defaultTheme` via `ThemeNotifier.setTheme`.
- `debugUnlockAllThemesProvider` is `kDebugMode`. When true the guard is off and every theme can be selected without owning it; the buy path still goes through the store. Release builds enforce ownership.

### 12.5 UX fallback for support purchase

If the `support_coffee` product is unavailable, the coffee row's pill reads "Open" and opens `https://buymeacoffee.com/saatvik333`. If the launch fails, the link is copied to the clipboard and the row's second line says so.

### 12.6 Known limits

- No server-side receipt validation: a rooted device can forge entitlements.
- Refunds are not revoked: without a server the app cannot detect one.
- Android backups exclude the secure-storage files (`backup_rules.xml`, `data_extraction_rules.xml`); purchases are recovered from the store by the startup/resume re-query or **Restore purchases**.
- Theme names (`Earthy`, `Pastel`, `Amoled`) are data in `AppTheme` and are not localized.
- If Play refuses to open the purchase sheet because the item is already owned, the user sees "couldn't open the store" instead of the automatic restore (the plugin only returns `false`).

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

- The web build runs the same code; purchases are unsupported there (see 12.2).
- SharedPreferences falls back to in-memory storage if the browser blocks storage.

### 13.4 Build and release

- Android signing: a release is signed only when `KEYSTORE_PATH` (relative to `android/app/`), `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD` are all set. Otherwise local release builds use the debug key and release builds with `CI` set fail with a `GradleException`.
- `.github/actions/setup-flutter` pins Flutter 3.44.1, runs `flutter pub get --enforce-lockfile` and `build_runner`. `.github/actions/build-android-release` checks the four secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`), decodes the keystore into `$RUNNER_TEMP`, builds obfuscated per-ABI APKs (arm, arm64, x64) and deletes the keystore.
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
- `test/core/design/`: `palette_test.dart` (every contrast guarantee for every theme and mode), `layout_test.dart` (`SwitchRow`, `ConfirmRow`, `ThemeSwatch`, `AnimatedPaletteScope`)
- `test/core/presentation/`: `PillButton`, `GameSelector`, `SegmentedPill`; harness `test_app.dart` (wraps the app in `AppPaletteScope`; options for reduced motion, text scale and view size)
- `test/core/theme/`: `theme_provider_test.dart`, `app_theme_contrast_test.dart`
- `test/features/home/`: home screen (switching mode moves nothing, actions, Tab order, semantics, layout, 320×640 at 200% text), provider, orb, info screen (including the in-place link failure); router helper `home_test_router.dart`
- `test/features/settings/`: `settings_repository_impl_test.dart`, `settings_screen_test.dart` (row order, switches, appearance, inline name editing, in-place reset, theme swatches, 320×640 at 200% text); fake in `fake_settings_repository.dart`
- `test/features/shop/`: `data/iap_service_test.dart`, `data/purchase_ledger_test.dart`, `presentation/shop_provider_test.dart`, `presentation/shop_screens_test.dart` (rows keep their rects while loading and after, outcomes on their own row, Retry, unsupported platform); fakes in `shop_fakes.dart`
- `test/routing/`: `app_router_test.dart` (every page a child of Home, no Themes page, redirects, reduced motion), `desktop_integration_wrapper_test.dart`; harness `test_app.dart`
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
- Shop behavior in debug:
  - premium themes can be selected without owning them (`kDebugMode`); release builds enforce ownership.
- Purchases are Android-only and validated on-device only (section 12.6).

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
  3. Build the page from the design layer (`AppPage` with `SettingRow`s, section 17) and navigate using named routes (`pushNamed`/`goNamed`)
- New premium theme:
  1. Add an `AppTheme` with a `productId` and an `accentRole` to `AppThemes` (and to `AppThemes.all`)
  2. Create the product with the same ID in Play Console; `kThemeProductIds` follows `AppThemes.all`. Its swatch in Settings and its row in the Shop appear on their own, and `palette_test.dart` checks its contrast.
- Changing `@riverpod`, `@freezed` or `@JsonSerializable` code: run `dart run build_runner build --delete-conflicting-outputs` and commit the regenerated files in the same change. Bump `GameRepositoryImpl.schemaVersion` when `GameState`'s JSON changes incompatibly.

## 17. Design system (`lib/core/design`)

The interface follows the app's own calm, hairline system, inspired by the owner's Hairline system (Level, Tuner) but with this game's own sizes, type and controls. Its rules:

- **Flat colour.** No shadows, elevation, gradients, cards or tinted panels; a surface is the canvas colour. Board cells keep their ownership tint (game content).
- **Hairlines.** Structure is 1 dp rules in `palette.line` between rows and the outlines of controls. No section headers.
- **One accent.** `palette.accent` marks only what is on, chosen or live (selected segment, switch on, the single primary pill); `accentStroke` is the focus ring and the selected swatch ring; `accentText` is a question or an error. Player colours appear only as game content. There is no red "danger" colour: a destructive answer is the filled primary pill.
- **Circles and pills.** Stadiums and circles only; the press wash and focus ring follow the control's shape.
- **One centred column.** Secondary pages are `AppPage` (header + a centred column ≤ `AppDimensions.column`, rows ruled by hairlines).
- **Calm motion.** Pages and themes cross-fade (`AnimatedPaletteScope` mixes every token); controls approach their value with `ApproachCurve`, never overshooting. No entrance or press-scale animation; decorative motion stays on the board. `context.motion(ms)` is zero under reduced motion.
- **Nothing shifts.** The first frame already has its data (settings and the saved game are read synchronously); controls whose text changes reserve room for their largest content instead of shrinking it (`GameSelector` lays out every option invisibly and sizes to the tallest; shop rows keep room for their widest fixed pill label; numbers use tabular figures); text still follows the system scale and wraps; async content renders its final rows at once with a text state; outcomes appear in place on the row they concern.
- **Fewest elements.** No dialogs (destructive actions ask in place: `ConfirmRow`, or the same pattern on the pause page; the pause menu is a `CanvasPageRoute` page; only the desktop menu bar's platform About dialog remains), no snackbars (outcomes appear on the row they concern), no tooltips, no spinners where words say it.
- **Access.** Every control is a `Pressable` (or built on it) with a name, role (button, switch, radio, link) and state; no tooltips. Tap targets are at least 48 dp, and pages keep working at 200% text (rows wrap, `SegmentedPill` stacks).
- **Type.** `AppType` roles on the platform font (no font download, so no reflow after first paint): Light for the one large value a page shows, Regular for everything else; captions are spaced capitals.

Pieces:

- `palette.dart`: `Palette` (`bg`, `fg`, `dim`, `line`, `accent`, `onAccent` + derived `accentText` 4.5:1 on bg and on the accent wash, `onAccentText` 4.5:1 on accent, `accentStroke` 3:1), `Palette.derive` (dim and line from fg/bg), `contrasted()` for the system high-contrast setting (text 7:1, lines 3:1), `lerp` for cross-fades. `AppTheme.palette(isDark:)` builds one per theme and mode from its `accentRole` (Default: fg, Earthy: yellow, Pastel: blue, Amoled: aqua). `test/core/design/palette_test.dart` checks every guarantee for every theme and mode.
- `scope.dart`: `PaletteScope` / `AnimatedPaletteScope`, `context.palette`, `context.feedback` (one haptic tick per activation, through `HapticFeedback`, only when the haptics setting is on), `context.motion`, `ApproachCurve`. `AppPaletteScope` (`lib/core/theme/app_palette_scope.dart`) wires it to `themeProvider`; `MainApp` and widget-test harnesses wrap their navigator in it.
- `pressable.dart`: `Pressable`, the one target primitive: press wash, keyboard focus ring, activation feedback, and one semantics node (button, switch, radio or link) named by its words. Shapes: `pill`, `circle`, `box`.
- `glyphs.dart`: thin line glyphs (`Glyph`) drawn in code so they share one stroke.
- `controls.dart`: `GlyphButton` (48 dp circle), `ToggleSwitch`, `RadioMark`, `ThemeSwatch` (a theme's canvas holding three orbs in its player colours; locked ones show a lock).
- `layout.dart`: `AppHeader`, `AppPage` (header + scrolling column), `SettingRow` (at least 64 dp: label, second line, leading, trailing, `below`), `SwitchRow`, `ConfirmRow` (asks in place: the second line becomes the question and Keep / confirm answers appear under it), `CanvasPageRoute` (a cross-fading full-screen page on the canvas colour: the pause menu), `ruled`.
- `type.dart`: `AppType` roles (`title`, `label`, `sub`, `control`, `caption` with `AppType.caps()`, `body`, `value(size)`), tabular figures for numbers.
- Restyled shared widgets in `lib/core/presentation/widgets/`: `PillButton` (primary filled accent / secondary outlined, `compact`), `GameSelector` (caption + Light value between chevrons, fixed height), `SegmentedPill` (hairline capsule with a gliding accent thumb; stacks with a radio per option when labels don't fit).
