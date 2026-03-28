import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/application/dashboard_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/async_value_view.dart';
import 'package:hey_gestor_mobile_tracker/src/shared/widgets/metric_card.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: AsyncValueView(
        value: summary,
        onRetry: () => ref.read(dashboardControllerProvider.notifier).reload(),
        data: (data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    label: 'Horas totais',
                    value: '${data.totalHours}h',
                    subtitle: 'Resumo geral',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricCard(
                    label: 'Minutos totais',
                    value: '${data.totalMinutes} min',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Totais por projeto', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...data.projects.map(
              (item) => Card(
                child: ListTile(
                  title: Text(item.projectName),
                  trailing: Text('${item.totalMinutes} min'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

