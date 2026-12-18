import 'storage_interface.dart';

class BhojanaStorageImplementation implements BhojanaStorage {
  final Map<String, String> _memoryStore = {};

  @override
  Future<void> init() async {
    BhojanaStorage.instance = this;
  }

  @override
  String? getString(String key) => _memoryStore[key];

  @override
  Future<bool> setString(String key, String value) async {
    _memoryStore[key] = value;
    return true;
  }

  @override
  int? getInt(String key) {
    final v = _memoryStore[key];
    return v != null ? int.tryParse(v) : null;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    _memoryStore[key] = value.toString();
    return true;
  }

  @override
  bool? getBool(String key) {
    final v = _memoryStore[key];
    return v != null ? (v == 'true') : null;
  }

  @override
  Future<bool> setBool(String key, bool value) async {
    _memoryStore[key] = value.toString();
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    _memoryStore.remove(key);
    return true;
  }

  @override
  Future<bool> clear() async {
    _memoryStore.clear();
    return true;
  }
}

Future<BhojanaStorage> getStorageInstance() async {
  final storage = BhojanaStorageImplementation();
  await storage.init();
  return storage;
}
