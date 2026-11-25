import 'package:shared_preferences/shared_preferences.dart';

import '../models/project_models.dart';

abstract interface class ProjectStorage {
  Future<AppsModel?> read();
  Future<void> write(AppsModel projects);
}

class SharedPreferencesProjectStorage implements ProjectStorage {
  static const _storageKey = 'gus.project-data.v1';

  @override
  Future<AppsModel?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_storageKey);
    return source == null ? null : AppsModel.decode(source);
  }

  @override
  Future<void> write(AppsModel projects) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_storageKey, projects.encode());
    if (!saved) throw StateError('Project data could not be saved');
  }
}

class MemoryProjectStorage implements ProjectStorage {
  AppsModel? _projects;

  @override
  Future<AppsModel?> read() async {
    final encoded = _projects?.encode();
    return encoded == null ? null : AppsModel.decode(encoded);
  }

  @override
  Future<void> write(AppsModel projects) async {
    _projects = AppsModel.decode(projects.encode());
  }
}
