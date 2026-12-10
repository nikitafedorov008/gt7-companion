# GT7 Companion

A Flutter companion app for **Gran Turismo 7** on PlayStation 4 and PlayStation 5. It combines live telemetry, a GT7-inspired HUD and Data Logger, car catalogues, dealerships, player statistics and Gran Turismo news.

![GT7 Companion on macOS](docs/images/macos_screenshot.png)

This is an independent community project, not an official Sony Interactive Entertainment or Polyphony Digital application.

## Features

- **Live telemetry:** speed, RPM, gears, throttle/brake inputs, lap times, temperatures, tyre data, steering and vehicle motion, where available in the selected packet format.
- **HUD and Data Logger:** GT7-inspired instruments, switchable MFD pages, completed-lap history, live graphs and a separate view of all available telemetry values.
- **Track maps:** automatic circuit matching against community course data, player position and consistent north-up orientation. Until a circuit is recognised, the map displays the recorded path.
- **Connection in the toolbar:** detected car name, image and specifications; console discovery, reconnection and manual IP entry. Automatic connection can be disabled in settings.
- **Used Cars and Legend Cars:** current listings, prices, availability, car details and locally saved favourites. Bundled card artwork includes fallbacks for missing dealer photos.
- **Brand Central:** regions, manufacturers, a searchable car catalogue, specifications, descriptions and photo galleries.
- **GT Auto workshop:** vehicle specifications, documented engine swaps, parts/upgrades and a local build plan. It does not modify cars in the game.
- **My Page:** PSN sign-in, profile artwork, collector level, licence, DR/SR, daily marathon, monthly workout history and player statistics. Secondary statistics are expandable; DG-Edge race results have their own section.
- **Daily races and news:** race information from community sources and news from the official Gran Turismo website, readable inside the app with images, galleries, tables and tap-to-play supported video. All news opens a paginated archive of older publications.
- **Beyond the Apex:** the driving and automotive guide, available through the GT menu.
- **Settings:** system/Russian/English localisation, sound and menu music, and connection preferences. Music fades out on telemetry screens and returns when leaving them.

## Platforms and requirements

The project contains Flutter targets for **Android, iOS, macOS, Windows and Linux**. Recent interactive development and layout checks have focused on macOS and the iOS simulator; platform folders alone do not guarantee that every integration works on every platform. Live UDP telemetry requires a native app, not a browser build.

For development:

