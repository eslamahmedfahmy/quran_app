# Quran App

A Flutter app for reading the Quran with English translation, listening to a recitation, and checking prayer times for your location. Also includes a tasbih counter and a set of adhkar and duas.

| Start | Surah list | Reader | Prayer times |
| --- | --- | --- | --- |
| ![Start](docs/screenshots/start.png) | ![Surah list](docs/screenshots/surah-list.png) | ![Reader](docs/screenshots/surah-reader.png) | ![Prayer times](docs/screenshots/prayer-times.png) |

Offline behavior (the device was offline in both shots):

| Surah opened before, served from the cache | Surah never opened, error with Retry |
| --- | --- |
| ![Cached](docs/screenshots/offline-cached-surah.png) | ![Error](docs/screenshots/offline-error-retry.png) |

## Features

- Surah list and juz list from public APIs, with the Arabic text, an English translation and audio for each surah.
- Prayer times for the current location and a month calendar.
- Tasbih counter, morning and evening adhkar, sleeping and praying adhkar, ruqyah and other duas.
- Bookmark for the last read verse.
- Offline cache: every successful API response is saved on the device. When the network fails, the saved copy of the same request is used. A surah you never opened while online has no cached copy and shows an error with a Retry button.
- Loading, error and retry states for the surah list, the surah reader and prayer times, including a clear message when location is off or denied.

## Run

```
flutter pub get
flutter run
```

Requires Flutter 3.50 (Dart 3.14) or newer. Checks used in CI:

```
flutter analyze
flutter test
flutter build web --release
flutter build apk --debug
```

## Project structure

```
lib/
  model/            JSON models (chapters, surah, translation, audio, prayer times)
  screens/          home, quran (surah/juz), prayer, askar, ad3ya, sebha
  shared/           Dio helper with offline cache, location service, constants
  utills/           colors, dimensions, error mapping
  widget/           shared widgets (including ErrorRetry)
test/               models, error mapping, cache, cubit and widget tests
```

State management is `flutter_bloc` (cubits). Networking is `dio`.

## Permissions

- Android: `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`.
- iOS: location usage descriptions in `Info.plist`.

Location is used only to ask the prayer times API for your position. "While in use" permission is enough.

## Data sources and credits

- Quran text, translation and audio: [api.quran.com](https://api.quran.com) (translation: Saheeh International, resource 20).
- Juz data: [api.alquran.cloud](https://alquran.cloud/api).
- Prayer times: [api.aladhan.com](https://aladhan.com/prayer-times-api).
- Fonts: `HafsSmart_08` and `me_quran` are bundled in `assets/`. They are third-party fonts. Their licenses have not been checked in this repository, so check them before you redistribute the app.

## Known gaps

- The "Surah Offline" tab loads `assets/hafs_smart_v8.json`. That file is not in the repository, so the tab shows an error. The "Surah online" tab is the one that works.
- Many identifiers keep their old names (for example `Lenght`, `ad3ya`, `Quarn App` on the start screen). The related lint rules are turned off in `analysis_options.yaml`.
- Some global mutable state in `lib/shared/component/constains.dart` is still there.

## What was and was not verified

Verified:
- `flutter analyze`: no issues.
- `flutter test`: 17 tests pass (models parsed from real API samples, error mapping, cache with a fake HTTP adapter, surah cubit, widget).
- `flutter build web --release` builds. The screenshots above come from that build in headless Chrome, with the live APIs and a simulated location.

Not verified:
- The Android and iOS builds on a device or emulator. The CI workflow builds a debug APK on push.
- Real GPS and the location permission dialogs.
- Audio playback.

## Application ID

The Android application ID and iOS bundle ID are `com.eslamfahmy.quran_app` and `com.eslamfahmy.quranApp`.

## Author

Eslam Fahmy
- GitHub: [eslamahmedfahmy](https://github.com/eslamahmedfahmy)
- LinkedIn: [eslam-ahmed-fahmy](https://www.linkedin.com/in/eslam-ahmed-fahmy-340220202)
- Email: eslam50080@yahoo.com

## License

MIT, see [LICENSE](LICENSE).
