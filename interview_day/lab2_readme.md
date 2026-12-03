# Users — a Flutter REST client

A multi-screen Android app that shows users from a REST API, works offline from a cache, and is for anyone who wants to see a small Flutter client built the honest way.

| <img src="docs/offline.png" width="260" alt="Users list from the cache with the offline banner"> | <img src="docs/about.png" width="260" alt="About screen of the release build"> |
|---|---|
| Users list, served from the cache with no connection | About screen of the signed release build, v1.0.1 |

## Run it
```
flutter pub get
flutter run --dart-define=USE_FAKES=true        # no network needed
flutter run --dart-define-from-file=env/prod.json
```
Release APK (arm64): see **Releases** → v1.0.1 — install on any Android phone.

## Architecture (five lines)
- `features/<name>/` — screen, ChangeNotifier, repository, per feature
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException
- repositories behind interfaces; fakes for tests and demo mode
- storage: shared_preferences (settings), secure storage (token), file cache
- `flutter test`: 11 tests — models, error mapping, one widget test

## Decisions
- The repository is an interface, so the screens were built and tested against `FakeUserRepository`.
- Errors are one sealed class, so the screen's `switch` does not compile if a case is forgotten.
- The host comes from `--dart-define`, never from a string in the code.
- The upload key and `key.properties` are gitignored and were never committed.

## Team
| Area | Owner | Reviewer |
|---|---|---|
| [feature] | [name] | [name] |
