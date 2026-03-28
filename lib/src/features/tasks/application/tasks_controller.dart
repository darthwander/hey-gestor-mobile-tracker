import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/pending_task.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/tasks_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/application/tasks_use_cases.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/infrastructure/task_repository_impl.dart';

final tasksControllerProvider =
    AsyncNotifierProvider<TasksController, List<PendingTask>>(TasksController.new);

class TasksController extends AsyncNotifier<List<PendingTask>> {
  TasksRepository get _repository => ref.read(tasksRepositoryProvider);
  GetPendingTasksUseCase get _getTasks => GetPendingTasksUseCase(_repository);

  @override
  Future<List<PendingTask>> build() => _getTasks();

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_getTasks);
  }
}
