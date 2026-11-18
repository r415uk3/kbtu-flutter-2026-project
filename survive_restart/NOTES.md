# Practice 12 notes: Survive a Restart

Three places to keep things:

- **shared_preferences** for settings (dark mode, city filter, avatar path)
- **flutter_secure_storage** for anything that lets someone be you (the token)
- **a file in Documents** for data (`users.json`, `avatar.jpg`). Temporary is temporary.

## Level 1: Read a package page in two minutes

Order: publisher → last release → platforms → pub points → issues vs commits →
dependencies → licence. (Checked on pub.dev on 18 Nov 2026.)

1. **shared_preferences**: verified publisher flutter.dev (the Flutter team),
   released October 2026 (2.5.6), all six platforms, 160/160 points, issues are
   in the big flutter/flutter tracker but flutter/packages gets commits every
   day, depends only on its own platform implementations, BSD-3.
2. **flutter_secure_storage**: verified publisher steenbakker.dev (one
   maintainer, Julian Steenbakker), released September 2026 (11.2.0), all six
   platforms, 160/160 points, about 24 open issues and commits this week, depends
   on its own platform packages plus `meta`, BSD-3.
3. **path_provider**: verified publisher flutter.dev, released June 2026
   (2.1.6), Android/iOS/Windows/Linux/macOS (no web: there is no file system),
   160/160 points, flutter/packages is very active, depends only on its own
   platform implementations, BSD-3.
4. **image_picker**: verified publisher flutter.dev, released October 2026
   (1.2.4), all six platforms, 160/160 points, flutter/packages is very active,
   depends only on its own platform implementations, Apache-2.0 + BSD-3.
5. **permission_handler**: verified publisher baseflow.com (a company),
   released September 2026 (13.0.2), Android/iOS/Windows/web (no macOS/Linux),
   160/160 points, many open issues (~157) but commits this month, depends on its
   own platform packages plus `meta`, MIT.
6. **url_launcher**: verified publisher flutter.dev, released October 2026
   (6.3.3), all six platforms, 160/160 points, flutter/packages is very active,
   depends only on its own platform implementations, BSD-3.

### flutter pub add

One command:

```
flutter pub add shared_preferences flutter_secure_storage path_provider image_picker permission_handler url_launcher
```

The carets it wrote into `pubspec.yaml`:

```yaml
shared_preferences: ^2.5.6
flutter_secure_storage: ^11.2.0
path_provider: ^2.1.6
image_picker: ^1.2.4
permission_handler: ^13.0.2
url_launcher: ^6.3.3
```

In `pubspec.lock`, `http` (constraint `^1.6.0`) is resolved to exactly
**1.6.0**.

### What the caret accepts

`^1.2.0` means `>=1.2.0 <2.0.0`.

- accepts: 1.2.0, 1.2.1, 1.3.0, 1.6.0 (same major, the same or newer)
- refuses: 1.1.9 (too old) and 2.0.0 (a new major can break the API)

So the caret means "any compatible version". Without the caret (`http: 1.2.0`)
only exactly 1.2.0 is allowed.

### Why pubspec.lock is committed for an app

The lock file stores the exact version of every package (also the transitive
ones). If it is in git, my laptop, my teammate's laptop and the CI build all use
the same code, so "it works on my machine" means it works everywhere. Pub only
changes it when I run `flutter pub upgrade` or edit `pubspec.yaml`. (A library
package does not commit it, because the app that uses the library decides the
versions.)

### flutter pub outdated

```
Package Name    Current   Upgradable  Resolvable  Latest
cupertino_icons *1.0.9    *1.0.9      2.0.0       2.0.0
cross_file      *0.3.5+5  *0.3.5+5    *0.3.5+5    0.4.0
```

- **cupertino_icons** could be 2.0.0, but my constraint is `^1.0.8` and the
  caret refuses a new major version. I would have to change the constraint by
  hand (`flutter pub upgrade --major-versions`).
- **cross_file** (comes from image_picker) could be 0.4.0, but it is not
  even resolvable: image_picker itself asks for `^0.3.x`, and for 0.x versions
  the caret only allows the same minor.

### Break it on purpose: no caret

- `http: 1.2.0` → `flutter pub get` **failed**: `permission_handler 13` needs
  `package:web >=0.5.1` and `http 1.2.0` needs `web <0.5.0`. An exact pin can
  make the whole project impossible to resolve.
- `http: 1.5.0` (a version that fits) → the lock now says exactly `1.5.0`,
  and `pub outdated` shows `http *1.5.0 *1.5.0 1.6.0 1.6.0`. Upgradable is still
  1.5.0, so nothing newer is allowed.
- Put the caret back (`^1.6.0`) → `flutter pub get` → back to 1.6.0.

## Level 2: A setting that survives a restart

- `main()`: `WidgetsFlutterBinding.ensureInitialized()` first, then read
  `darkMode`, `cityFilter` and `avatarPath` from `SharedPreferencesAsync`, then
  `runApp`. Every read is nullable and gets `?? false` or stays `String?`.
