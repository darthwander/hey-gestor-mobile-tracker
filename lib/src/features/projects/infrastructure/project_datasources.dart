import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:hey_gestor_mobile_tracker/src/core/database/app_database.dart';
import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project.dart';

class ProjectsRemoteDataSource {
  const ProjectsRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<Project>> getProjects({int page = 1}) async {
    final response = await _client.dio.get<dynamic>(
      '/projects',
      queryParameters: {'page': page},
    );
    final payload = response.data;
    final list = payload is List
        ? payload
        : (payload is Map<String, dynamic> ? (payload['data'] as List? ?? const []) : const []);

    return list
        .whereType<Map<String, dynamic>>()
        .map(
          (json) => Project(
            id: (json['id'] ?? 0) as int,
            name: (json['name'] ?? json['title'] ?? '') as String,
            code: json['code'] as String?,
            isActive: (json['is_active'] ?? true) as bool,
          ),
        )
        .toList();
  }
}

class ProjectsLocalDataSource {
  const ProjectsLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<Project>> getCachedProjects() async {
    final db = await _database.instance();
    final rows = await db.query('projects_cache', orderBy: 'name ASC');
    return rows
        .map(
          (row) => Project(
            id: row['id'] as int,
            name: row['name'] as String,
            code: row['code'] as String?,
            isActive: (row['is_active'] as int) == 1,
          ),
        )
        .toList();
  }

  Future<void> saveProjects(List<Project> projects) async {
    final db = await _database.instance();
    final batch = db.batch();
    for (final project in projects) {
      batch.insert(
        'projects_cache',
        {
          'id': project.id,
          'name': project.name,
          'code': project.code,
          'is_active': project.isActive ? 1 : 0,
          'raw_json': jsonEncode({
            'id': project.id,
            'name': project.name,
            'code': project.code,
            'is_active': project.isActive,
          }),
          'updated_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}

