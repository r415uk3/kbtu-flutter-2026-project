# Flutter practices — KBTU Mobile Development 2026

Weekly practices and labs from the Mobile Development course. Each folder is its own Flutter project; the later ones build one app step by step, from a fake API to a signed release.

**Try the result on an Android phone:** [Users 1.0.1+2](https://github.com/r415uk3/kbtu-flutter-2026-project/releases/tag/v1.0.1) → `app-arm64-v8a-release.apk`

## Start here

| Folder | What it is |
|---|---|
| [`ship_it`](ship_it) | The users app, releasable: REST client with provider, offline cache, secure token storage, 11 tests, signed APK |
| [`game_nights`](game_nights) | Lab 1: multi-screen app with tabs, forms, favourites, light and dark themes |
| [`interview_day`](interview_day) | Interview answers and three twenty-minute live-coding warm-ups |

## All practices

| # | Folder | Topic |
|---|---|---|
| 2 | [`app`](app) | Dart OOP: a catalogue with models |
| 3 | [`profile_screen`](profile_screen) | Layout, assets, fonts |
| 4 | [`reactive_screen`](reactive_screen) | StatefulWidget and setState |
| 5 | [`never_overflows`](never_overflows) | Flexible layouts that do not overflow |
| 6 | [`screens_lead`](screens_lead) | Navigation and passing data between screens |
| Lab 1 | [`game_nights`](game_nights) | Everything so far in one app |
| 7 | [`signup_form`](signup_form) | Forms and validation |
| 8 | [`reading_list`](reading_list) | Lists, detail screen, returning a result |
| 9 | [`shop`](shop) | provider: ChangeNotifier, watch / read / select |
| 10 | [`students_async`](students_async) | Future, Stream, FutureBuilder, mounted |
| 11 | [`users_api`](users_api) | REST with http, JSON models, sealed exceptions |
| 12 | [`survive_restart`](survive_restart) | shared_preferences, secure storage, file cache |
| 13 | [`where_things_go`](where_things_go) | Feature folders, tests, reading a stack trace |
| 14 | [`ship_it`](ship_it) | Versioning, signing, environments, the release |
| 15 | [`interview_day`](interview_day) | README, CV, interview questions, live coding |

## Run any of them

```
cd ship_it
flutter pub get
flutter run --dart-define=USE_FAKES=true    # no network needed
flutter test
```

Most folders have a `NOTES.md` with what was tried, what broke and why.
