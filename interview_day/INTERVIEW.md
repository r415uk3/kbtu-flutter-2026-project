# Interview answers

Three sentences each: the definition, where it is in my code, one level deeper.
Paths are from the root of this repository. A ⭐ means the answer took more
than forty seconds out loud or started with "it depends".

Starred after the pair practice: TODO

## Twenty questions

**1. StatelessWidget vs StatefulWidget.**
A StatelessWidget only draws what it is given, a StatefulWidget has a State object that lives between rebuilds and can change.
In `ship_it/lib/features/users/users_screen.dart` the screen is stateless because the data lives in `UsersModel`, and `new_user_screen.dart` is stateful because it owns three text controllers.
The widget itself is thrown away on every rebuild, only the State object stays, which is why the fields go into State and not into the widget.

**2. What does setState do?**
`setState` runs the callback and marks this State as dirty, so Flutter calls its `build` again on the next frame.
I use it in `reactive_screen/lib/two_way_counter.dart` for a counter that only one widget cares about.
It rebuilds the whole subtree of that widget, and in `shop/NOTES.md` I counted 7 rebuilds for one tap, which is why the cart moved to a ChangeNotifier.

**3. What is BuildContext?**
BuildContext is the widget's place in the tree, the handle you use to look up things above it.
`Theme.of(context)`, `Navigator.push(context, ...)` and `context.watch<UsersModel>()` in `users_screen.dart` all walk up from that place.
That is why a provider must be above the widget that asks for it, and why the context of a screen cannot find a provider created inside another route.

**4. Why const constructors?**
A `const` widget is created once at compile time and Flutter skips rebuilding it because it is the same object.
`const LoadingView()` and `const EmptyView(...)` in `ship_it/lib/features/users/widgets/users_body.dart` are like this.
It only works if every field is final and every argument is a constant, so one non-const argument makes the whole widget non-const.

**5. initState and dispose.**
`initState` runs once when the State is created and `dispose` runs once when it is removed for good.
In `new_user_screen.dart` the controllers are fields of State and `dispose` calls `_name.dispose()` and the others before `super.dispose()`.
`initState` cannot be async and cannot use inherited widgets like `Theme.of(context)` yet, so I start the work there and do not await it.

**6. Hot reload vs hot restart.**
Hot reload puts the new code into the running app and keeps the state, hot restart starts `main()` again and loses the state.
`main()` in `ship_it/lib/main.dart` reads the saved settings before `runApp`, and a change there needs a restart because hot reload does not run `main` again.
The same is true for `initState` and for initial values of fields: they need a restart.

**7. How does navigation work?**
The Navigator is a stack of routes: `push` puts a screen on top and `pop` removes it.
`users_screen.dart` pushes with `MaterialPageRoute`, and `reading_list/lib/add_book_screen.dart` returns the new book with `Navigator.of(context).pop(book)`.
`push` returns a Future that completes with the value from `pop`, and it is `null` if the user pressed the system Back button, so the result must be checked.

**8. When is setState not enough?**
When two widgets in different places need the same data, the state has to move up to their common parent or into a model.
In `shop/` the cart is used by the book rows, the badge and the cart screen, and passing it through constructors touched 3 files for one new field.
With `Cart` as a ChangeNotifier in `shop/lib/models/cart.dart` the screens in between know nothing about the cart.

**9. ChangeNotifier and notifyListeners.**
A ChangeNotifier is a class that keeps a list of listeners and calls them when `notifyListeners()` is called.
`UsersModel` in `ship_it/lib/features/users/users_model.dart` calls it twice in `load()`: once after `loading = true` and once in `finally`.
If I change a field and forget the call, the data is correct and the screen is old, and nothing in the console tells me.

**10. watch / read / select.**
`watch` subscribes the widget and rebuilds it on every notify, `read` only gets the object once, `select` rebuilds only when one chosen value changes.
`users_screen.dart` watches `UsersModel` in `build`, `login_screen.dart` reads `AuthModel` inside the submit handler, and `shop/lib/cart_badge.dart` selects only `c.count`.
`read` in `build` gives a screen that never updates, and `watch` inside `onPressed` throws an assertion, because a callback is not part of the build.

**11. Future and async/await.**
A Future is a value that will arrive later, and `await` pauses this function until it arrives without blocking the UI.
`ApiClient.get` in `ship_it/lib/core/api/api_client.dart` awaits the headers, then the request, then decodes the body.
Dart has one thread with an event loop, so `await` lets other events run, but a long synchronous loop or `sleep` freezes the screen (I tried it in `students_async/NOTES.md`).

**12. Why is the future a field with FutureBuilder?**
FutureBuilder rebuilds from the state of the Future it is given, so the Future must be the same object between rebuilds.
In `students_async/lib/students_future_screen.dart` it is `late Future<List<Student>> _future`, set in `initState` and again only on Retry.
When I wrote `future: _api.fetchStudents()` inside `build`, flipping a Switch ten times made twelve requests and a spinner on every flip.

