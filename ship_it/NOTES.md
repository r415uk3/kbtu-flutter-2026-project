# Practice 14 notes: Ship It

A release is a release when all fourteen boxes are ticked, not when the build
command succeeds.

## Level 1: Identity and version

- `applicationId = "kz.yergali.users"`, `namespace` the same. `MainActivity.kt`
  moved to `kotlin/kz/yergali/users/`.
- `minSdk`, `targetSdk`, `versionCode`, `versionName` are all `flutter.*`:
  the Flutter Gradle plugin reads them from pubspec.
- `pubspec.yaml`: `name: users`, a description that says what the app is,
  `version: 1.0.1+2` (was `1.0.0+1`).

**The two halves of `1.0.1+2`**

| Half | It is | Who reads it | When it changes |
|---|---|---|---|
| `1.0.1` | build name → `versionName` | people (store page, About) | when I decide the app changed |
| `2` | build number → `versionCode` | the store | **on every upload**, always up |

The store does not care about `1.0.1`. It refuses an upload whose build number
it has already seen.

**About screen** (`lib/features/about/about_screen.dart`, opened from
Settings): `Version 1.0.1 (2)`, the build mode, `Env.name`, `Env.host`, and a
Licences tile that calls `showLicensePage`.

Broken on purpose: `versionCode = 1` typed into `build.gradle.kts`, pubspec
bumped to `1.0.1+3`, release built:

```
$ aapt2 dump badging build/app/outputs/flutter-apk/app-release.apk | grep ^package
package: name='kz.yergali.users' versionCode='1' versionName='1.0.1'
```

Pubspec said 3, the APK says 1, and `package_info_plus` reads the APK. The
store would reject this upload. `flutter.versionCode` put back, pubspec back
to `+2`, rebuilt: `versionCode='2'`.

## Level 2: A key you never commit

- `.gitignore`: `*.jks`, `*.keystore`, `android/key.properties`,
  `env/*.local.json`.
- The key: `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA
  -keysize 2048 -validity 10000 -alias upload`. It lives in my home folder,
  outside the repository.
- **Backup:** a copy of `upload-keystore.jks` is in my Google Drive, not only
  on this laptop. The password is not stored next to it.
- `android/key.properties` has `storePassword`, `keyPassword`,
  `keyAlias=upload` and the absolute `storeFile`.
- `build.gradle.kts` loads it into `keystoreProperties`, creates
  `signingConfigs.release` from it and the release build type uses
  `signingConfigs.getByName("release")` with `isMinifyEnabled = true`.

```
$ git status --short
(neither key.properties nor a .jks is listed)

$ git check-ignore android/key.properties
android/key.properties
```

**Who signed the APK**

```
$ keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk
Not a signed jar file
```

`minSdk` is 24, so the build only uses APK Signature Scheme v2, and keytool
only understands the old v1 (JAR) signature. `apksigner` reads v2:

```
$ apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
Signer #1 certificate DN: CN=yergali07, OU=Mobile Development, O=KBTU, L=Almaty, C=KZ
Signer #1 certificate SHA-256 digest: 686f445c92d9cb0f5767d3c0187d82fb11f19e9f785f8925f4572b949e5bd296

$ keytool -list -v -keystore ~/upload-keystore.jks
Alias name: upload
Owner: CN=yergali07, OU=Mobile Development, O=KBTU, L=Almaty, C=KZ
SHA256: 68:6F:44:5C:92:D9:CB:0F:...:9E:5B:D2:96
```

The same fingerprint, my organisation, not "Android Debug".

**If I had committed the key and the applicationId.** A classmate could build
any APK with `applicationId = "kz.yergali.users"`, sign it with my key, and
Android would accept it as an update of my app: it installs over the real one
and reads its private data (the saved token). With my store account it could
be uploaded as the next version.

**What Play App Signing changes.** Google keeps the real app signing key and
my key becomes only an upload key. If the upload key is lost or stolen, Google
can replace it and the app can still be updated. Without it a lost key means
no updates ever, and a stolen key cannot be taken back.

**Scrubbing a file from history**

```
git filter-repo --invert-paths --path android/key.properties
git push --force --all
```

And a new key anyway: a pushed secret has to be treated as copied.

## Level 3: One codebase, three environments

- `lib/core/env.dart` is the only file with `fromEnvironment`:

```
$ grep -rn fromEnvironment lib/
lib/core/env.dart:3:  static const host = String.fromEnvironment(
lib/core/env.dart:7:  static const useFakes = bool.fromEnvironment('USE_FAKES');
lib/core/env.dart:8:  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
```

- `main.dart`: `Env.useFakes ? FakeUserRepository() : HttpUserRepository(ApiClient(store: store, host: host), UsersCache())`.
  The commented line from Practice 13 is gone.
