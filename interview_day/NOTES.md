# Practice 15 notes: Interview Day

Lines marked TODO are things that have to be done with a timer, a phone or
another person. They are filled in as they happen.

## Level 1: Ninety seconds on GitHub

Checked from the terminal:

```
$ git log --all --diff-filter=A --name-only | grep -e jks -e key.properties
(prints nothing)
```

No keystore and no `key.properties` anywhere in history. `build/` is in every
`.gitignore`.

The Release: `v1.0.1`, title "Users 1.0.1+2", `app-arm64-v8a-release.apk`
attached (Practice 14).

The README for the Lab 2 repository is in `lab2_readme.md`: the starter with
every bracket replaced except the team table.

Checklist for the profile and the repository:

- [ ] real name, photo, bio "Flutter developer · KBTU · 2026"
- [ ] Lab 2 pinned, and one more repository
- [ ] repository name says what it is, one-sentence description
- [ ] topics: `flutter`, `dart`, `provider`
- [ ] README from `lab2_readme.md` with `docs/offline.png` and `docs/about.png`
- [ ] team table filled in

**The contribution graph.** `git log --oneline` of this repository is one
commit per practice, 19 commits from the first week to now, so the graph is a
square every week and not one final push. What a reviewer concludes from that:
the work was done every week. What they also see: most commits are one big
"add practice N", so they cannot see how a practice was built.

**Ninety seconds on my profile** (private window, timer):

- saw: the stack, selected work, pinned repos, good detailed READMEs, good consistent commit message formats
- did not see: screenshots in the Flutter repo's README, or any contact besides LinkedIn. The profile also had no company, I added it after this check.screenshots in the Flutter repo's README, or any contact besides LinkedIn

**Ninety seconds on a classmate's profile:**

- whose: Kabden Islam, github.com/islam171
- saw: a profile README, five pins (a shop layout and three small REST APIs in PHP and JavaScript), 267 contributions this year
- did not see: descriptions on four of the five pins, a Flutter repo among the pins (`flutter-2026-islam` exists but is not pinned and GitHub shows it as C++), the same city in the bio (Pavlodar) and in the README (Almaty)
- what I would ask them first, in three sentences: Three of your pins are product APIs written twice, in PHP and in JavaScript. Which one did you write second, and what did you do differently because of the first? I ask because the repos have no descriptions, so I cannot tell which one you would want me to open.

## Level 2: The CV

CV: https://drive.google.com/file/d/1mOjHI-1SAoyvCkPpW1z40TrbeSXlD5QU/view?usp=sharing

The project paragraph:

> **Users app — Flutter.** Multi-screen client for a REST API with provider
> state management, offline file cache, secure token storage, 11 unit/widget
> tests, signed release APK.
> github.com/r415uk3/kbtu-flutter-2026-project/releases/tag/v1.0.1

Every noun is a file:

| Word | File |
|---|---|
| REST API | `ship_it/lib/core/api/api_client.dart` |
| provider | `ship_it/lib/features/users/users_model.dart` |
| offline cache | `ship_it/lib/features/users/users_cache.dart` |
| secure token storage | `ship_it/lib/core/storage/secure_store.dart` |
| 11 tests | `ship_it/test/` |
| signed release APK | the v1.0.1 Release, `ship_it/NOTES.md` Level 2 |

Skills:

- **Keep:** Flutter, Dart, provider, REST with http and JSON models,
  shared_preferences, secure storage, unit and widget tests, git, signed
  Android release.
- **Learning:** BLoC, Firebase, GraphQL (each only from one tutorial, so not on the CV)

"What would you ask me first?"

- someone who hires developers: TODO
- someone who does not: TODO

## Level 3: Twenty questions

The answers are in `INTERVIEW.md`.

- pair practice, ten rounds: TODO (which numbers got a star)
- recording of five answers, two things I would change: TODO

## Level 4: Warm-ups

| Warm-up | Folder | State in the commit |
|---|---|---|
| 1 | `warmups/warmup_counter` | both screens show and change the same count; one widget test |
| 2 | `warmups/warmup_list` | all four branches work; Retry works; three tests for the model |
| 3 | `warmups/warmup_form` | both validators work; two unit tests |

`flutter analyze` has no issues in all three.

| Warm-up | How far in twenty minutes | Where I stalled |
|---|---|---|
| 1 | TODO | TODO |
| 2, first attempt | TODO | TODO |
| 2, second attempt (two days later) | TODO | TODO |
| 3 | TODO | TODO |

Difference between the two attempts of warm-up 2: TODO minutes.

What I would say at minute eighteen:

- warm-up 1: "Both screens work. Next I would add a test for the Counter class
  without any widget. Want me to start?"
- warm-up 2: "The four states work with a fake. Next I would replace the two
  bool flags with a sealed result so the error can carry a message."
- warm-up 3: "The validators are tested as plain functions. Next I would add a
  widget test that taps Sign in with empty fields and looks for the two error
  texts."

## Level 5: Three stories

In `INTERVIEW.md` under their headings.
