import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/application/project_use_cases.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/infrastructure/project_repository_impl.dart';

final projectsControllerProvider =
    AsyncNotifierProvider<ProjectsController, List<Project>>(ProjectsController.new);

class ProjectsController extends AsyncNotifier<List<Project>> {
  ProjectRepository get _repository => ref.read(projectRepositoryProvider);
  GetProjectsUseCase get _getProjects => GetProjectsUseCase(_repository);

  @override
  Future<List<Project>> build() => _getProjects();

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_getProjects);
  }
}
