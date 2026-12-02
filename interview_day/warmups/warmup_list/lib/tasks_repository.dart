abstract class TasksRepository {
  Future<List<String>> getTasks();
}

class FakeTasksRepository implements TasksRepository {
  // the screen flips these to show every state
  bool shouldFail = false;
  bool returnEmpty = false;

  @override
  Future<List<String>> getTasks() async {
    await Future.delayed(const Duration(seconds: 1));

    if (shouldFail) {
      throw Exception('Fake server error');
    }
    if (returnEmpty) {
      return [];
    }
    return ['Read the task', 'Say the plan', 'Run after every change'];
  }
}
