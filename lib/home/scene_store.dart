import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the last city, so the globe opens where the user left it.
abstract interface class SceneStore {
  Future<String?> load();
  Future<void> save(String id);
}

class PrefsSceneStore implements SceneStore {
  static const _key = 'scene';

  @override
  Future<String?> load() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> save(String id) async =>
      (await SharedPreferences.getInstance()).setString(_key, id);
}

/// For tests: keeps the value in memory.
class MemorySceneStore implements SceneStore {
  MemorySceneStore([this.value]);

  String? value;

  @override
  Future<String?> load() async => value;

  @override
  Future<void> save(String id) async => value = id;
}
