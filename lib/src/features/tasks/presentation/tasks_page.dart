import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/application/tasks_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/async_value_view.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/empty_state.dart';

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tarefas disponiveis')),
      body: AsyncValueView(
        value: tasks,
        onRetry: () => ref.read(tasksControllerProvider.notifier).reload(),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              title: 'Nenhuma tarefa encontrada',
              message: 'Nao ha tarefas pendentes para reaproveitar.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final task = items[index];
              return Card(
                child: ListTile(
                  title: Text(task.title),
                  subtitle: Text(
                    '${task.projectName}\n${task.captureType ?? 'Manual'} • ${task.durationSeconds ?? 0}s',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/new-work-log', extra: task),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: items.length,
          );
        },
      ),
    );
  }
}

