import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';

class StorageService extends GetxService {
  late Box _box;
  static const String _boxName = 'app_storage';

  Future<StorageService> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
    return this;
  }

  Future<void> setString(String key, String value) => _box.put(key, value);

  String? getString(String key) => _box.get(key) as String?;

  Future<void> setBool(String key, bool value) => _box.put(key, value);

  bool? getBool(String key) => _box.get(key) as bool?;

  Future<void> setInt(String key, int value) => _box.put(key, value);

  int? getInt(String key) => _box.get(key) as int?;

  Future<void> remove(String key) => _box.delete(key);

  Future<int> clearAll() => _box.clear();

  bool containsKey(String key) => _box.containsKey(key);
}
