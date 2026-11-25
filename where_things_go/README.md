# where_things_go

Practice 13: Where Things Go. The users app from Practices 11–12, rearranged
feature-first, with every repository behind an interface, a fake for tests and
a demo mode, and tests for the rules that matter.

See NOTES.md for each level.

```
flutter pub get
flutter test
./tool/check_layers.sh
```

## Quality checklist

```
$ flutter analyze
Analyzing where_things_go...
No issues found!

$ dart format .
Formatted 31 files (0 changed).

$ flutter test
00:00 +11: All tests passed!

$ ./tool/check_layers.sh
(no output)
```
