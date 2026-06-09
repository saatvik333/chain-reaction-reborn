# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Install dependencies
flutter pub get

# Run on a device/emulator
flutter run
flutter run -d linux

# Run all tests
flutter test

# Run a single test file
flutter test test/features/game_rules_test.dart

# Analyze for lint errors
flutter analyze

# Code generation (Freezed, Riverpod, JSON serializable)
dart run build_runner build --delete-conflicting-outputs

# Watch mode for code generation
dart run build_runner watch --delete-conflicting-outputs

# Release builds
flutter build apk --release
flutter build linux --release

# IAP validation (pass dart defines for release)
flutter build apk --release \
  --dart-define=ANDROID_PUBLISHER_API_KEY=<key> \
  --dart-define=IOS_SHARED_SECRET=<secret>
```

## Architecture

Feature-first clean architecture with `presentation -> domain <- data` dependency direction. All cross-cutting utilities live in `core/`.

```
lib/
├── core/            # Constants, theme, reusable widgets, services, errors, utils
├── features/
│   ├── game/        # Game engine, AI strategies, game state provider/screen/widgets
│   ├── home/        # Mode selection + player/grid configuration flow
│   ├── settings/    # Settings repository + screen
│   └── shop/        # IAP service, purchase ledger, palette/shop screens
├── l10n/            # ARB files (lib/l10n/arb/app_en.arb) + generated output
├── routing/         # Route constants + GoRouter setup
└── main.dart        # Bootstrap: window_manager, orientation, SharedPreferences override
```

### State management

Riverpod with code-generated providers (`@riverpod`). Key providers:
- `themeProvider` — theme + all settings toggles
- `gameProvider` (`GameNotifier`) — full game runtime state
- `homeProvider` — home screen setup flow state
- `shopProvider` (`ShopNotifier`) — IAP and theme ownership
- `sharedPreferencesProvider` — root override injected at `ProviderScope`

### Game engine flow

User tap → `GameNotifier.placeAtom(x,y)` → `PlaceAtomUseCase` (stream) → intermediate explosion states → `GameRules.nextTurn` → AI move via `AIService.compute(...)` (background isolate).

The `isProcessing` flag on `GameState` gates all input during chain/AI execution.

### AI strategies (`lib/features/game/domain/ai/strategies/`)

| Difficulty | Strategy | Approach |
|---|---|---|
| Easy | `RandomStrategy` | Uniform random valid move |
| Medium | `GreedyStrategy` | Immediate explosions + adjacency safety |
| Hard | `StrategicStrategy` | 1-ply simulation + 25% blunder factor |
| Extreme | `ExtremeStrategy` | Depth-2 minimax + alpha-beta |
| God | `GodStrategy` | Depth-3 adaptive minimax + move ordering |

All strategies run in an isolate via `compute(...)`. To add a new difficulty: add enum case in `AIDifficulty`, implement strategy, wire in `AIService`.

### Grid rendering performance

`ScopedCellWidget` selects only its own cell via `gridProvider.select((g) => g?[row][col])` to avoid full-grid rebuilds. Flying atoms are rendered as a separate overlay stack.

### Persistence

- Game state: `GameRepositoryImpl` + SharedPreferences key `active_game_state`
- Settings: `SettingsRepositoryImpl` + SharedPreferences
- Purchase ledger: `PurchaseStateManager` + `flutter_secure_storage`
- Player names: in-memory only (not persisted)

### IAP / Shop

Premium themes (`Earthy`, `Pastel`, `Amoled`) gated by `PurchaseValidationService`. In `kDebugMode`, all premium themes are auto-unlocked. The support product (`support_coffee`) falls back to an external URL if unavailable.

## Code conventions

- Analysis: `very_good_analysis` (strict). Rules `public_member_api_docs` and `lines_longer_than_80_chars` are disabled.
- Lint `prefer_int_literals` is active: use `3` not `3.0` for whole-number `double` constants.
- File naming: `snake_case`. Class naming: `PascalCase`. Member naming: `camelCase`.
- Use `dart:developer` `log()` instead of `print`.
- Avoid `!` null assertion unless guaranteed safe.
- Prefer `const` constructors everywhere possible.
- Compose small private `StatelessWidget` subclasses over helper methods for UI pieces.
- Use `TickerProviderStateMixin` (not `SingleTickerProviderStateMixin`) when a widget needs multiple `AnimationController`s.
- Private layout widgets that need theme access should extend `ConsumerWidget` or `ConsumerStatefulWidget`.
- Code generation is required for: Freezed models, Riverpod `@riverpod` providers, and `json_serializable` classes. Always run `build_runner` after modifying annotated files.

## Routing

GoRouter routes defined in `lib/routing/app_router.dart`. Route constants in `lib/routing/`. Navigate via named routes. To add a route: add constant, register `GoRoute`, navigate with `context.goNamed(...)`.

## Localization

ARB template: `lib/l10n/arb/app_en.arb`. Only English is currently shipped. Generated output: `lib/l10n/generated/`. Enabled via `flutter: generate: true` in `pubspec.yaml`.

## Testing

- Widget tests with animations: `pump(Duration)` past the animation duration before asserting on text/widgets. Transition widgets like `SlideTransition` may appear from both the page route and the widget under test — use `findsWidgets` not `findsOneWidget`.
- Screen tests require `settingsRepositoryProvider` override with a mock. See `test/screens/` for examples.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
