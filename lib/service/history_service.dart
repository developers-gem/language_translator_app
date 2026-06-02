import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';


// class HistoryService extends GetxService {
//   static const String boxName = "translation_history";
//
//   Box? _box;
//   Future<HistoryService> init() async {
//     try {
//       await FirebaseCrashlytics.instance.log('HistoryService.init() started');
//
//       await Hive.initFlutter();
//
//       if (Hive.isBoxOpen(boxName)) {
//         _box = Hive.box(boxName);
//       } else {
//         _box = await Hive.openBox(boxName);
//       }
//
//       await FirebaseCrashlytics.instance.log('HistoryService.init() completed');
//       await FirebaseCrashlytics.instance.setCustomKey('hive_box_open', true);
//
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.log('HistoryService.init() failed: $e');
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//
//       // Recovery attempt
//       try {
//         await Hive.deleteBoxFromDisk(boxName);
//         _box = await Hive.openBox(boxName);
//         await FirebaseCrashlytics.instance.log('Hive box recovered successfully');
//       } catch (e2, stack2) {
//         await FirebaseCrashlytics.instance.recordError(e2, stack2, fatal: false);
//         _box = null;
//       }
//     }
//     return this;
//   }
//
//   Box? get _safeBox {
//     try {
//       if (_box != null && _box!.isOpen) return _box;
//       if (Hive.isBoxOpen(boxName)) return Hive.box(boxName);
//       return null;
//     } catch (e, stack) {
//       FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       return null;
//     }
//   }
//
//   Future<void> saveTranslation({
//     required String source,
//     required String target,
//     required String sl,
//     required String tl,
//   }) async {
//     final box = _safeBox;
//     if (box == null) {
//       await FirebaseCrashlytics.instance.log('Cannot save translation: box is null');
//       return;
//     }
//
//     final data = {
//       "source": source,
//       "target": target,
//       "sl": sl,
//       "tl": tl,
//       "time": DateTime.now().toString(),
//     };
//
//     try {
//       await box.add(data);
//       await FirebaseCrashlytics.instance.log('Translation saved successfully');
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       debugPrint("Save translation error: $e");
//     }
//   }
//
//   List<dynamic> getAll() {
//     try {
//       final box = _safeBox;
//       if (box == null) return [];
//       return box.values.toList();
//     } catch (e, stack) {
//       FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       return [];
//     }
//   }
//
//   Future<void> deleteItem(int index) async {
//     final box = _safeBox;
//     if (box == null) return;
//
//     try {
//       await box.deleteAt(index);
//       await FirebaseCrashlytics.instance.log('Deleted item at index: $index');
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       debugPrint("Delete item error: $e");
//     }
//   }
//
//   Future<void> clearAll() async {
//     final box = _safeBox;
//     if (box == null) return;
//
//     try {
//       await box.clear();
//       await FirebaseCrashlytics.instance.log('All history cleared');
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       debugPrint("Clear all error: $e");
//     }
//   }
//
//   @override
//   void onClose() {
//     super.onClose();
//   }
// }
///oriinal code
// class HistoryService extends GetxService {
//   static const String boxName = "translation_history";
//
//   Box? _box;
//
//   /// Initialize Hive and open the translation history box.
//   /// Safe to call multiple times — handles iOS second-launch correctly.
//   Future<HistoryService> init() async {
//     try {
//       // Hive.initFlutter() is idempotent — safe to call on every launch.
//       // The previous check using isAdapterRegistered(0) was incorrect logic
//       // and caused crashes on iOS during second launch.
//       await Hive.initFlutter();
//
//       // Open the box only if it isn't already open
//       if (Hive.isBoxOpen(boxName)) {
//         _box = Hive.box(boxName);
//       } else {
//         _box = await Hive.openBox(boxName);
//       }
//     } catch (e) {
//       debugPrint("Hive init failed: $e. Attempting recovery...");
//       // Recovery: if the box is corrupted, delete and recreate it
//       try {
//         await Hive.deleteBoxFromDisk(boxName);
//         _box = await Hive.openBox(boxName);
//         debugPrint("Hive box recreated successfully.");
//       } catch (e2) {
//         debugPrint("Critical Hive error: $e2");
//         _box = null;
//       }
//     }
//     return this;
//   }
//
//   /// Get the box safely. Returns null if not initialized.
//   Box? get _safeBox {
//     if (_box != null && _box!.isOpen) {
//       return _box;
//     }
//     if (Hive.isBoxOpen(boxName)) {
//       return Hive.box(boxName);
//     }
//     return null;
//   }
//
//   /// Save a translation to history.
//   Future<void> saveTranslation({
//     required String source,
//     required String target,
//     required String sl,
//     required String tl,
//   }) async {
//     final box = _safeBox;
//     if (box == null) {
//       debugPrint("Cannot save translation: box not available");
//       return;
//     }
//
//     final Map<String, dynamic> data = {
//       "source": source,
//       "target": target,
//       "sl": sl,
//       "tl": tl,
//       "time": DateTime.now().toString(),
//     };
//
//     try {
//       await box.add(data);
//     } catch (e) {
//       debugPrint("Save translation error: $e");
//     }
//   }
//
//   /// Get all saved translations.
//   List<dynamic> getAll() {
//     final box = _safeBox;
//     if (box == null) return [];
//     return box.values.toList();
//   }
//
//   /// Delete a single item by index.
//   Future<void> deleteItem(int index) async {
//     final box = _safeBox;
//     if (box == null) return;
//     try {
//       await box.deleteAt(index);
//     } catch (e) {
//       debugPrint("Delete item error: $e");
//     }
//   }
//
//   /// Clear all history (great for Premium feature).
//   Future<void> clearAll() async {
//     final box = _safeBox;
//     if (box == null) return;
//     try {
//       await box.clear();
//     } catch (e) {
//       debugPrint("Clear all error: $e");
//     }
//   }
//
//   @override
//   void onClose() {
//     // Don't close the box here — let it stay open for app lifetime.
//     // Closing and reopening repeatedly is what caused iOS crashes.
//     super.onClose();
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HistoryService extends GetxService {
  static const String boxName = "translation_history";

  Box? _box;

  /// Initialize Hive and open the translation history box.
  /// Safe to call multiple times — handles iOS second-launch correctly.
  Future<HistoryService> init() async {
    try {
      // Hive.initFlutter() is idempotent — safe to call on every launch.
      // The previous check using isAdapterRegistered(0) was incorrect logic
      // and caused crashes on iOS during second launch.
      await Hive.initFlutter();

      // Open the box only if it isn't already open
      if (Hive.isBoxOpen(boxName)) {
        _box = Hive.box(boxName);
      } else {
        _box = await Hive.openBox(boxName);
      }
    } catch (e) {
      debugPrint("Hive init failed: $e. Attempting recovery...");
      // Recovery: if the box is corrupted, delete and recreate it
      try {
        await Hive.deleteBoxFromDisk(boxName);
        _box = await Hive.openBox(boxName);
        debugPrint("Hive box recreated successfully.");
      } catch (e2) {
        debugPrint("Critical Hive error: $e2");
        _box = null;
      }
    }
    return this;
  }

  /// Get the box safely. Returns null if not initialized.
  Box? get _safeBox {
    if (_box != null && _box!.isOpen) {
      return _box;
    }
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box(boxName);
    }
    return null;
  }

  /// Save a translation to history.
  Future<void> saveTranslation({
    required String source,
    required String target,
    required String sl,
    required String tl,
  }) async {
    final box = _safeBox;
    if (box == null) {
      debugPrint("Cannot save translation: box not available");
      return;
    }

    final Map<String, dynamic> data = {
      "source": source,
      "target": target,
      "sl": sl,
      "tl": tl,
      "time": DateTime.now().toString(),
    };

    try {
      await box.add(data);
    } catch (e) {
      debugPrint("Save translation error: $e");
    }
  }

  /// Get all saved translations.
  List<dynamic> getAll() {
    final box = _safeBox;
    if (box == null) return [];
    return box.values.toList();
  }

  /// Delete a single item by index.
  Future<void> deleteItem(int index) async {
    final box = _safeBox;
    if (box == null) return;
    try {
      await box.deleteAt(index);
    } catch (e) {
      debugPrint("Delete item error: $e");
    }
  }

  /// Clear all history (great for Premium feature).
  Future<void> clearAll() async {
    final box = _safeBox;
    if (box == null) return;
    try {
      await box.clear();
    } catch (e) {
      debugPrint("Clear all error: $e");
    }
  }

  @override
  void onClose() {
    // Don't close the box here — let it stay open for app lifetime.
    // Closing and reopening repeatedly is what caused iOS crashes.
    super.onClose();
  }
}
// import 'package:flutter/foundation.dart';
// import 'package:get/get_state_manager/src/rx_flutter/rx_disposable.dart';
// import 'package:hive_flutter/hive_flutter.dart';


