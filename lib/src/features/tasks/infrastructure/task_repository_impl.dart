import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/pending_task.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/tasks_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/infrastructure/task_remote_datasource.dart';

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return TasksRepositoryImpl(TaskRemoteDataSource(ref.watch(apiClientProvider)));
});

class TasksRepositoryImpl implements TasksRepository {
  TasksRepositoryImpl(this._remote);

  final TaskRemoteDataSource _remote;

  @override
  Future<List<PendingTask>> getPendingTasks({
    DateTime? from,
    DateTime? to,
    int? projectId,
  }) {
    return _remote.getPendingTasks(from: from, to: to, projectId: projectId);
  }
}
