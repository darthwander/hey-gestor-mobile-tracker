import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/core/database/app_database.dart';
import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/infrastructure/project_datasources.dart';

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepositoryImpl(
    ProjectsRemoteDataSource(ref.watch(apiClientProvider)),
    ProjectsLocalDataSource(ref.watch(appDatabaseProvider)),
  );
});

class ProjectRepositoryImpl implements ProjectRepository {
  ProjectRepositoryImpl(this._remote, this._local);

  final ProjectsRemoteDataSource _remote;
  final ProjectsLocalDataSource _local;

  @override
  Future<List<Project>> getCachedProjects() => _local.getCachedProjects();

  @override
  Future<List<Project>> getProjects({int page = 1}) async {
    try {
      final projects = await _remote.getProjects(page: page);
      await _local.saveProjects(projects);
      return projects;
    } catch (_) {
      return _local.getCachedProjects();
    }
  }
}

