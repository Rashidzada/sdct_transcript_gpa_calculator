import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_constants.dart';

class AppStorage {
  AppStorage._();

  static final AppStorage instance = AppStorage._();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(AppConstants.settingsBox),
      Hive.openBox<String>(AppConstants.templatesBox),
      Hive.openBox<String>(AppConstants.historyBox),
      Hive.openBox<String>(AppConstants.draftsBox),
    ]);
    _initialized = true;
  }

  Box<String> box(String name) => Hive.box<String>(name);
}

