# Users

A Flutter app that lists users from a REST API, caches them for offline use, lets you add a user and set a profile photo.

Try it on your phone: download `app-arm64-v8a-release.apk` from the latest GitHub Release.

## How to run

```bash
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

- `flutter run` - defaults: ENV=local, host jsonplaceholder.typicode.com
- `USE_FAKES=true` - FakeUserRepository, no network at all
- `env/local.json` - local environment
- `env/prod.json` - production release build

Full release build:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Pre-release checklist (1.0.1+2)

- [ ] applicationId is final and mine - `kz.anel.users`
- [ ] version bumped - `pubspec.yaml 1.0.1+2`
- [ ] versionCode / versionName from pubspec - `flutter.versionCode`
- [ ] signed with my upload key - `keytool -printcert` (NOTES.md)
- [ ] key backed up, never committed - `git log --all --diff-filter=A` grep empty
- [ ] production environment baked in - `env/prod.json`, About shows prod
- [ ] INTERNET permission in main manifest - `AndroidManifest.xml`
- [ ] app icon (adaptive) - `flutter_launcher_icons`
- [ ] splash, Android 12 included - `flutter_native_splash`
- [ ] app name - "Users"
- [ ] obfuscated, symbols archived - `releases/1.0.1+2/symbols`
- [ ] developer settings hidden in release - `kDebugMode`
- [ ] installed from file on a real phone over mobile data - `screenshot_about_release.png`
- [ ] analyze / format / test / layers clean - see below

GitHub Release: `screenshot_release_page.png`

## Quality checklist

```
$ flutter analyze
Analyzing users_api...
No issues found! (ran in 1.3s)

$ dart format .
Formatted 33 files (0 changed) in 0.06 seconds.

$ flutter test
00:00 +10: All tests passed!

$ ./tool/check_layers.sh
(no output)
```
