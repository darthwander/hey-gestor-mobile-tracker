enum SyncStatus { draft, pending, synced, error }

class WorkLog {
  const WorkLog({
    required this.localId,
    this.remoteId,
    this.userId,
    required this.projectId,
    required this.projectName,
    required this.title,
    this.description,
    required this.workDate,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
    this.billedMinutes,
    this.url,
    this.externalSource,
    this.externalId,
    required this.syncStatus,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });

  final String localId;
  final int? remoteId;
  final int? userId;
  final int projectId;
  final String projectName;
  final String title;
  final String? description;
  final DateTime workDate;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;
  final int? billedMinutes;
  final String? url;
  final String? externalSource;
  final String? externalId;
  final SyncStatus syncStatus;
  final String? lastError;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkLog copyWith({
    String? localId,
    int? remoteId,
    int? userId,
    int? projectId,
    String? projectName,
    String? title,
    String? description,
    DateTime? workDate,
    DateTime? startedAt,
    DateTime? endedAt,
    int? durationSeconds,
    int? billedMinutes,
    String? url,
    String? externalSource,
    String? externalId,
    SyncStatus? syncStatus,
    String? lastError,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkLog(
      localId: localId ?? this.localId,
      remoteId: remoteId ?? this.remoteId,
      userId: userId ?? this.userId,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      title: title ?? this.title,
      description: description ?? this.description,
      workDate: workDate ?? this.workDate,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      billedMinutes: billedMinutes ?? this.billedMinutes,
      url: url ?? this.url,
      externalSource: externalSource ?? this.externalSource,
      externalId: externalId ?? this.externalId,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class WorkLogFilters {
  const WorkLogFilters({this.from, this.to, this.projectId});

  final DateTime? from;
  final DateTime? to;
  final int? projectId;
}

class WorkLogUpsertInput {
  const WorkLogUpsertInput({
    this.localId,
    this.remoteId,
    required this.projectId,
    required this.projectName,
    required this.title,
    this.description,
    required this.workDate,
    required this.startedAt,
    required this.endedAt,
    required this.durationSeconds,
    this.url,
  });

  final String? localId;
  final int? remoteId;
  final int projectId;
  final String projectName;
  final String title;
  final String? description;
  final DateTime workDate;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;
  final String? url;
}

