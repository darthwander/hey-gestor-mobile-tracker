import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project.dart';

abstract interface class ProjectRepository {
  Future<List<Project>> getProjects({int page = 1});
  Future<List<Project>> getCachedProjects();
}

