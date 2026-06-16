import 'package:hive/hive.dart';

import '../models/location_model.dart';

class StorageService {
  static const String _boxName = 'locations';
  static Box<LocationModel>? _box;

  static Future<void> init({String? hivePath}) async {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(LocationModelAdapter());
    }
    if (hivePath != null) {
      Hive.init(hivePath);
    }
    if (Hive.isBoxOpen(_boxName)) {
      _box = Hive.box<LocationModel>(_boxName);
    } else {
      _box = await Hive.openBox<LocationModel>(_boxName);
    }
  }

  static Future<void> saveLocation(LocationModel location) async {
    await _box?.add(location);
  }

  static List<LocationModel> getAllLocations() {
    final values = _box?.values.toList() ?? [];
    return values.reversed.toList();
  }

  static Future<void> clearAll() async {
    await _box?.clear();
  }

  static int get count => _box?.length ?? 0;
}
