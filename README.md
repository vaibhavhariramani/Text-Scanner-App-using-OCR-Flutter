# Text Scanner

Take a photo or pick one, and copy the text out of it. Everything runs on the phone.

## Features

- Scan with the camera or from the gallery
- Reads Latin-script text, and Hindi (Devanagari)
- Edit, copy and share the result
- Searchable history, stored only on the phone
- No account, no ads, no internet permission

## Screenshots

<img src="docs/screenshots/scan-result.png" width="220" alt="Recognised text"> <img src="docs/screenshots/history.png" width="220" alt="Scan history"> <img src="docs/screenshots/about.png" width="220" alt="About and privacy">

## Built with

Flutter 3.47, Dart 3. Android 7.0 (API 24) or newer, targeting Android 16 (API 36).

## Run it

```sh
flutter pub get
flutter run
```

Run the checks with `flutter analyze` and `flutter test`.

## Release build

Create `android/key.properties` (it is git-ignored) with `storeFile`, `storePassword`, `keyAlias` and `keyPassword` for your upload key, then run:

```sh
flutter build appbundle --release
```

## How it works

Text recognition uses Google ML Kit with its models bundled in the app, so it works offline. The earlier version of this project (cloud OCR and image classification experiments) is in the git history.

## Privacy

See [PRIVACY.md](PRIVACY.md).

## Author

Made by Vaibhav Hariramani and Kshitij Murabatte. [Portfolio](https://vaibhavhariramani.github.io/) · [LinkedIn](https://www.linkedin.com/in/vaibhav-hariramani-087488186/) · [GitHub](https://github.com/vaibhavhariramani)
