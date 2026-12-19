# Contributing to KebAtay

Thanks for contributing to KebAtay.

## Setup

- Install Flutter (stable) and Android tooling.
- This project currently uses Flutter `3.38.5` / Dart `3.10.4` (see `pubspec.yaml` and `.metadata`).
- Get dependencies:

```bash
mkdir _local
flutter pub get
```

## Run

```bash
flutter run
```

The game is mobile landscape-only (Android/iOS).

## Before Opening a PR

Run the same checks as CI:

```bash
dart format .
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

All checks must pass.

## Pull Requests

- Branch from `main`.
- Keep changes focused and small.
- Do not commit secrets, signing keys, or local-only files (`_local/` is ignored).
- Do not include unrelated gameplay/architecture changes.
- PRs to `main` run validation CI (format, analyze, tests). APK builds/releases are not created from PRs.

## Releases

Releases are created only when a version tag is pushed:

```bash
git tag v0.0.1
git push origin v0.0.1
```

Tag pushes trigger CI validation, Android APK build, and a GitHub Release with the APK attached.

## Notes

- Runtime assets live in `assets/images/` and `assets/audio/`.
- Keep missing-asset fallback behavior intact when changing asset loading.
