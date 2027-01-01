# BMI Calculator

[![CI](https://github.com/ahmedfawzyjr/bmi-calculator-app/actions/workflows/ci.yml/badge.svg)](https://github.com/ahmedfawzyjr/bmi-calculator-app/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green)](LICENSE)

A body mass index calculator built with Flutter for Android, iOS and the web,
in English and Arabic.

| Input | Result | History | Settings |
|---|---|---|---|
| ![Input](docs/screenshots/input_en.webp) | ![Result](docs/screenshots/result_en.webp) | ![History](docs/screenshots/history_en.webp) | ![Settings](docs/screenshots/settings_en.webp) |
| ![Input in Arabic](docs/screenshots/input_ar.webp) | ![Result in Arabic](docs/screenshots/result_ar.webp) | ![History in Arabic](docs/screenshots/history_ar.webp) | ![Settings in Arabic](docs/screenshots/settings_ar.webp) |

## Features

- **Result**: a gauge and a range bar, advice for each category, and the change
  since your last saved measurement. Share it as a picture.
- **History**: a chart you can touch and zoom, a summary, filters by period and
  CSV export.
- **Settings**: dark, light or system theme, language, sounds, haptics and
  particle effects.
- **Arabic**: right-to-left layout, Arabic digits and month names.
- **Accessibility**: screen-reader labels, large text, keyboard control, a
  high-contrast theme and support for reduced motion.
- **Private**: everything stays on the device. The app needs no connection.

Gestures: swipe to move between the input fields, shake the phone to reset them,
pull the result down to close it, double-tap the number to copy it, and hold or
swipe a history record for more.

BMI is a rough guide, not a diagnosis. The categories apply to adults; under 20,
use charts for age and sex.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.35 or newer.
The CI uses 3.41.9. Android builds also need JDK 17.

```bash
git clone https://github.com/ahmedfawzyjr/bmi-calculator-app.git
cd bmi-calculator-app
flutter pub get
flutter run
```

## Test it

```bash
flutter analyze
flutter test
```

The tests cover the logic (including randomised property tests), every screen in
both languages, accessibility guidelines and the full path from input to history.

`test/golden_test.dart` compares the screens with reference pictures and runs on
Linux only. After an intended change to the design, update them:

```bash
flutter test --update-goldens test/golden_test.dart
```

## Release it

```bash
flutter build appbundle --release
```

Without `android/key.properties` the build is signed with the debug key, which
Google Play rejects. To sign it with your own key, create that file (git ignores
it):

```properties
storeFile=/path/to/upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

## How it is organised

```
lib/
├── core/
│   ├── data/        # Saved settings
│   ├── router/      # Screens and transitions
│   ├── services/    # Sound, haptics, sharing, shake detection
│   ├── theme/       # Colours, type scale, themes
│   ├── utils/       # Number and date formatting
│   └── widgets/     # Buttons, cards, particles, slider
├── features/
│   ├── bmi/
│   │   ├── data/          # History storage
│   │   ├── domain/        # Calculation, categories, statistics, validation
│   │   └── presentation/  # Providers, screens, widgets
│   └── splash/
├── l10n/            # Translations
├── shared/widgets/  # Dialogs and settings rows
└── main.dart
```

State is managed with Riverpod, navigation with go_router and storage with Hive
and shared_preferences. `tool/generate_assets.py` produces the sounds and
animations in `assets/`.

To change a text, edit both files in `lib/l10n/arb/` and run `flutter gen-l10n`.

## License

[MIT](LICENSE). The bundled Cairo, Inter and Outfit fonts are under the
[SIL Open Font License](assets/fonts/).
