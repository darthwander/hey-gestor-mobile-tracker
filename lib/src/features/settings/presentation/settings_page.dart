import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/application/auth_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_logs_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuracoes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Exportar dados'),
              subtitle: const Text('Gerar JSON e XLSX a partir do banco local'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/export'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Sincronizar pendencias'),
              subtitle: const Text('Tenta reenviar registros com falha ou pendentes'),
              onTap: () async {
                final count = await ref.read(workLogsControllerProvider.notifier).syncPending();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$count item(ns) sincronizado(s).')),
                  );
                }
              },
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Limpar dados locais'),
              subtitle: const Text('Remove cache, fila de sync e registros locais'),
              onTap: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirmar limpeza'),
                    content: const Text('Apenas os dados locais serao removidos.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Limpar'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref.read(workLogsControllerProvider.notifier).clearLocal();
                }
              },
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Sair'),
              subtitle: const Text('Encerra a sessao atual'),
              onTap: () => ref.read(authControllerProvider.notifier).logout(),
            ),
          ),
        ],
      ),
    );
  }
}
