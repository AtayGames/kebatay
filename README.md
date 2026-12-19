# KebAtay

Moroccan mint-tea pouring 2D arcade game built with Flutter + Flame (mobile landscape, Android/iOS).

## Run
```bash
flutter pub get
flutter run
```

## Project
- `lib/` game code (Flame components/systems + Flutter screens)
- `assets/` runtime images/audio
- `test/` widget/unit tests

## CI/CD (GitHub Actions)

Workflows:
- `.github/workflows/ci.yml` (validation + dev APK artifact)
- `.github/workflows/release.yml` (tagged releases)

### What the pipeline validates
- Triggers on pushes/PRs to `main` only when relevant files change (`lib/`, `test/`, `android/`, `ios/`, `assets/`, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `.metadata`, workflow files).
- Doc-only changes (e.g. README) do not trigger CI.
- Checks out the repo and installs Java 17 + Flutter `3.38.5` (stable, matching this project).
- Runs `flutter pub get`.
- Verifies Dart formatting (`dart format --output=none --set-exit-if-changed .`).
- Runs static analysis (`flutter analyze`).
- Runs automated tests (`flutter test`).

The pipeline fails if formatting, analysis, or tests fail.

### Builds & artifacts
- Pull requests to `main`: validation only (no APK build, no release).
- Pushes to `main` (relevant files only): validation + Android release APK build; APK uploaded as a GitHub Actions artifact (30-day retention).
- Development APKs are signed with the default Flutter debug signing config (for development only, not production).

Download APK artifacts from the GitHub Actions run page (Actions tab > workflow run > Artifacts).

### GitHub Releases
- Pushing a tag matching `v*` triggers the release workflow (validation, APK build, GitHub Release).
- The APK is attached to the release as `KebAtay-<tag>.apk` (example: `KebAtay-v0.0.1.apk`).
- Release notes are generated from GitHub history.
- Tags starting with `v0.` are marked as pre-releases.
- Ordinary commits do **not** create tags or releases.

Publish a new version:
```bash
git tag v0.0.1
git push origin v0.0.1
```

### Versioning (SemVer)
- `0.0.x`: early development / bug fixes
- `0.x.0`: new features / gameplay milestones
- `1.0.0`: first stable release

### Production Android signing (future)
Current release builds use debug signing for development convenience. For production:
1. Create an Android keystore and store it securely (never commit it).
2. Add GitHub Actions secrets (keystore base64/passwords/key alias).
3. Add a release signing config in `android/app/build.gradle.kts` that reads from environment/keystore properties.
4. Update the release workflow to decode the keystore and provide signing credentials only on tag builds.

## Notes
- Landscape-only.
- Missing art/audio falls back safely at runtime.