- [FVM](https://fvm.app/) and the Flutter version pinned in [`.fvmrc`](.fvmrc), currently **3.47.5**.
- The native build tools for your target: Xcode for macOS/iOS, Android tooling for Android, or the corresponding Windows/Linux Flutter toolchain.
- A PS4/PS5 running GT7 on the same local network for live telemetry. The built-in demo works without a console.

## Getting started

```sh
git clone https://github.com/nikitafedorov008/gt7-companion.git
cd gt7-companion
fvm install
.fvm/flutter_sdk/bin/flutter pub get
.fvm/flutter_sdk/bin/flutter devices
.fvm/flutter_sdk/bin/flutter run -d macos
```

Replace `macos` with a device ID from `flutter devices`. Boot a simulator/emulator before selecting it. The normal entrypoint is [`lib/main.dart`](lib/main.dart).

Use the pinned SDK for commands throughout the project; running another Flutter version can rewrite `pubspec.lock`.

### Demo and UI inspection

Run the built-in telemetry feed without a PlayStation:

```sh
.fvm/flutter_sdk/bin/flutter run -d macos --dart-define=GT7_DEMO=true
```

Useful demo switches:

| Switch | Purpose |
| --- | --- |
| `GT7_VIEW=hud` / `GT7_VIEW=data` | Initial telemetry view; HUD is the default |
| `GT7_MFD=5` | Initial MFD page index |
| `GT7_MAP=north` / `GT7_MAP=heading` | Initial map orientation |

For Marionette-assisted inspection, use the development entrypoint, which also starts demo telemetry:

```sh
.fvm/flutter_sdk/bin/flutter run -d macos -t lib/main_demo.dart
```

[`lib/main_demo.dart`](lib/main_demo.dart) registers the Marionette debug binding. Use `lib/main.dart` for ordinary release builds. The project [`.mcp.json`](.mcp.json) declares Dart MCP via `dart mcp-server`; ensure that command resolves to the project's pinned SDK when configuring agent tooling. MCP tools are optional for running the app normally.

## Connecting to GT7

1. Start GT7 on the console and enter a driving session.
2. Put the console and the device running Companion on the same local network.
3. Open the car/connection area in the toolbar. Try automatic discovery, or enter the console's local IPv4 address manually.
4. Open the HUD or Data Logger once telemetry packets arrive. The car is identified when its ID exists in the catalogue.

**Packet C is the default.** The connection settings also expose A, B and `~` for compatibility and diagnostics. These select the requested packet format; they are not independent simultaneous telemetry sources. Some values are absent in older formats.

| Network function | UDP port |
| --- | --- |
| Receive telemetry on the Companion device | `33740` |
| Send heartbeat to the PlayStation | `33739` |
| Console discovery | `987`, `9302` |

The app sends heartbeat requests and decrypts GT7 packets using Salsa20. There is no separate telemetry-enable setting required by this app.

If no data arrives:

- Check the console IP, local-network permission and firewall rules for the ports above.
- Avoid guest Wi-Fi/client isolation that prevents devices from communicating.
- Stop another telemetry app if it already occupies the local receive port.
- Try manual IP entry when discovery is unavailable. In the current implementation, iOS does not send broadcast discovery requests.
- Enter a driving session; discovering a console does not by itself mean GT7 is transmitting telemetry.

## Accounts, data and offline behaviour

Telemetry does **not** require PSN sign-in. Account statistics require signing in through the app's PlayStation/Gran Turismo login flow. Sessions are separate from an external browser or another device and may need to be renewed.

My Page uses the available official GT7 web endpoints. Profile image URLs are derived from photo IDs using the same public asset naming scheme as the official website. Historical workout requests are kept separate from today's toolbar statistics. Some menu destinations open the official website rather than a local implementation.

Car cards and track photos, logos and layouts are bundled for local display. This does **not** make live listings, race results, news, account data or car galleries fully offline. Local artwork can be used without a network connection; fresh remote data still depends on its source. Personal profile photos are not bundled with the app. Opened news articles are cached for the current session (up to 10); article images and video still need a connection.

Sources used by the app include the official Gran Turismo website/catalogue, GT7 Info, GTDB, DG-Edge, GTSh Rank and community course-map data. External services and undocumented web endpoints can change independently of this project.

### Maintaining local artwork and catalogues

The scripts in [`tools/`](tools/) maintain the checked-in assets and indexes. Inspect each script's options with `--help` before downloading or refreshing datasets. Gallery and profile photos are excluded from the card/track artwork bundles.

```sh
# Verify existing artwork without network access.
python3 tools/update_card_images.py --verify-only
python3 tools/update_track_images.py --verify-only

# Download missing artwork; --check-remote checks for source updates.
python3 tools/update_card_images.py
python3 tools/update_track_images.py
```

[`tools/fetch_gt7_cars.py`](tools/fetch_gt7_cars.py) updates the official car catalogue; [`tools/fetch_gt7_tracks.py`](tools/fetch_gt7_tracks.py) maintains course metadata. Dataset updates can change generated indexes and many assets: review their diff before committing.

## Development

```sh
.fvm/flutter_sdk/bin/flutter test
.fvm/flutter_sdk/bin/flutter analyze

# Regenerate localisation after changing the ARB files.
.fvm/flutter_sdk/bin/flutter gen-l10n

# Regenerate routing/Freezed code when their declarations change.
.fvm/flutter_sdk/bin/dart run build_runner build
```

Tests cover protocol/data parsing, repositories, account and connection state, responsive layouts and UI interactions. Passing tests does not replace checking the running app on the target device.

### Code structure

| Path | Responsibility |
| --- | --- |
| `lib/services/` | External sources, HTTP/UDP, parsing and connection lifecycle |
| `lib/models/` | Source-specific and domain data models |
| `lib/repositories/` | Source composition, caching and observable application state |
| `lib/widgets/` | Feature widgets and their screens: dealerships, GT Auto, profile, telemetry, settings |
| `lib/pages/` | Thin composition pages, home, login and other shared flows |
| `lib/dependency_injection/app_scope.dart` | Central dependency registration |
| `lib/router/` | `auto_route` navigation |
| `lib/l10n/` | English/Russian ARB files and generated localisation |
| `assets/` | Local artwork, car/track data, interface sounds and music |
| `test/` | Unit and widget tests |
| `.grace/` | Product/technical context, module graph, verification and change records |

Application state primarily uses `ChangeNotifier` and `Provider`. The existing profile race-results and throttle/brake graph features use BLoC. Keep network/protocol logic outside widgets.

See [code conventions](docs/CODE_STYLE.md), [design notes](DESIGN.md) and [repository agent instructions](AGENTS.md) before contributing. Changes to source behaviour follow the project's GRACE workflow; active work is under `.grace/changes/active/`.

## Attribution and licensing

A project-wide software licence has not yet been declared. Third-party media and datasets retain their respective rights and licence terms; their presence here does not grant a blanket licence to redistribute them.

- [Menu music sources and CC BY attribution](assets/music/SOURCES.md)
- [Interface sound sources](assets/sfx/SOURCES.md)
- [Course-map MIT licence](assets/tracks/course_map_LICENSE-MIT) and [CC0 notice](assets/tracks/course_map_LICENSE-CC0)

Gran Turismo, PlayStation, manufacturer names, logos and related imagery belong to their respective owners.
