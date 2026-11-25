# Practice 13 notes: Where Things Go

Dependencies point down: screens watch models, models use repositories,
repositories touch the world. Never up.

## Level 1: Feature-first

```
lib/
  main.dart                        composition root
  core/api/api_client.dart         http.Client, host, _send, _check, _decode
  core/api/api_exception.dart      the sealed hierarchy
  core/storage/secure_store.dart
  features/users/                  user, repository (+ fake), cache, model, screens, widgets/
  features/auth/                   auth_model, login_screen
  features/settings/               settings_model, settings_screen
  features/profile/                profile_screen
test/                              mirrors lib/
  features/users/...
  fakes/fake_user_repository.dart
```

- `debug_checks.dart` (the Practice 11 checks, a "misc" file at the root of
  `lib/`) is gone. The user 1 JSON it held now lives in `user_test.dart`,
  and the checks themselves are now real tests.
- The city list that `SettingsScreen` built by hand is now `UsersModel.cities`,
  and the city filter the screen did with `where` is `UsersModel.usersIn(city)`.
  Rules live in the model, where a test can reach them.

### The layer rule: `tool/check_layers.sh`

```
$ ./tool/check_layers.sh
$
```

Broken on purpose: I added `import 'package:http/http.dart' as http;` to
`users_screen.dart`. It compiled. The script printed:

```
lib/features/users/users_screen.dart
```

The compiler has no opinion about layers, the script does. Import removed.

## Level 2: Interfaces and fakes

- `abstract interface class UserRepository` with `getAll`, `getById`, `create`.
- `HttpUserRepository implements UserRepository` (the Practice 11 class).
- `FakeUserRepository({fail, delay})` returns two users built in Dart, or throws
  `const NoConnectionException()`. It lives in
  `lib/features/users/fake_user_repository.dart` so `main.dart` can use it for
  the demo mode, and `test/fakes/fake_user_repository.dart` re-exports it.
- `UsersModel(UserRepository)`, `AuthModel(SecureStore)`,
  `SettingsModel(SharedPreferencesAsync)`, `ApiClient(client: …)`: everything
  that touches the disk or the wire arrives through a constructor.
  `UserDetailScreen` used to do `const SecureStore().readToken()` itself; now it
  asks `AuthModel.token`.

```
$ grep -rn "HttpUserRepository(" lib/
lib/main.dart:29:  final UserRepository repo = HttpUserRepository(api, UsersCache());
lib/features/users/user_repository.dart:15:  HttpUserRepository(this._api, this._cache);
```

The only call is in `main.dart`; the second line is the constructor's own
declaration, not a call.

Demo mode: swap the comment in `main.dart` to
`final UserRepository repo = FakeUserRepository();` (and its import) and the
app runs with no network, two users, instantly.

**The arrange step.** In Practice 11 `UsersModel` asked for the concrete
`UserRepository` class, which can only be built from a real `ApiClient`
talking to a real server. Writing "NoConnection sets error" against it, the
first line I cannot write is the arrange step: there is no way to hand the
model a repository that fails on purpose, because the model only accepts the
one that goes to the network.

## Level 3: Tests

```
test/features/users/user_test.dart            fromJson: user 1, "id" as a String, lat as a number
test/features/users/users_model_test.dart     items, NoConnection, cities without duplicates
test/features/users/user_repository_test.dart MockClient: 404, 500, SocketException, lat as a number
test/features/users/users_screen_test.dart    offline view + Retry
```

No test touches the network, the disk or the clock: `MockClient` stands in for
the network, `FakeUserRepository` for the repository, and
`InMemorySharedPreferencesAsync` for the settings.

Broken on purpose: in `UsersModel.load` I replaced
`on ApiException catch (e) { error = e; }` with an empty `catch (e) {}`.

```
00:00 +1 -1: UsersModel load → NoConnection sets error [E]
  Expected: <Instance of 'NoConnectionException'>
    Actual: <null>
     Which: is not an instance of 'NoConnectionException'

  package:matcher                                     expect
  package:flutter_test/src/widget_tester.dart 473:18  expect
  test/features/users/users_model_test.dart 24:7      main.<fn>.<fn>
```

Read top-down: the test name, Expected, Actual, the line of the `expect`
(24:7). Restored, green again.

## Level 4: Extract widgets

`users_screen.dart` is now a Scaffold and nothing else. The pieces are
StatelessWidgets in `features/users/widgets/`: `UsersHeader`,
`CityFilterRow`, `EmptyView`, `ErrorView`, `LoadingView`, `OfflineBanner`,
`UserList`, `UserTile`, and `UsersBody` that picks between them. Each gets
plain data and callbacks through its constructor. The longest `build()` in
`lib/` is 53 lines (`UserDetailScreen`).

**Why a widget and not a `_buildHeader()` method:** a widget can be `const`
(so Flutter skips it), has its own element and rebuild scope, shows up by name
in DevTools, and can be pumped in a test on its own. A method is just code
pasted into its parent's `build()` and is rebuilt every time the parent is.

Broken on purpose: Retry renamed to "Try again".

```
Expected: exactly one matching candidate
  Actual: _TextWidgetFinder:<Found 0 widgets with text "Retry": []>
   Which: means none were found but one was expected
```

The screen changed and something noticed. Changed back.

## Level 5: Read a trace

Planted: in `FakeUserRepository.getAll` user 2 (Ervin Howell) was built from
JSON with `"lat": -43.9509` (a number) instead of `"lat": "-43.9509"`.
Running it through `UsersModel.load`:

```
type 'double' is not a subtype of type 'String' in type cast          ← (1) the message
#0      new Geo.fromJson (package:where_things_go/features/users/user.dart:10:37)   ← (2) my first frame: line 10, column 37
#1      new Address.fromJson (package:where_things_go/features/users/user.dart:41:16)
#2      new User.fromJson (package:where_things_go/features/users/user.dart:88:24)
#3      FakeUserRepository.getAll (package:where_things_go/features/users/fake_user_repository.dart:68:36)
<asynchronous suspension>                                             ← (3) the path: an await ...
#4      UsersModel.load (package:where_things_go/features/users/users_model.dart:37:22)   ← ... in UsersModel.load
<asynchronous suspension>
#5      main.<anonymous closure> (file:///.../test/zz_trace_test.dart:10:7)
<asynchronous suspension>
...
```

1. **Message:** a `double` arrived where the code claimed a `String`.
2. **First frame:** `user.dart:10:37` is `json['lat'] as String` in
   `Geo.fromJson`; column 37 is the `as String` cast.
3. **Path:** `Geo.fromJson` ← `Address.fromJson` ← `User.fromJson` ←
   `FakeUserRepository.getAll` ← (await) `UsersModel.load`. The model only
   catches `ApiException`, and a `TypeError` is not one, so it went straight up.
4. **The data:** field `address.geo.lat` of user 2, Ervin Howell.

(The trace was captured by running the planted fake under `flutter test`; the
frames from `#0` to `#4` are the same ones the app shows.)

**#0 was the right place to throw and the wrong place to fix:** `fromJson` is
right to refuse data that breaks the contract, but it cannot know what the
screen should do about it; the repository is the border with the server, so
the repository turns the `TypeError` into `BadResponseException` and the screen
shows "Something went wrong" instead of a red screen.

Reproduced in `user_test.dart`:
`expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()))`.
Fixed behaviour asserted at the repository level in `user_repository_test.dart`:
a MockClient sends the broken user and `getById(1)` throws
`BadResponseException`. Green.

No `print` in `lib/` (`ApiClient` uses `log(..., name: 'api')`), and
`avoid_print: true` is in `analysis_options.yaml`.