- `SettingsModel.setDark`: field → `notifyListeners()` → `await setBool`.
  The screen does not wait for the disk.
- `setCity(null)` removes the key, `setCity('X')` writes it.

Break it on purpose: if `getBool` moves into the `SettingsModel` constructor
with `dark = false` and the value comes later, the first frame is built with
`false`. Then the read finishes, `notifyListeners()` runs, and the app switches
to dark. That is one light frame, a flash. Reading in `main()` before `runApp`
means the very first frame is already dark.

Tested: dark on + city Wisokyburgh → kill from the switcher → reopen: dark from
the first frame, and only Ervin Howell (Wisokyburgh) in the list.

## Level 3: A token that survives safely

`SecureStore` (lib/core/storage/secure_store.dart) wraps
`const FlutterSecureStorage()`. `ApiClient` reads the token and adds
`Authorization: Bearer tok_…` itself. The repository and the screens never see
it, and it is never printed (the log line has only method, path and status).

### If I used prefs.setString('token', …)

- **Android:** a plain XML file
  `/data/data/com.example.survive_restart/shared_prefs/FlutterSharedPreferences.xml`
  (or the DataStore file for the async API). The token is there as plain text.
- **iOS:** a plist in `Library/Preferences/<bundle id>.plist`, also plain text.
- **Who can read it:** anyone with a device backup (adb backup / iTunes /
  cloud backup), anyone with root or a jailbroken phone, and anyone with a
  cable on a debuggable build (`adb shell run-as …`). Secure storage keeps it in
  the Keychain / encrypted with a Keystore key instead.

### Two platform surprises

- **iOS Keychain:** items **survive uninstalling the app**. Delete the app,
  reinstall it, and the old token is still there, so the user is "signed in"
  on a fresh install. (Fix: a "first run" flag in prefs. Prefs *are* deleted
  with the app, so if the flag is missing, clear the secure storage.)
- **Android:** the data is encrypted with a key in the Android Keystore. If the
  user **removes or changes the lock screen**, Android can delete or invalidate
  that key, and the stored values cannot be read any more (read throws). My
  `readToken()` catches the `PlatformException` and returns `null`, so the user
  just sees the login screen.

## Level 4: The offline list

- `UsersCache` writes `users.json` into `getApplicationDocumentsDirectory()`.
  `load()` returns `null` if the file does not exist.
- `getAll()` returns a record `({List<User> items, bool fromCache})`: on success
  it saves and returns `fromCache: false`. On `NoConnectionException` it returns
  the saved list with `fromCache: true`, or **rethrows** if nothing was saved.
- The screen shows a `MaterialBanner` "Saved data · no connection · Retry" only
  when `fromCache` is true (see `screenshot_offline_banner.png`).

Break it on purpose: with `getTemporaryDirectory()` the file is in the cache
folder. Settings → Apps → the app → Storage → **Clear cache** deletes it, and
offline the list is gone (honest Offline screen, no error). Documents is
cleared only by uninstalling or "Clear storage".

## Level 5: A photo and a No

Declared: `android.permission.CAMERA` in AndroidManifest.xml, and
`NSCameraUsageDescription` + `NSPhotoLibraryUsageDescription` in Info.plist.

### Android sequence (tested on Pixel 9 emulator, Android 15)

1. Take photo → system dialog → Don't allow → `denied` → my SnackBar.
2. Take photo → system dialog again → Don't allow → now `permanentlyDenied`.
3. Take photo → **no system dialog**, `request()` returns `permanentlyDenied`
   right away → my dialog "Camera is turned off" → Open settings →
   `openAppSettings()` → the app's page in Settings
   (`screenshot_permission_dialog.png`).

### The same on iOS

- iOS shows the system dialog **only once**. After **one** "Don't Allow" the
  status is `permanentlyDenied` straight away, and the next tap goes directly
  to my dialog. Only the Settings app can change it.
- Photos has a **fourth state: Limited** (`PermissionStatus.limited`, iOS 14+):
  the user picked "Select Photos…" and the app sees only those photos.
  (The other three are granted, denied/permanently denied, and restricted for
  parental controls.)

### url_launcher

- email → `Uri(scheme: 'mailto', path: email)`, phone →
  `Uri(scheme: 'tel', path: phoneDigits)`, website →
  `Uri.parse('https://$website')`. When the bool is `false`, a SnackBar says
  "No app can open this".
- Android 11+: `<queries>` for `VIEW https`, `DIAL tel`, `SENDTO mailto`.
- Break it on purpose: `launchUrl(Uri.parse('kbtu.edu.kz'))` has no scheme, so
  Android does not know which app it is for: `false`, nothing opens. With
  `https://kbtu.edu.kz` the browser opens.

Tested on the emulator: phone → Dialer, email → Gmail, website → Chrome tab.

## Other

- Android `compileSdk = 37`: `permission_handler_android` refuses to build
  against 36.
- `flutter analyze`: No issues found! `dart format .` done.
- `grep -rl "package:http" lib` prints only `lib/main.dart` and
  `lib/core/api/api_client.dart`.
