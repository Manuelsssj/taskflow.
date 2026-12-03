import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

class FailingTaskRepository extends FakeTaskRepository {
  FailingTaskRepository() : super([]);

  @override
  Future<List<Task>> getTasks() async {
    throw const TaskFailure('Revisa tu conexión a internet.');
  }
}

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    addTearDown(model.dispose);

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('muestra el error y termina la carga cuando falla', () async {
    final model = TasksViewModel(FailingTaskRepository());
    addTearDown(model.dispose);

    await model.loadTasks();

    expect(model.tasks, isEmpty);
    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.isLoading, isFalse);
    expect(model.isEmpty, isFalse);
  });
}