**13. What is `mounted` and when do I check it?**
`mounted` is true while the State is still in the tree, and it must be checked after an `await` before `setState` or using `context`.
`login_screen.dart` has `if (!mounted) return;` after the awaited login, and `settings_screen.dart` uses `context.mounted` because it is a StatelessWidget.
A ChangeNotifier does not need it: `UsersModel.load` has no context, and notifying zero listeners is harmless.

**14. JSON int vs double.**
`jsonDecode` gives an `int` for `5` and a `double` for `5.0`, and a cast to the wrong one throws a `TypeError` at runtime.
In `ship_it/lib/features/users/user.dart` the server sends `lat` as a string, so `Geo.fromJson` uses `double.parse(json['lat'] as String)`, and `user_test.dart` checks that a number there throws.
The safe way for a price or rating is `(json['price'] as num).toDouble()`, because the same field can come as `5` today and `5.5` tomorrow.

**15. How do I handle HTTP errors?**
Every failure becomes one of my own exceptions, a sealed class `ApiException`, so the screen never sees `SocketException` or a status code.
`ApiClient._send` and `_check` in `core/api/api_client.dart` map no network and timeout to `NoConnectionException`, 404, 401 and 5xx to their own classes.
Because the class is sealed, the `switch (error)` in `users_body.dart` does not compile if I add a new exception and forget its branch.

**16. Why a repository interface?**
A repository hides where the data comes from behind an interface, so the model does not know about HTTP.
`UserRepository` in `user_repository.dart` has two implementations: `HttpUserRepository` and `FakeUserRepository`, and `main.dart` picks one by `Env.useFakes`.
`UsersModel` takes it through the constructor, so `users_model_test.dart` runs with a fake and no network.

**17. shared_preferences vs secure storage.**
shared_preferences is a plain key-value file for settings, secure storage keeps values encrypted with the Keystore on Android and the Keychain on iOS.
`settings_model.dart` saves dark mode and the city filter in preferences, and `core/storage/secure_store.dart` keeps the token.
A token in preferences can be read from a backup or with `adb` on a debuggable build, so anything secret goes to secure storage.

**18. Unit test vs widget test.**
A unit test checks a class or function with no UI, a widget test builds a widget in a fake environment and taps on it.
In `ship_it/test/` there are 11 tests: models and error mapping are unit tests, and `users_screen_test.dart` is the widget test that looks for Retry in the offline view.
`MockClient` from `package:http/testing.dart` goes into `ApiClient` in `user_repository_test.dart`, which is the reason the client takes an `http.Client`.

**19. Debug vs release build.**
A debug build runs with the JIT compiler, hot reload and assertions, a release build is compiled ahead of time and signed with my own key.
`ship_it/android/app/build.gradle.kts` signs the release from `key.properties`, which is gitignored together with the `.jks`.
The debug manifest adds the INTERNET permission by itself and the release does not, so an app can work on the emulator and show "No connection" from the APK.

**20. How do I switch between environments?**
With `--dart-define`: values given at build time and read as compile-time constants.
`ship_it/lib/core/env.dart` is the only file with `fromEnvironment`: `API_HOST`, `USE_FAKES` and `ENV`, and `env/prod.json` goes in with `--dart-define-from-file`.
They are constants inside the binary, so they cannot change after the build and must not hold secrets.

### Checked against the slides

TODO: after checking, list here the numbers that were wrong or vague.

## Story 1: a bug in five beats

**Symptom.** A red error screen instead of the users list, on one user only:
`type 'double' is not a subtype of type 'String'`.

**Wrong first guess.** I thought the screen was wrong, because that is where I
saw the error, and I started looking at `users_body.dart`.

**What found it.** Reading the stack trace from the top instead of guessing.
The first frame was `user.dart:10:37`, the `as String` cast in `Geo.fromJson`.
The server normally sends `lat` as a string, and for this user it was a number.
`UsersModel.load` only catches `ApiException`, and a `TypeError` is not one,
so it went straight up to the screen.

**The fix.** Not in `fromJson`, it was right to refuse bad data. The repository
is the border with the server, so `HttpUserRepository` now catches the
`TypeError` and throws `BadResponseException`, and the screen shows "Something
went wrong". There is a test in `user_repository_test.dart` with a MockClient
that sends the broken user.

**The habit.** I read the first frame of the stack trace that is in my own code
before I change anything, and I write the failing test before the fix.

## Story 2: a design decision

**Decision.** `ApiClient` takes an `http.Client` in its constructor, and
`UsersModel` takes a `UserRepository` in its constructor.

**The alternative.** Calling `http.get(...)` directly inside the model. It is
less code.

**What it would have cost.** No test could run without the real server. With
the client passed in, `user_repository_test.dart` gives it a `MockClient` and
checks 404, 500 and no connection in milliseconds. With the repository passed
in, `--dart-define=USE_FAKES=true` starts the whole app with two fake users and
no network, which is the line in the README a reviewer can run.

## Story 3: one thing I would do differently

I would write the fake repository first and build every screen against it. In
my project the real API came first, and the screens were built around its
quirks: `lat` as a string, an `id` of 11 for every created user. The empty and
the error states were added last, because the real server never returned them.
With a fake that can fail on demand, like in warm-up 2, I would have had all
four states on day one.

Told to the group: TODO (which story, time in seconds)
