import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/pending_task.dart';

abstract interface class TasksRepository {
  Future<List<PendingTask>> getPendingTasks({
    DateTime? from,
    DateTime? to,
    int? projectId,
  });
}

