import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project_repository.dart';

class GetProjectsUseCase {
  const GetProjectsUseCase(this._repository);

  final ProjectRepository _repository;

  Future<List<Project>> call({int page = 1}) => _repository.getProjects(page: page);
}

