# Doctor Finder

A Flutter application for finding and connecting with doctors.

https://find-the-doc.web.app/

## Prerequisites

- Flutter SDK (managed via FVM in this project)
- Dart (comes with Flutter)
- Xcode (macOS) / Android Studio (Windows/Linux) for device emulators
- Node.js (only needed for Firebase Hosting deploys)

## Flutter Version Management (FVM)

This project pins the Flutter SDK version using FVM. Install FVM once, then always use `fvm flutter` instead of `flutter`.

Install FVM:

```bash
dart pub global activate fvm
```

Set up the project Flutter version:

```bash
fvm install
fvm use
```

## Install Dependencies

```bash
fvm flutter pub get
```

## Run the App

```bash
fvm flutter run
```

Run on web:

```bash
fvm flutter run -d chrome
```

## Build

```bash
fvm flutter build apk
fvm flutter build ios
fvm flutter build web
```

## Deploy Web to Firebase Hosting

1) Install Firebase CLI:

```bash
npm install -g firebase-tools
firebase login
```

2) Build and deploy:

```bash
fvm flutter build web
firebase deploy
```

## IDE Setup (VSCode)

Install the Flutter and Dart extensions, then run:

```bash
fvm flutter doctor
```

## Troubleshooting

- `fvm flutter doctor` to check environment health
- `fvm flutter clean` then `fvm flutter pub get`

## Resources

- Flutter docs: https://flutter.dev/docs
- FVM docs: https://fvm.app
