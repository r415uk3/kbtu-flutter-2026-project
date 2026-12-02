# Warm-up 2: a list that can fail

`FakeTasksRepository` fails or returns an empty list on demand (the two
buttons in the app bar). `TasksModel` takes the repository through its
constructor. The screen is one `switch` with four branches: loading, error
with Retry, empty, data.
