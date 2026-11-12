# Practice 11 notes

## Level 1: Postman first

### GET https://jsonplaceholder.typicode.com/users

- Status: **200 OK**
- Content-Type: `application/json; charset=utf-8`
- Body: a JSON **list** of **10 users** (ids 1 to 10)

`GET /users/1` returns one object (not a list):

```json
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": { "lat": "-37.3159", "lng": "81.1496" }
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
```

- Nested objects: `address`, `company`
- Nested twice: `address.geo`
- In the real data every field is present and nothing is null. `website` is
  the field I treat as optional (`String?`), because a user can have no website.
  Everything else I treat as required: if it is missing, that is a bad response.

### User (top level)

| field    | JSON type | Dart type                                 | nullable? |
| -------- | --------- | ----------------------------------------- | --------- |
| id       | number    | `int`                                     | no        |
| name     | string    | `String`                                  | no        |
| username | string    | `String`                                  | no        |
| email    | string    | `String`                                  | no        |
| address  | object    | `Address`                                 | no        |
| phone    | string    | `String` (free text, not a number!)       | no        |
| website  | string    | `String?`                                 | **yes**   |
| company  | object    | `({String name, String catchPhrase})`     | no        |

### address

| field   | JSON type | Dart type | nullable? |
| ------- | --------- | --------- | --------- |
| street  | string    | `String`  | no        |
| suite   | string    | `String`  | no        |
| city    | string    | `String`  | no        |
| zipcode | string    | `String` (has a `-`, so not a number) | no |
| geo     | object    | `Geo`     | no        |

### address.geo

| field | JSON type                    | Dart type                       | nullable? |
| ----- | ---------------------------- | ------------------------------- | --------- |
| lat   | **string** (`"-37.3159"`)    | `double` (via `double.parse`)   | no        |
| lng   | **string** (`"81.1496"`)     | `double` (via `double.parse`)   | no        |

### company

| field       | JSON type | Dart type | nullable? |
| ----------- | --------- | --------- | --------- |
| name        | string    | `String`  | no        |
| catchPhrase | string    | `String`  | no        |
| bs          | string    | not stored (we do not need it) | no |

### GET /users/999

- Status: **404 Not Found**
- Body: `{}`, an empty JSON object. Not an error message, and not a list.
  It is valid JSON, so if I did not check the status first, `jsonDecode` would
  succeed and only `fromJson` would fail.

### POST /users

Sent with `Content-Type: application/json`:

```json
{ "name": "A", "username": "a", "email": "a@a.kz" }
```

- Status: **201 Created**
- Header `location: https://jsonplaceholder.typicode.com/users/11`
- Body: exactly what I sent **plus `"id": 11`**. The server adds the id.
  It is a fake server, so nothing is really saved: every POST returns id 11,
  and `GET /users/11` still gives 404.

### GET /users?id=3

- Status 200, body is a **list with one user** `[ { "id": 3, ... } ]`, not an
  object. A filter always returns a list (it could be empty). In Dart:
  `Uri.https(host, '/users', {'id': '3'})`.

### Status → exception (used in Level 3)

| status          | exception                 |
| --------------- | ------------------------- |
| 200 / 201       | ok, decode the body       |
| 401             | `UnauthorizedException`   |
| 404             | `NotFoundException`       |
| 500 and higher  | `ServerException(status)` |
| no answer       | `NoConnectionException`   |
| body not JSON / wrong types | `BadResponseException` |

## Level 2: the model

Code in `lib/debug_checks.dart` (`checkModel()`), run with
`flutter run --dart-define=CHECKS=true`. It is called in `main()` before `runApp`:

```
User(1, Leanne Graham, Gwenborough)
phoneDigits: 1770736803156442
round trip equal: true
```

Breaking it on purpose:

- `json['lat'] as double` instead of `double.parse(json['lat'] as String)`:
  `type 'String' is not a subtype of type 'double' in type cast`. The server
  sends a string, so the claim "this is a double" is false.
- `"id": "1"` in the pasted JSON:
  `type 'String' is not a subtype of type 'int' in type cast`. Same kind of
  error, and the stack trace points at the `id` line.

Both are good failures: loud, right away, and they name the type. In the app
the repository turns them into `BadResponseException`.

## Level 3: the repository

`checkRepository(repo)` in `debug_checks.dart`, same flag:

```
Leanne Graham
Ervin Howell
Clementine Bauch
Patricia Lebsack
Chelsey Dietrich
Mrs. Dennis Schulist
Kurtis Weissnat
Nicholas Runolfsdottir V
Glenna Reichert
Clementina DuBuque
not found
created id: 11
```

`grep -rn "package:http" lib/`:

```
lib/main.dart
lib/core/api/api_client.dart
```

My `ApiClient` returns already-decoded JSON (`get` / `post`), so
`UserRepository` never needs `http.Response` and does not import http at all.
`main.dart` imports it only to write `http.Client()` once (the composition
root). No screen, model or widget imports http.

Breaking it on purpose: with the 404 line removed from `_check`,
`getById(999)` decodes `{}` and `fromJson` throws
`type 'Null' is not a subtype of type 'int' in type cast` on `id`. We still get
`BadResponseException`, but it says "the JSON is broken" when the real
reason is "this user does not exist". That is why the status is checked before
the body.

## Level 4: the chain

- Removing the `BadResponseException()` arm from the switch:
  `error • The type 'ApiException?' isn't exhaustively matched by the switch
  cases since it doesn't match the pattern 'BadResponseException()'`. It does
  not compile, because `ApiException` is sealed.
- Host typo `jsonplaceholder.typicode.co`: DNS fails → `SocketException` →
  `NoConnectionException` → Offline view, after about **0.13 s**. After fixing
  the host, Retry loads the list without restarting.

## Level 5: two kinds of "no network"

| test                               | what happens                         | time to Offline view |
| ---------------------------------- | ------------------------------------ | -------------------- |
| airplane mode                      | `SocketException` right away         | TODO: ___ s (expect < 1 s) |
| Wi-Fi hotspot without internet     | no answer, `.timeout` fires          | TODO: ___ s (expect ≈ 10 s) |

Both show the same Offline view with Retry.

- `screenshot_timeout.png`: DevTools → Network, `/users` row with no status
  and ~10 000 ms
- `screenshot_200.png`: a `GET /users` 200 row with the response body open

POST from the UI: the "New user" form (+ button). While the request is in
flight the Save button is disabled (`_saving`), so a double tap sends only one
POST (201). The new user comes back with id 11 and is put at the top of the
list. On an error the form stays open and shows a SnackBar.
