import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea')),
      body: task == null
          ? const Center(child: Text('No se encontró esta tarea.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(task.description),
                const SizedBox(height: 16),
                Text('Prioridad: ${task.priority}'),
                Text(
                  task.isCompleted ? 'Estado: completada' : 'Estado: pendiente',
                ),
                Text('Usuario: ${task.userId}'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: viewModel.isSaving
                      ? null
                      : () {
                          context.read<TasksViewModel>().toggleCompleted(
                            task.id,
                          );
                        },
                  child: Text(
                    task.isCompleted
                        ? 'Marcar como pendiente'
                        : 'Marcar como completada',
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: viewModel.isSaving
                      ? null
                      : () async {
                          var newTitle = task.title;

                          final updated = await showDialog<bool>(
                            context: context,
                            barrierDismissible: false,
                            builder: (dialogContext) {
                              return Consumer<TasksViewModel>(
                                builder: (context, model, child) {
                                  return AlertDialog(
                                    title: const Text('Editar título'),
                                    content: TextFormField(
                                      initialValue: task.title,
                                      enabled: !model.isSaving,
                                      decoration: const InputDecoration(
                                        labelText: 'Título',
                                      ),
                                      onChanged: (value) {
                                        newTitle = value;
                                      },
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: model.isSaving
                                            ? null
                                            : () {
                                                Navigator.pop(
                                                  dialogContext,
                                                  false,
                                                );
                                              },
                                        child: const Text('Cancelar'),
                                      ),
                                      FilledButton(
                                        onPressed: model.isSaving
                                            ? null
                                            : () async {
                                                final title = newTitle.trim();

                                                if (title.length < 3) {
                                                  return;
                                                }

                                                try {
                                                  await model.updateTask(
                                                    task.copyWith(title: title),
                                                  );

                                                  if (dialogContext.mounted) {
                                                    Navigator.pop(
                                                      dialogContext,
                                                      true,
                                                    );
                                                  }
                                                } catch (error) {
                                                  debugPrint(
                                                    'Error al actualizar: '
                                                    '$error',
                                                  );

                                                  if (dialogContext.mounted) {
                                                    ScaffoldMessenger.of(
                                                      dialogContext,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          'No se pudo '
                                                          'actualizar',
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                }
                                              },
                                        child: Text(
                                          model.isSaving
                                              ? 'Guardando...'
                                              : 'Guardar',
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          );

                          if (!context.mounted || updated != true) {
                            return;
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tarea actualizada')),
                          );
                        },
                  child: const Text('Editar título'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: viewModel.isSaving
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Eliminar tarea'),
                              content: Text('¿Eliminar ${task.title}?'),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(dialogContext, false);
                                  },
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () {
                                    Navigator.pop(dialogContext, true);
                                  },
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            ),
                          );

                          if (confirmed != true || !context.mounted) {
                            return;
                          }

                          try {
                            await context.read<TasksViewModel>().deleteTask(
                              task.id,
                            );

                            if (context.mounted) context.pop();
                          } catch (error) {
                            debugPrint('Error al eliminar la tarea: $error');

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('No se pudo eliminar la tarea'),
                                ),
                              );
                            }
                          }
                        },
                  child: const Text('Eliminar tarea'),
                ),
              ],
            ),
    );
  }
}
