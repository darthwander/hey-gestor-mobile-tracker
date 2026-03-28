import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/application/projects_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_logs_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/async_value_view.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/empty_state.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/status_chip.dart';

class WorkLogListPage extends ConsumerWidget {
  const WorkLogListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(workLogsControllerProvider);
    final projects = ref.watch(projectsControllerProvider).valueOrNull ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Atividades')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: DropdownButtonFormField<int?>(
              initialValue: ref.watch(workLogFiltersProvider).projectId,
              decoration: const InputDecoration(labelText: 'Projeto'),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('Todos')),
                ...projects.map(
                  (item) => DropdownMenuItem<int?>(value: item.id, child: Text(item.name)),
                ),
              ],
              onChanged: (value) {
                ref.read(workLogFiltersProvider.notifier).state = WorkLogFilters(projectId: value);
                ref.read(workLogsControllerProvider.notifier).reload();
              },
            ),
          ),
          Expanded(
            child: AsyncValueView(
              value: logs,
              onRetry: () => ref.read(workLogsControllerProvider.notifier).reload(),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    title: 'Nenhuma atividade',
                    message: 'Nao ha apontamentos para os filtros atuais.',
                  );
                }
                final groups = groupBy(items, (WorkLog item) => DateTimeUtils.formatDate(item.workDate));
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: groups.entries.map((entry) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(entry.key, style: Theme.of(context).textTheme.titleMedium),
                        ),
                        ...entry.value.map(
                          (item) => Card(
                            child: ListTile(
                              title: Text(item.title),
                              subtitle: Text(
                                '${item.projectName} • ${DateTimeUtils.formatTime(item.startedAt)} - ${DateTimeUtils.formatTime(item.endedAt)}',
                              ),
                              trailing: StatusChip(item.syncStatus),
                              onTap: () => context.push('/work-logs/${item.localId}'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
