import 'package:flutter/material.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      SyncStatus.synced => ('Sincronizado', Colors.green),
      SyncStatus.pending => ('Pendente', Colors.orange),
      SyncStatus.error => ('Erro', Colors.red),
      SyncStatus.draft => ('Rascunho', Colors.blueGrey),
    };
    return Chip(
      label: Text(label),
      avatar: CircleAvatar(backgroundColor: color, radius: 4),
      side: BorderSide.none,
    );
  }
}

