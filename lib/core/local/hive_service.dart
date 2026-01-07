import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String authBox = 'authBox_v2';
  static const String recipeBox = 'recipeBox_v2';
  static const String wishlistBox = 'wishlistBox_v2';

  Future<void> init() async {
    await Hive.initFlutter();
  }

  Future<void> openBoxes() async {
    await Hive.openBox(authBox);
    await Hive.openBox(recipeBox);
    await Hive.openBox(wishlistBox);
  }

  Future<void> put(String boxName, String key, dynamic value) async {
    final box = Hive.box(boxName);
    await box.put(key, value);
  }

  dynamic get(String boxName, String key, {dynamic defaultValue}) {
    final box = Hive.box(boxName);
    return box.get(key, defaultValue: defaultValue);
  }

  Future<void> delete(String boxName, String key) async {
    final box = Hive.box(boxName);
    await box.delete(key);
  }

  Future<void> clear(String boxName) async {
    final box = Hive.box(boxName);
    await box.clear();
  }
}
