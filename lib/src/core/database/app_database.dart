import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:hey_gestor_mobile_tracker/src/core/constants/app_constants.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

class AppDatabase {
  Database? _database;

  Future<Database> instance() async {
    if (_database != null) return _database!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, AppConstants.dbName);
    _database = await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE session_cache(
            user_id INTEGER PRIMARY KEY,
            name TEXT,
            email TEXT,
            fetched_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE projects_cache(
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            code TEXT,
            is_active INTEGER NOT NULL DEFAULT 1,
            raw_json TEXT,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE work_logs_local(
            local_id TEXT PRIMARY KEY,
            remote_id INTEGER,
            user_id INTEGER,
            project_id INTEGER NOT NULL,
            project_name TEXT,
            title TEXT NOT NULL,
            description TEXT,
            work_date TEXT NOT NULL,
            started_at TEXT NOT NULL,
            ended_at TEXT NOT NULL,
            duration_seconds INTEGER NOT NULL,
            billed_minutes INTEGER,
            url TEXT,
            external_source TEXT,
            external_id TEXT,
            sync_status TEXT NOT NULL,
            last_error TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE sync_queue(
            id TEXT PRIMARY KEY,
            work_log_local_id TEXT NOT NULL,
            operation TEXT NOT NULL,
            payload_json TEXT,
            status TEXT NOT NULL,
            retry_count INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE export_metadata(
            id TEXT PRIMARY KEY,
            format TEXT NOT NULL,
            exported_at TEXT NOT NULL,
            item_count INTEGER NOT NULL,
            file_path TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }
}

