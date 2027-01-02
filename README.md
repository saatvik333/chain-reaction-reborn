<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/logo-light.png">
  <img alt="Chain Reaction Reborn logo" src="assets/logo-dark.png" width="112" height="112">
</picture>

<h1>Chain Reaction Reborn</h1>

<p><strong>The classic atomic chain-reaction strategy game — rebuilt with the flat Hairline UI for 2–8 local players and 5 AI tiers. Offline, open source, and free of ads or paywalls.</strong></p>

[![Latest Release](https://img.shields.io/github/v/release/saatvik333/chain-reaction-reborn?style=for-the-badge)](https://github.com/saatvik333/chain-reaction-reborn/releases)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&style=for-the-badge)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-GPLv3-green?style=for-the-badge)](LICENSE)
[![Sponsor](https://img.shields.io/badge/Sponsor-GitHub-ea4aaa?style=for-the-badge&logo=github)](https://github.com/sponsors/saatvik333)

<p>
  <a href="#download">Download</a> ·
  <a href="#how-it-plays">How It Plays</a> ·
  <a href="#whats-new-in-v20">What's New in v2.0</a> ·
  <a href="#themes--customization">Themes &amp; Controls</a> ·
  <a href="#development">Build from Source</a>
</p>

</div>

---

![Chain Reaction Reborn v2.0 showing Home setup in dark mode, a 2-player light match, a 4-player dark match, and the borderless pause modal sheet](assets/images/showcase.png)

## How It Plays

Place one orb per turn on an empty cell or a cell you already own. When a cell reaches its critical mass, every orb inside it explodes into its orthogonal neighbours, capturing them and triggering cascading waves.

- **Critical mass:** Corners hold `2`, edges hold `3`, and interior cells hold `4`.
- **True wave resolution:** Every overloaded cell in a wave bursts together; its orbs fly into adjacent cells and trigger the next wave.
- **Win condition:** The match ends as soon as one player owns every orb on the board after the opening round.
- **Local multiplayer:** `2–8` human players on one device, or solo play against the computer.
- **Board sizes:** `5` grids from `6 × 4` (Extra Small) through `8 × 5` (Small), `10 × 6` (Medium), `12 × 7` (Large), to `14 × 8` (Extra Large).

### AI Tiers

The computer waits `0.3–0.7 s` before placing a move.

| Tier | Behaviour |
| --- | --- |
| **Easy** | Picks a random legal move. |
| **Medium** | Takes immediate explosions, avoids cells next to an exploding enemy cell, and reinforces its own cells. |
| **Hard** | Scores material, territory, captures, and vulnerability with one-move look-ahead; plays randomly `25%` of the time. |
| **Extreme** | Two-ply minimax (its move plus your best reply) with alpha-beta pruning. |
| **God** | Minimax with alpha-beta pruning and move ordering, searching `2` or `3` plies deep based on legal moves remaining. |

## What's New in v2.0

- **Hairline flat UI (`packages/hairline`):** Single centred column across screens, `1 dp` rules instead of cards, one interface accent, and Rubik (`300`/`400`) typography.
- **Canvas-first navigation:** Single `56 dp` top bars (`Info` / `Settings` on Home; `Pause` / live turn and orb-count pill / `Undo` on Game) remove bottom chrome to give the board more space.
- **Borderless pause sheet:** Flat modal sheet over the dimmed board that freezes the AI and any active explosion until resumed, with quick access to **Settings**, inline confirmation for **New game**, and high-contrast red **Exit game**.
- **Standard iconography & gestures:** Unified Lucide 300 (`1.5 dp` stroke) icons across top bars, headers, chevrons, and outbound links, paired with Android 14+ predictive back transitions and an aligned `24 dp` back arrow on Settings and Info.
- **Saves & Undo:** Every turn auto-saves locally (empty `0`-move boards are skipped so Home never offers a phantom resume); **Undo** steps back up to `50` moves.

## Themes & Customization

![Settings screen in dark mode, Earthy light theme with 8 free colour swatches, and Winner match summary](assets/images/customization.png)

- **Appearance:** `System` (follows the OS live, default), `Light`, or `Dark`.
- **8 free built-in themes:** `Default`, `Earthy`, `Aurum`, `Ambra`, `Rosa`, `Celeste`, `Salvia`, and `Notte`. No locked packs or in-app purchases.
- **Feel & player names:** Toggle orb spin, shake, pulse, cell highlight, and haptic feedback (shown only where supported); tap any player name in Settings to edit it inline and persist it across restarts.
- **Accessibility:** Screen-reader labels with live regions for turn changes, `48 dp` tap targets, text scaling up to `200%` on scrolling screens (`130%` on fixed instrument surfaces), visible keyboard focus rings, contrasting orb outlines, and instant transitions / explosion resolution under system reduced motion.
- **Keyboard & desktop controls:** Arrow keys move selection, `Enter`/`Space` places an orb, `Ctrl+Z` / `Cmd+Z` undoes, `P` or `Esc` opens the pause sheet (`Esc` navigates back elsewhere), `F11` toggles fullscreen, and `Ctrl+Q` quits.

## Download

Grab prebuilt binaries from the [GitHub Releases page](https://github.com/saatvik333/chain-reaction-reborn/releases).

| Platform | Artifact | Notes |
| --- | --- | --- |
| **Android** | `chain_reaction_android_arm.apk`, `_arm64.apk`, `_x64.apk` | Signed release APKs built per ABI. |
| **Linux** | `chain_reaction_linux.tar.gz` | Built on Ubuntu 22.04 (`glibc >= 2.35`). Requires `libgtk-3-0`, `libsecret-1-0`, `libjsoncpp25`, `liblzma5`, and a Secret Service provider (e.g. `gnome-keyring`). Update `Exec`/`Icon` in the bundled `.desktop` file if moved. |
| **Windows** | `chain_reaction_windows.zip` | Bundles Visual C++ runtime DLLs (`msvcp140.dll`, `vcruntime140.dll`, `vcruntime140_1.dll`). |
| **macOS** | `chain_reaction_macos.zip` | Unsigned and not notarized: right-click and choose **Open**, or run `xattr -dr com.apple.quarantine "Chain Reaction Reborn.app"`. |
| **Web** | `chain_reaction_web.zip` | Static bundle; serve the extracted directory from any web server. |
| **iOS** | Build from source | No store listing or CI build. |

All platforms share the application ID `xyz.saatvik.chain_reaction_reborn`.

## Development

### Tech Stack

Flutter + Dart · Riverpod (`flutter_riverpod`, `riverpod_annotation`) · GoRouter · Freezed + JSON Serializable · SharedPreferences · Hairline (`packages/hairline`, with `lucide_icons_flutter`) · `package_info_plus` · `window_manager`

See [architecture.md](architecture.md) for the full design and state-flow reference.

### Project Structure

```text
lib/
├── core/            # Shared constants, themes, desktop/platform services
├── features/
│   ├── game/        # Engine, wave solver, 5 AI tiers, providers, game/pause sheet/winner UI
│   ├── home/        # Lobby setup screen, animated 3×3 mark, Info screen
│   └── settings/    # Settings repository, providers, screen
├── l10n/            # ARB localization sources and generated strings
├── routing/         # Route constants, arguments, and GoRouter setup
└── main.dart        # App bootstrap and theme/provider wiring
packages/
└── hairline/        # Flat Hairline component library, tokens, palettes, and Lucide 300 glyphs
```

### Prerequisites & Setup

Requires **Flutter 3.50.4** (pinned in CI) and **Dart ^3.14.0**. On Linux, install `libgtk-3-dev libx11-dev libxi-dev` for desktop/native test dependencies.

```bash
git clone https://github.com/saatvik333/chain-reaction-reborn.git
cd chain-reaction-reborn
flutter pub get --enforce-lockfile
dart run build_runner build --delete-conflicting-outputs
```

`pubspec.lock` is committed so `--enforce-lockfile` matches CI exactly. Re-run `build_runner` only after editing `@riverpod`, `@freezed`, or `@JsonSerializable` sources.

### Run & Test

```bash
# Run locally (android, linux, macos, windows, web)
flutter run
flutter run -d linux

# Lint and test
flutter analyze --no-fatal-infos
(cd packages/hairline && flutter test)
flutter test
```

### Release Builds & Signing

```bash
flutter build apk --release --split-per-abi
flutter build linux --release
```

A release APK is signed with your keystore when all four variables are set (locally, missing values fall back to the debug key; on CI with `CI` set, incomplete signing fails the build):

| Variable | Meaning |
| --- | --- |
| `KEYSTORE_PATH` | Keystore path relative to `android/app/` (or absolute) |
| `KEYSTORE_PASSWORD` | Keystore password |
| `KEY_ALIAS` | Signing key alias |
| `KEY_PASSWORD` | Signing key password |

To publish a release:

1. Bump `version: x.y.z+build` in `pubspec.yaml` and merge to `main`.
2. Push tag `vx.y.z` matching the `pubspec.yaml` version name.
3. The `Build & Release` workflow verifies tests, builds signed Android APKs (`arm`, `arm64`, `x64` with debug symbols artifact), Linux, Windows, macOS, and Web bundles, and publishes one GitHub Release. It refuses mismatched tags or existing releases.

CI uses repository secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, and `KEY_PASSWORD` (plus optional `CODECOV_TOKEN` for coverage upload).

## Support & License

Every theme and feature is free. An optional [Buy Me a Coffee](https://buymeacoffee.com/saatvik333) link lives on the in-app **Info** screen.

Licensed under **GNU GPL v3.0**. See [LICENSE](LICENSE).
