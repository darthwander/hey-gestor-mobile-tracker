import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_logs_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/status_chip.dart';

class WorkLogDetailPage extends ConsumerWidget {
  const WorkLogDetailPage({super.key, required this.localId});

  final String localId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(workLogsControllerProvider).valueOrNull ?? const [];
    final workLog = items.where((item) => item.localId == localId).firstOrNull;

    if (workLog == null) {
      return const Scaffold(body: Center(child: Text('Atividade nao encontrada.')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhe da atividade'),
        actions: [
          IconButton(
            onPressed: () => context.push('/edit-work-log/${workLog.localId}'),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () async {
              await ref.read(workLogsControllerProvider.notifier).delete(workLog);
              if (context.mounted) context.pop();
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(workLog.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  StatusChip(workLog.syncStatus),
                  const SizedBox(height: 12),
                  Text('Projeto: ${workLog.projectName}'),
                  Text('Data: ${DateTimeUtils.formatDate(workLog.workDate)}'),
                  Text(
                    'Horario: ${DateTimeUtils.formatTime(workLog.startedAt)} - ${DateTimeUtils.formatTime(workLog.endedAt)}',
                  ),
                  Text('Duracao: ${workLog.durationSeconds}s'),
                  if (workLog.description != null) Text('Descricao: ${workLog.description}'),
                  if (workLog.url != null) Text('URL: ${workLog.url}'),
                  if (workLog.lastError != null) Text('Ultimo erro: ${workLog.lastError}'),
                ],
              ),
            ),
          ),
          if (workLog.syncStatus != SyncStatus.synced) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.read(workLogsControllerProvider.notifier).retrySync(workLog.localId),
              child: const Text('Reenviar'),
            ),
          ],
        ],
      ),
    );
  }
}
