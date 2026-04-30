import 'package:hive_flutter/hive_flutter.dart';

class HistoryService {
  static const String boxName = "translation_history";

  // Initialize Hive for the app
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxName);
  }

  // Save a translation
  static Future<void> saveTranslation({
    required String source,
    required String target,
    required String sl,
    required String tl,
  }) async {
    var box = Hive.box(boxName);

    Map<String, dynamic> data = {
      "source": source,
      "target": target,
      "sl": sl,
      "tl": tl,
      "time": DateTime.now().toString(),
    };

    // Add to start of the list (using key to keep it simple)
    await box.add(data);
  }

  // Delete a single item
  static Future<void> deleteItem(int index) async {
    await Hive.box(boxName).deleteAt(index);
  }

  // Clear everything (Great for Premium feature)
  static Future<void> clearAll() async {
    await Hive.box(boxName).clear();
  }
}