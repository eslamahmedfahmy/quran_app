# Quran App

A Flutter app for reading the Quran with English translation, listening to a recitation, and checking prayer times for your location. Also includes a tasbih counter and a set of adhkar and duas.

| Start | Surah list | Reader | Prayer times |
| --- | --- | --- | --- |
| ![Start](docs/screenshots/start.png) | ![Surah list](docs/screenshots/surah-list.png) | ![Reader](docs/screenshots/surah-reader.png) | ![Prayer times](docs/screenshots/prayer-times.png) |

Offline behavior (the device was offline in both shots):

| Surah opened before, served from the cache | Surah never opened, error with Retry |
| --- | --- |
| ![Cached](docs/screenshots/offline-cached-surah.png) | ![Error](docs/screenshots/offline-error-retry.png) |

The offline tab (bundled text, no network needed) and the audio player (position 0:02 of 0:34):

<img src="docs/screenshots/offline-text.png" width="240"> <img src="docs/screenshots/audio-player.png" width="240">

## Features

- "Surah Offline" tab: the full Arabic text is bundled in `assets/hafs_smart_v8.json` and works with no network.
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
- Offline Arabic text (`assets/hafs_smart_v8.json`): generated from the Uthmani text of [api.quran.com](https://api.quran.com) (`/quran/verses/uthmani`), 6236 verses. It is rendered with the `me_quran` font.
- Fonts bundled in `assets/`: `me_quran` (license not checked) and `HafsSmart_08` (KFGQPC Hafs Smart; its embedded license allows free use and redistribution but not modification or sale). `HafsSmart_08` is a glyph-coded font and cannot display plain Unicode text.

## Audio

Each surah has one full recitation file streamed from the URL that api.quran.com returns (needs the network and the `INTERNET` permission).

Audio test on the web build in headless Chrome with the real Al-Fatihah file: the player showed a 0:34 duration and a moving position; Pause froze it and silenced the recorded audio; Resume continued from the same second (not from 0); a click on the slider jumped the position and the sound continued. The audio was recorded from a virtual sound device and had real level changes (mean about -20 dB, peak about -3 dB). Key frames:

![Audio test frames](docs/screenshots/audio-test-frames.png)

This does not prove behavior on a phone (see below). The player screen creates one `AudioPlayer` per opened screen, resumes after pause instead of restarting, resets when the file ends, shows a message if playback fails, and cancels its listeners on exit.

## Known gaps

- The file name `hafs_smart_v8.json` is kept from the original code, but the text inside is plain Uthmani Unicode from api.quran.com, not the original KFGQPC glyph codes. That original file was never in the repository.
- Many identifiers keep their old names (for example `Lenght`, `ad3ya`, `Quarn App` on the start screen). The related lint rules are turned off in `analysis_options.yaml`.
- Some global mutable state in `lib/shared/component/constains.dart` is still there.

## What was and was not verified

Verified:
- `flutter analyze`: no issues.
- `flutter test`: 24 tests pass: models parsed from real API samples, error mapping, cache with a fake HTTP adapter, the surah, juz and chapters cubits (including payloads the models cannot parse and a close mid-request), a widget test, and a check that the offline file has 6236 verses in the right surah order.
- `flutter build web --release` builds. The screenshots above come from that build in headless Chrome, with the live APIs and a simulated location.

Offline text: checked that every character in it exists in the `me_quran` font and that it renders in the app (screenshot above). It has not been compared word by word with a printed mushaf.

Not verified:
- The Android and iOS builds, and the app on a device or emulator. No Android SDK was available here, so the plugin set was only checked by reading each plugin's Gradle config and by comparing with another app of the same author that builds in CI. Old locked plugin versions (for example `shared_preferences_android` 2.0.15) were upgraded for this reason. The CI workflow builds a debug APK on push.
- Real GPS and the location permission dialogs.
- Audio on a phone: sound output, audio focus, interruptions (calls, headphones) and background or screen-off playback. Only the web build was tested (see the Audio section).
- The loop and stop buttons, and surahs other than Al-Fatihah, in the audio player.

## Application ID

The Android application ID and iOS bundle ID are `com.eslamfahmy.quran_app` and `com.eslamfahmy.quranApp`.

## Author

Eslam Fahmy
- GitHub: [eslamahmedfahmy](https://github.com/eslamahmedfahmy)
- LinkedIn: [eslam-ahmed-fahmy](https://www.linkedin.com/in/eslam-ahmed-fahmy-340220202)
- Email: eslam50080@yahoo.com

## License

MIT, see [LICENSE](LICENSE).
