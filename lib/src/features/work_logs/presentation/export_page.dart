import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_logs_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/infrastructure/export_service.dart';

class ExportPage extends ConsumerWidget {
  const ExportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workLogs = ref.watch(workLogsControllerProvider).valueOrNull ?? const [];
    final service = ref.watch(exportServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Exportacao')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Exportar JSON'),
              subtitle: const Text('Estrutura legivel e consistente a partir do cache local'),
              onTap: () async {
                final path = await service.exportJson(workLogs);
                await service.shareFile(path);
              },
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Exportar XLSX'),
              subtitle: const Text('Planilha com colunas definidas para auditoria e compartilhamento'),
              onTap: () async {
                final path = await service.exportXlsx(workLogs);
                await service.shareFile(path);
              },
            ),
          ),
        ],
      ),
    );
  }
}
