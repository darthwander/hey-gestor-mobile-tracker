import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/infrastructure/work_log_local_datasource.dart';

final exportServiceProvider = Provider<ExportService>((ref) {
  return ExportService(ref.watch(workLogsLocalDataSourceProvider));
});

class ExportService {
  ExportService(this._local);

  final WorkLogLocalDataSource _local;
  final _uuid = const Uuid();

  Future<String> exportJson(List<WorkLog> workLogs) async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'work_logs_${DateTime.now().millisecondsSinceEpoch}.json');
    final file = File(path);
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(
        workLogs
            .map(
              (log) => {
                'localId': log.localId,
                'remoteId': log.remoteId,
                'projectId': log.projectId,
                'projectName': log.projectName,
                'title': log.title,
                'description': log.description,
                'workDate': log.workDate.toIso8601String(),
                'startedAt': log.startedAt.toIso8601String(),
                'endedAt': log.endedAt.toIso8601String(),
                'durationSeconds': log.durationSeconds,
                'url': log.url,
                'syncStatus': log.syncStatus.name,
              },
            )
            .toList(),
      ),
    );
    await _local.saveExportMetadata(
      id: _uuid.v4(),
      format: 'json',
      itemCount: workLogs.length,
      filePath: path,
    );
    return path;
  }

  Future<String> exportXlsx(List<WorkLog> workLogs) async {
    final excel = Excel.createExcel();
    final sheet = excel['Atividades'];
    sheet.appendRow([
      'Projeto',
      'Titulo',
      'Descricao',
      'Data de trabalho',
      'Inicio',
      'Fim',
      'Duracao em segundos',
      'URL',
      'Status de sincronizacao',
    ]);
    for (final log in workLogs) {
      sheet.appendRow([
        log.projectName,
        log.title,
        log.description ?? '',
        DateTimeUtils.formatDate(log.workDate),
        DateTimeUtils.formatTime(log.startedAt),
        DateTimeUtils.formatTime(log.endedAt),
        log.durationSeconds,
        log.url ?? '',
        log.syncStatus.name,
      ]);
    }
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'work_logs_${DateTime.now().millisecondsSinceEpoch}.xlsx');
    final file = File(path);
    await file.writeAsBytes(excel.encode() ?? []);
    await _local.saveExportMetadata(
      id: _uuid.v4(),
      format: 'xlsx',
      itemCount: workLogs.length,
      filePath: path,
    );
    return path;
  }

  Future<void> shareFile(String path) => Share.shareXFiles([XFile(path)]);
}
