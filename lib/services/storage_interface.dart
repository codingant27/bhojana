abstract class BhojanaStorage {
  static BhojanaStorage? _instance;
  static BhojanaStorage get instance {
    if (_instance == null) {
      throw StateError('BhojanaStorage not initialized. Call initStorage() first.');
    }
    return _instance!;
  }
  static set instance(BhojanaStorage inst) => _instance = inst;

  Future<void> init();
  String? getString(String key);
  Future<bool> setString(String key, String value);
  int? getInt(String key);
  Future<bool> setInt(String key, int value);
  bool? getBool(String key);
  Future<bool> setBool(String key, bool value);
  Future<bool> remove(String key);
  Future<bool> clear();
}