// class HistoryService extends GetxService {
//   static const String boxName = "translation_history";
//   Future<HistoryService> init() async {
//
//     // Prevent duplicate Hive init
//     if (!Hive.isAdapterRegistered(0)) {
//       await Hive.initFlutter();
//     }
//
//     // Prevent reopening same box
//     if (!Hive.isBoxOpen(boxName)) {
//       await Hive.openBox(boxName);
//     }
//
//     return this;
//   }
//
//   static Future<void> saveTranslation({
//     required String source,
//     required String target,
//     required String sl,
//     required String tl,
//   }) async {
//     var box = Hive.box(boxName);
//
//     Map<String, dynamic> data = {
//       "source": source,
//       "target": target,
//       "sl": sl,
//       "tl": tl,
//       "time": DateTime.now().toString(),
//     };
//
//     // Add to start of the list (using key to keep it simple)
//     await box.add(data);
//   }
//
//   // Delete a single item
//   static Future<void> deleteItem(int index) async {
//     await Hive.box(boxName).deleteAt(index);
//   }
//
//   // Clear everything (Great for Premium feature)
//   static Future<void> clearAll() async {
//     await Hive.box(boxName).clear();
//   }
//
//
// }
// class HistoryService {
//   static const String boxName = "translation_history";
//
//   // Initialize Hive for the app (safe to call multiple times)
//   static Future<void> init() async {
//     try {
//       await Hive.initFlutter();
//       if (!Hive.isBoxOpen(boxName)) {
//         await Hive.openBox(boxName);
//       }
//     } catch (e) {
//       debugPrint("Hive initialization failed: $e. Recreating box...");
//       try {
//         await Hive.deleteBoxFromDisk(boxName);
//         await Hive.openBox(boxName);
//         debugPrint("Hive box recreated successfully.");
//       } catch (e2) {
//         debugPrint("Critical Hive error: $e2");
//       }
//     }
//   }
//
//   // Save a translation
//   static Future<void> saveTranslation({
//     required String source,
//     required String target,
//     required String sl,
//     required String tl,
//   }) async {
//     var box = Hive.box(boxName);
//
//     Map<String, dynamic> data = {
//       "source": source,
//       "target": target,
//       "sl": sl,
//       "tl": tl,
//       "time": DateTime.now().toString(),
//     };
//
//     // Add to start of the list (using key to keep it simple)
//     await box.add(data);
//   }
//
//   // Delete a single item
//   static Future<void> deleteItem(int index) async {
//     await Hive.box(boxName).deleteAt(index);
//   }
//
//   // Clear everything (Great for Premium feature)
//   static Future<void> clearAll() async {
//     await Hive.box(boxName).clear();
//   }
// }