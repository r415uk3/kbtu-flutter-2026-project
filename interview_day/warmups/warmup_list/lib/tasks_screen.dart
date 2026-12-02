import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_model.dart';
import 'tasks_repository.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.repository});

  // only needed for the two demo buttons in the app bar
  final FakeTasksRepository repository;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TasksModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            tooltip: 'Fail next load',
            icon: const Icon(Icons.wifi_off),
            onPressed: () {
              repository.shouldFail = true;
              repository.returnEmpty = false;
              context.read<TasksModel>().load();
            },
          ),
          IconButton(
            tooltip: 'Empty next load',
            icon: const Icon(Icons.inbox),
            onPressed: () {
              repository.shouldFail = false;
              repository.returnEmpty = true;
              context.read<TasksModel>().load();
            },
          ),
        ],
      ),
      body: switch (model.status) {
        TasksStatus.loading => const Center(child: CircularProgressIndicator()),
        TasksStatus.error => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Could not load tasks'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  // the next try works again
                  repository.shouldFail = false;
                  context.read<TasksModel>().load();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        TasksStatus.empty => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('No tasks yet'),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  repository.returnEmpty = false;
                  context.read<TasksModel>().load();
                },
                child: const Text('Reload'),
              ),
            ],
          ),
        ),
        TasksStatus.data => ListView.builder(
          itemCount: model.tasks.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: Text('${index + 1}'),
              title: Text(model.tasks[index]),
            );
          },
        ),
      },
    );
  }
}
