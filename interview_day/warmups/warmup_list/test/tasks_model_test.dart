import 'package:flutter_test/flutter_test.dart';

import 'package:warmup_list/tasks_model.dart';
import 'package:warmup_list/tasks_repository.dart';

void main() {
  test('load goes to data when the repository returns tasks', () async {
    final model = TasksModel(FakeTasksRepository());
    await model.load();
    expect(model.status, TasksStatus.data);
    expect(model.tasks.length, 3);
  });

  test('load goes to error when the repository fails', () async {
    final repository = FakeTasksRepository();
    repository.shouldFail = true;
    final model = TasksModel(repository);
    await model.load();
    expect(model.status, TasksStatus.error);
  });

  test('load goes to empty when there are no tasks', () async {
    final repository = FakeTasksRepository();
    repository.returnEmpty = true;
    final model = TasksModel(repository);
    await model.load();
    expect(model.status, TasksStatus.empty);
  });
}
