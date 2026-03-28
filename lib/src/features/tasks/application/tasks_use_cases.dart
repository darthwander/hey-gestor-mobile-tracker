import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/pending_task.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/tasks_repository.dart';

class GetPendingTasksUseCase {
  const GetPendingTasksUseCase(this._repository);

  final TasksRepository _repository;

  Future<List<PendingTask>> call({
    DateTime? from,
    DateTime? to,
    int? projectId,
  }) {
    return _repository.getPendingTasks(from: from, to: to, projectId: projectId);
  }
}

