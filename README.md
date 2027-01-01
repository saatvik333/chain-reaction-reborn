<div align="center">

<img alt="Chain Reaction Reborn Logo" src="assets/logo-dark.png" width="128" height="128">

<br>

**A polished, modern reimplementation of the classic atomic strategy game.**

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&style=for-the-badge)](https://flutter.dev) [![Release](https://img.shields.io/github/v/release/saatvik333/chain-reaction-reborn?style=for-the-badge)](https://github.com/saatvik333/chain-reaction-reborn/releases) [![License](https://img.shields.io/badge/License-GPLv3-green?style=for-the-badge)](LICENSE) [![Sponsor](https://img.shields.io/badge/Sponsor-GitHub-ea4aaa?style=for-the-badge&logo=github)](https://github.com/sponsors/saatvik333)

</div>

---

## Overview

**Chain Reaction Reborn** is a cross-platform strategy game built with Flutter.

Place orbs, trigger chain reactions, capture enemy cells, and eliminate all opponents. Play locally with friends or against multi-tier AI.

![Chain Reaction Reborn Showcase](assets/images/showcase.png)

## Features

- **Classic Chain Reaction Rules**
  - Corner critical mass: 2
  - Edge critical mass: 3
  - Center critical mass: 4
  - Chain reactions resolve in true waves: every critical cell explodes at once, its orbs fly to the neighbours and capture them, and the next wave follows
  - A game ends the moment one player owns every orb on the board (never during the opening round)
- **Continue game**
  - The game in progress is saved after every turn; leaving a game keeps the save
  - Home offers **Continue game** when a save exists (it is deleted when the game ends or cannot be read)
- **Real pause**
  - The in-game menu freezes the computer player and any running explosion until you resume
  - **New game** from the menu asks for confirmation, because it discards the current game
  - Undo takes back your last move (up to 50 steps)
- **AI Difficulties**
  - **Easy**: random legal moves
  - **Medium**: takes immediate explosions, avoids cells next to an enemy cell about to explode, reinforces its own cells
  - **Hard**: one-move look-ahead that scores material, territory, captures and vulnerability; plays a random move one time in four
  - **Extreme**: two-ply minimax (its move plus your best reply) with alpha-beta cut-offs
  - **God**: strongest tier, minimax with alpha-beta pruning and move ordering, searching 2 or 3 moves deep depending on how many moves the board offers
  - The computer waits 0.3-0.7 s before moving; the same position always gives the same move
- **Local Multiplayer**
  - 2 to 8 players on one device, or one human against the computer
  - Five board sizes, from extra small (6 × 4 cells) to extra large (14 × 8 cells)
- **Responsive UI**
  - one centred column on phones, two-pane home (orb beside the controls) on tablets and desktop; settings, shop and info are single ruled columns
  - a calm, flat design: hairlines instead of cards, one accent colour, no dialogs or snackbars (questions and results appear in place), nothing shifts as data loads
- **Accessibility**
  - screen-reader labels for every control, cell and turn change
  - 48 dp tap targets, text that scales to 200%, visible keyboard focus
  - orbs carry a contrasting outline, and player colours are kept visible against the theme background
  - reduced motion: when the system asks to reduce animations, orb animation stops, chain reactions resolve without flight time and page transitions are instant
- **Keyboard controls**
  - game board: arrow keys move the selection, Enter or Space places an orb
  - `Ctrl+Z` / `Cmd+Z` undoes; `Esc` opens the pause menu
  - elsewhere `Esc` goes back
- **Customization**
  - appearance: System (default, follows the OS live), Light or Dark
  - orb spin, shake and pulse, cell highlight and haptic feedback (haptics only where the device has a vibrator) toggles
  - editable player names (press a name in Settings to edit it in place), saved across restarts
  - colour themes chosen with swatches in Settings; locked premium themes open the shop
- **Shop / Support** (Android only)
  - in-app purchases for the premium theme packs (Earthy, Pastel, Amoled) and a "buy me a coffee" tip
  - restore purchases from the store; owned themes work offline
  - if the coffee product is unavailable, the app opens the support page or copies its link
- **Desktop Integration**
  - menu bar, fullscreen toggle (`F11`), quit (`Ctrl+Q`), back (`Esc` or the mouse back button)

## Platform Support

| Platform | Distribution | Notes |
| --- | --- | --- |
| Android | APKs on the [releases page](https://github.com/saatvik333/chain-reaction-reborn/releases) (`chain_reaction_android_arm.apk`, `_arm64.apk`, `_x64.apk`) | The only platform with in-app purchases |
| Linux | `chain_reaction_linux.tar.gz` | Built on Ubuntu 22.04: needs glibc 2.35 or newer. Debian/Ubuntu runtime packages: `libgtk-3-0`, `libsecret-1-0`, `libjsoncpp25`, `liblzma5`, plus a Secret Service provider such as `gnome-keyring`. The bundle includes a `.desktop` file under `share/applications`; edit its `Exec` and `Icon` lines if you move the bundle |
| Windows | `chain_reaction_windows.zip` | The Visual C++ runtime DLLs (`msvcp140.dll`, `vcruntime140.dll`, `vcruntime140_1.dll`) are bundled; no redistributable install is needed |
| macOS | `chain_reaction_macos.zip` | Unsigned and not notarized, so Gatekeeper blocks the first launch: right-click the app and choose **Open**, or run `xattr -dr com.apple.quarantine "Chain Reaction Reborn.app"` |
| Web | `chain_reaction_web.zip` | Static files: serve the unzipped folder from a web server |
| iOS | Build from source | No store setup, no CI build and no in-app purchases |

Purchases are validated on the device only (no server-side receipt check) and only work on Android; on every other platform the shop shows that purchases are unavailable, and nothing is ever reported as owned. Android backups exclude the secure-storage purchase record, so after restoring a backup or moving to a new device open the shop and use **Restore purchases**.

All platforms use the identity `xyz.saatvik.chain_reaction_reborn` and the name "Chain Reaction Reborn".

## Tech Stack

- Flutter + Dart
- Riverpod (`flutter_riverpod`, `riverpod_annotation`)
- GoRouter
- Freezed + JSON Serializable
- SharedPreferences + Flutter Secure Storage
- In-App Purchase (`in_app_purchase`, `in_app_purchase_android`)
- Package Info (`package_info_plus`)
- Window Manager (`window_manager`)

## Architecture

The app uses a feature-first architecture with clear domain/data/presentation boundaries per feature.

Read the full technical reference here: [architecture.md](architecture.md)

## Project Structure

```text
lib/
├── core/            # Design system (core/design), shared constants, theme, reusable widgets, utilities
├── features/
│   ├── game/        # Game engine, AI, gameplay providers/screens/widgets (game, pause page, winner)
│   ├── home/        # Single-step home (mode, players or difficulty, grid size), info screen
│   ├── settings/    # Settings repository, providers, screen
│   └── shop/        # Shop providers, IAP service, purchase ledger, shop screen
├── l10n/            # Localization resources (ARB + generated)
├── routing/         # Route constants, route arguments and GoRouter setup
└── main.dart        # App bootstrap and provider container wiring
```

## Getting Started

### Prerequisites

- Flutter SDK 3.44.1 (pinned in CI); Dart SDK ^3.12.0

### Installation

```bash
git clone https://github.com/saatvik333/chain-reaction-reborn.git
cd chain-reaction-reborn
flutter pub get --enforce-lockfile
dart run build_runner build --delete-conflicting-outputs
```

`pubspec.lock` is committed, so `--enforce-lockfile` installs exactly the versions CI uses. Run `build_runner` after editing any `@riverpod`, `@freezed` or `@JsonSerializable` code; the generated files are committed. Localization is generated by `flutter pub get`.

### Run

```bash
# Android / iOS / Desktop
flutter run

# Example desktop target
flutter run -d linux
```

### Test

```bash
flutter analyze --no-fatal-infos
flutter test
```

## Release Build

```bash
# Android APKs, one per ABI
flutter build apk --release --split-per-abi

# Linux
flutter build linux --release
```

### Android signing

A release APK is signed with your keystore only when all four environment variables are set:

| Variable | Meaning |
| --- | --- |
| `KEYSTORE_PATH` | Keystore file, relative to `android/app/` (or absolute) |
| `KEYSTORE_PASSWORD` | Keystore password |
| `KEY_ALIAS` | Signing key alias |
| `KEY_PASSWORD` | Signing key password |

If any is missing, a local release build is signed with the debug key (fine for trying it out; not installable over a real release). On CI (`CI` set) a Gradle release build with incomplete signing fails instead, so an unsigned release can never be published.

### Release process

1. Set `version: x.y.z+build` in `pubspec.yaml` and merge it.
2. Push the tag `vx.y.z`. The tag must equal the pubspec version name; the workflow refuses a mismatch.
3. The `Build & Release` workflow runs analyze and tests, builds Android (arm, arm64, x64; obfuscated, with debug symbols as the `chain_reaction_android_symbols` artifact), Linux, Windows, macOS and Web, and publishes one GitHub release.

A tag is released once. The workflow refuses a tag whose release already exists, so never move a tag: bump the version and tag again. The Android jobs need the repository secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD`. `CODECOV_TOKEN` is optional: the `Android Build & Test` workflow (pushes and pull requests to `main` and `develop`) uses it to upload coverage.

## Notes

- In debug mode, premium themes can be selected without owning them for development/testing. Purchases still go through the store, and release builds keep a theme only if it is owned.
- Purchases are validated on-device only (no server-side receipt check), and a refunded purchase is not revoked, so entitlements can be forged on a rooted device.

## License

Licensed under **GNU GPL v3.0**. See [LICENSE](LICENSE).