- `env/local.json` and `env/prod.json`. The four commands are in README.md.

**The developer switch.** In Settings, only `if (kDebugMode)`: a
"Developer: API host" tile opens a dialog with a few hosts. The choice is
saved in `shared_preferences` (`devHost`) and `main()` reads it on the next
start, also only `if (kDebugMode)`.

- *Why not `fromEnvironment`:* it is a compile-time constant. The value is
  written into the binary when it is built, so a tester cannot change it in a
  running app. A choice made at runtime has to be stored at runtime.
- *Why never in a release:* anyone could point the app at their own server and
  the app would send it the auth token. `kDebugMode` is a constant `false` in
  a release, so the tile and the code that reads `devHost` are removed from
  the build.

If a release is built without `--dart-define-from-file=env/prod.json` it gets
the defaults: About says `local`. With a default host like `10.0.2.2:8080`
the phone would show the Offline view, and About would say why in one line.

**The two runs** (debug, on the iOS Simulator, so without airplane mode):

| Run | Users | About |
|---|---|---|
| `--dart-define=USE_FAKES=true` | 2 users, Leanne Graham and Ervin Howell | `1.0.1 (2)` · debug · local · `jsonplaceholder.typicode.com` |
| `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid` | "No connection" and Retry | `1.0.1 (2)` · debug · staging · `example.invalid` |

The real API has 10 users, so 2 means the fake repository was used. In both
runs Settings shows the "Developer: API host" tile, because they are debug
builds.

## Level 4: An icon, a splash and a name

- `assets/icon/icon.png` (1024×1024, no alpha) and
  `assets/icon/icon_foreground.png` for the adaptive icon;
  `assets/splash/splash.png` and `assets/splash/splash_android12.png`
  (1152×1152, the drawing inside the middle 768 circle).
- `flutter_launcher_icons` and `flutter_native_splash` blocks in pubspec, then
  `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`.
  The generated files in `android/app/src/main/res/` and `ios/Runner/` are
  committed.
- Name: `android:label="Users"`, `CFBundleDisplayName` = `Users`.
- INTERNET is in `android/app/src/main/AndroidManifest.xml`:

```
$ aapt2 dump badging app-arm64-v8a-release.apk | grep -e label: -e INTERNET
uses-permission: name='android.permission.INTERNET'
application-label:'Users'
```

The debug manifest adds INTERNET by itself, the release build does not.
Without that line a release has no network at all: the Offline view,
instantly and forever.

## Level 5: The release

```
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols --dart-define-from-file=env/prod.json

✓ Built build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk (15.3MB)
✓ Built build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (18.2MB)
✓ Built build/app/outputs/flutter-apk/app-x86_64-release.apk (19.7MB)
```

| Build | Size |
|---|---|
| `flutter build apk --debug` | 163.1 MB |
| `app-arm64-v8a-release.apk` | 18.2 MB |
| `app-release.aab` | 52.6 MB (cannot be installed, it is for the store) |

**Archive.** `releases/1.0.1+2/app-arm64-v8a-release.apk` and
`releases/1.0.1+2/symbols/` together. `releases/` is gitignored: the symbols
belong to exactly this build and binaries do not belong in git. The APK goes
to the GitHub Release.

**A crash log without the symbols** has no file names, only addresses:

```
#00 abs 0000007b4e2f1a3c virt 00000000001f1a3c _kDartIsolateSnapshotInstructions+0x1a2b3c
```

**With them:**

```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

**Something I noticed:** with `--split-per-abi` Flutter adds 1000 × the ABI
number to the version code, so each APK has its own. The arm64 APK is
`versionCode='2002'` and About shows `1.0.1 (2002)`; the fat APK and the
`.aab` are `2`. (The comment above `versionCode` in `build.gradle.kts` says
the same.)

**On the phone** (the arm64 release APK, Wi-Fi off, mobile data on):

| Check | Result |
|---|---|
| First launch, sign in | 10 users over 4G |
| Cold start | my splash, then the app, no white Flutter screen |
| Airplane-mode launch | the saved list with "Saved data · no connection" |
| Retry with the network back | the banner goes away |
| Take photo, permission denied | no crash, "We need the camera to take your profile photo" |
| Rotation | the list rebuilds in landscape |
| Settings | no "Developer: API host" tile in release |
| About | `1.0.1 (2002)` · release · prod · `jsonplaceholder.typicode.com` |

`screenshot_about_release.png` is the About screen from the phone.

**GitHub Release:** `v1.0.1`, titled "Users 1.0.1+2", with
`app-arm64-v8a-release.apk` attached. `screenshot_release_page.png` is the
release page.
