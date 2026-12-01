# Users

Practice 14: Ship It. The users app from Practices 11–13, made installable:
its own application id and version, a release signed with an upload key,
environments chosen at build time, an icon, a splash and an About screen.

See NOTES.md for each level.

Try it on your phone: [Users 1.0.1+2](https://github.com/r415uk3/kbtu-flutter-2026-project/releases/tag/v1.0.1), download `app-arm64-v8a-release.apk`.

## Four ways to run

```
flutter run                                              # defaults: local, the public host
flutter run --dart-define=USE_FAKES=true                 # two fake users, no network
flutter run --dart-define-from-file=env/local.json       # values from a file
flutter build apk --release --dart-define-from-file=env/prod.json
```

The full release build:

```
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

A release build needs `android/key.properties` and the keystore it points to.
Both are gitignored, so a fresh clone can only build debug.

## Pre-release checklist

- [x] 1. `applicationId` is mine, not `com.example` — `kz.yergali.users` (build.gradle.kts)
- [x] 2. `minSdk` / `targetSdk` / `versionCode` / `versionName` come from `flutter.*` — build.gradle.kts
- [x] 3. Version bumped, build number went up — `version: 1.0.1+2` (pubspec.yaml)
- [x] 4. Keys are ignored and were never committed — `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [x] 5. Release is signed with my upload key, not the debug key — `apksigner verify --print-certs` (output in NOTES.md)
- [x] 6. The keystore is backed up somewhere that is not this laptop — Google Drive (NOTES.md)
- [x] 7. Host and environment are set at build time — `env/prod.json`, `grep -rn fromEnvironment lib/` prints only `env.dart`
- [x] 8. Developer switches are behind `kDebugMode` — settings_screen.dart, main.dart
- [x] 9. My icon, adaptive on Android — `mipmap-anydpi-v26/ic_launcher.xml`
- [x] 10. My splash, Android 12 included — `values-v31/styles.xml`
- [x] 11. Display name is "Users" — `android:label`, `CFBundleDisplayName`
- [x] 12. INTERNET is in the main manifest — `aapt2 dump badging` shows `android.permission.INTERNET`
- [x] 13. Built with `--obfuscate --split-debug-info`, symbols archived with the APK — `releases/1.0.1+2/`
- [x] 14. Installed from the file on a real phone over mobile data, and published as a GitHub Release — `screenshot_about_release.png`, `screenshot_release_page.png`

## Quality checklist

```
$ flutter analyze
Analyzing ship_it...
No issues found!

$ dart format .
Formatted 33 files (0 changed).

$ flutter test
00:03 +11: All tests passed!

$ ./tool/check_layers.sh
(no output)
```
