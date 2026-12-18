// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'storage_interface.dart';

class BhojanaStorageImplementation implements BhojanaStorage {
  @override
  Future<void> init() async {
    BhojanaStorage.instance = this;
  }

  @override
  String? getString(String key) => html.window.localStorage[key];

  @override
  Future<bool> setString(String key, String value) async {
    html.window.localStorage[key] = value;
    return true;
  }

  @override
  int? getInt(String key) {
    final v = html.window.localStorage[key];
    return v != null ? int.tryParse(v) : null;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    html.window.localStorage[key] = value.toString();
    return true;
  }

  @override
  bool? getBool(String key) {
    final v = html.window.localStorage[key];
    return v != null ? (v == 'true') : null;
  }

  @override
  Future<bool> setBool(String key, bool value) async {
    html.window.localStorage[key] = value.toString();
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    html.window.localStorage.remove(key);
    return true;
  }

  @override
  Future<bool> clear() async {
    html.window.localStorage.clear();
    return true;
  }
}

Future<BhojanaStorage> getStorageInstance() async {
  final storage = BhojanaStorageImplementation();
  await storage.init();
  return storage;
}
