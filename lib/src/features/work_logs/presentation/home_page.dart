import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/application/tasks_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_logs_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/async_value_view.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/empty_state.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/metric_card.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/status_chip.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(workLogsControllerProvider);
    final tasks = ref.watch(tasksControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hoje')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/new-work-log'),
        label: const Text('Nova atividade'),
        icon: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(workLogsControllerProvider.notifier).reload();
          await ref.read(tasksControllerProvider.notifier).reload();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AsyncValueView(
              value: logs,
              onRetry: () => ref.read(workLogsControllerProvider.notifier).reload(),
              data: (items) {
                final today = DateTime.now();
                final todayItems = items
                    .where((item) =>
                        item.workDate.year == today.year &&
                        item.workDate.month == today.month &&
                        item.workDate.day == today.day)
                    .toList();
                final totalSeconds = todayItems.fold<int>(0, (sum, item) => sum + item.durationSeconds);
                return Column(
                  children: [
                    MetricCard(
                      label: 'Resumo do dia',
                      value: '${(totalSeconds / 3600).toStringAsFixed(1)}h',
                      subtitle: '${todayItems.length} registro(s)',
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: ListTile(
                        title: const Text('Atividades pendentes'),
                        subtitle: Text(
                          '${items.where((item) => item.syncStatus.name != 'synced').length} aguardando sincronizacao',
                        ),
                        trailing: FilledButton(
                          onPressed: () => ref.read(workLogsControllerProvider.notifier).syncPending(),
                          child: const Text('Sincronizar'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Ultimos registros', style: Theme.of(context).textTheme.titleMedium),
                    ),
                    const SizedBox(height: 12),
                    if (items.isEmpty)
                      const EmptyState(
                        title: 'Sem registros',
                        message: 'Crie a primeira atividade manual para iniciar o apontamento.',
                      )
                    else
                      ...items.take(5).map(
                            (item) => Card(
                              child: ListTile(
                                title: Text(item.title),
                                subtitle: Text(
                                  '${item.projectName} • ${DateTimeUtils.formatDate(item.workDate)} • ${DateTimeUtils.formatTime(item.startedAt)} - ${DateTimeUtils.formatTime(item.endedAt)}',
                                ),
                                trailing: StatusChip(item.syncStatus),
                                onTap: () => context.push('/work-logs/${item.localId}'),
                              ),
                            ),
                          ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            AsyncValueView(
              value: tasks,
              onRetry: () => ref.read(tasksControllerProvider.notifier).reload(),
              data: (items) => Card(
                child: ListTile(
                  title: const Text('Tarefas disponiveis'),
                  subtitle: Text('${items.length} tarefa(s) pronta(s) para reaproveitar'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/tasks'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

