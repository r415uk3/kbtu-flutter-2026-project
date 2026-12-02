import 'package:flutter/foundation.dart';

import 'tasks_repository.dart';

enum TasksStatus { loading, error, empty, data }

class TasksModel extends ChangeNotifier {
  TasksModel(this.repository);

  final TasksRepository repository;

  TasksStatus status = TasksStatus.loading;
  List<String> tasks = [];

  Future<void> load() async {
    status = TasksStatus.loading;
    notifyListeners();

    try {
      tasks = await repository.getTasks();
      if (tasks.isEmpty) {
        status = TasksStatus.empty;
      } else {
        status = TasksStatus.data;
      }
    } catch (e) {
      status = TasksStatus.error;
    }
    notifyListeners();
  }
}
