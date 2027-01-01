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

## Continuous integration

GitHub Actions runs **Flutter CI** on pull requests and pushes to `main` or
`develop`. You can also start it from the Actions tab. The job runs the test
suite, including a check that the app reaches doctor search, then launches
the release build in headless Chrome and exits. It does not deploy to Firebase.

To run the same checks locally with Chrome installed, use

```bash
fvm flutter pub get
fvm flutter test --no-pub
fvm flutter run -d chrome --release --web-run-headless --no-resident --no-pub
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
