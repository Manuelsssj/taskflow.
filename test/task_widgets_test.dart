import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

class ErrorTaskRepository extends FakeTaskRepository {
  ErrorTaskRepository() : super([]);

  @override
  Future<List<Task>> getTasks() async {
    throw const TaskFailure('Revisa tu conexión a internet.');
  }
}

void main() {
  testWidgets('formulario pide un título', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    addTearDown(model.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('Escribe el título de tu tarea.'), findsOneWidget);
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    addTearDown(model.dispose);

    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(
      find.text('No hay tareas para el usuario seleccionado.'),
      findsOneWidget,
    );
  });

  testWidgets('lista muestra error y permite reintentar', (tester) async {
    final model = TasksViewModel(ErrorTaskRepository());
    addTearDown(model.dispose);

    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(model.isLoading, isFalse);
  });
}
