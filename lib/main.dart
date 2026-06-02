import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:language_translator_app/widget/default_options.dart';

import 'AppPages.dart';
import 'app_routes.dart';
import 'service/history_service.dart';
import 'service/storage_service.dart';


import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';



//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//
//   // Setup crash handlers
//   if (kReleaseMode) {
//     FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
//     PlatformDispatcher.instance.onError = (error, stack) {
//       FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
//       return true;
//     };
//   }
//
//   FlutterNativeSplash.preserve(widgetsBinding: WidgetsBinding.instance);
//   runApp(const TranslatorApp());
// }
//
// class TranslatorApp extends StatefulWidget {
//   const TranslatorApp({super.key});
//
//   @override
//   State<TranslatorApp> createState() => _TranslatorAppState();
// }
//
// class _TranslatorAppState extends State<TranslatorApp> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       try {
//         Get.put<StorageService>(await StorageService().init(), permanent: true);
//         Get.put<HistoryService>(await HistoryService().init(), permanent: true);
//         debugPrint("✓ Services ready");
//       } catch (e, stack) {
//         await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       }
//       FlutterNativeSplash.remove();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'MotherTongue Translator',
//       initialRoute: AppRoutes.splash,
//       getPages: AppPages.pages,
//     );
//   }
// }
///orginal code
// Future<void> main() async {
//   // WidgetsFlutterBinding.ensureInitialized();
//   // // await Firebase.initializeApp();
//   // FlutterNativeSplash.preserve(widgetsBinding: WidgetsBinding.instance);
//   WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
//   //Preserve native splash
//   FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
//   // _setupCrashHandlers();
//   // FlutterNativeSplash.remove();
//
//   runApp(const TranslatorApp());
// }

// void _setupCrashHandlers() {
//   // 1. Capture ALL Flutter framework errors (widget tree crashes, build errors, etc.)
//   FlutterError.onError = (errorDetails) {
//     // In production, send to Crashlytics as fatal errors
//     if (kReleaseMode) {
//       FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
//     } else {
//       // In debug, still print to console for development
//       FlutterError.dumpErrorToConsole(errorDetails);
//     }
//   };
//
//   // 2. Capture asynchronous errors (events that happen outside the widget tree)
//   PlatformDispatcher.instance.onError = (error, stack) {
//     if (kReleaseMode) {
//       FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
//     } else {
//       // Print to console for debugging
//       print('Uncaught async error: $error');
//       print('Stack trace: $stack');
//     }
//     return true; // Prevents the default error handling
//   };
//
//   // 3. OPTIONAL: For development, also capture non-fatal errors
//   if (!kReleaseMode) {
//     // This helps you identify issues before they reach production
//     FlutterError.onError = (errorDetails) {
//       FlutterError.dumpErrorToConsole(errorDetails);
//       // Optionally send non-fatal errors to Crashlytics during testing
//       // FirebaseCrashlytics.instance.recordFlutterError(errorDetails);
//     };
//   }
// }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterNativeSplash.preserve(
    widgetsBinding: WidgetsBinding.instance,
  );

  await Get.putAsync<StorageService>(
        () async => await StorageService().init(),
    permanent: true,
  );

  await Get.putAsync<HistoryService>(
        () async => await HistoryService().init(),
    permanent: true,
  );

  runApp(const TranslatorApp());

  FlutterNativeSplash.remove();
}

class TranslatorApp extends StatefulWidget {
  const TranslatorApp({super.key});

  @override
  State<TranslatorApp> createState() => _TranslatorAppState();
}

class _TranslatorAppState extends State<TranslatorApp> {
  @override
  void initState() {
    super.initState();
    // Initialize services AFTER first frame — this prevents iOS watchdog timeout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _initServices();
    });
  }

  Future<void> _initServices() async {
    // Init in background, don't block UI
    try {
      final storage = await StorageService().init();
      Get.put<StorageService>(storage, permanent: true);
      debugPrint("✓ StorageService ready");
    } catch (e) {
      debugPrint("StorageService failed: $e");
    }

    try {
      final history = await HistoryService().init();
      Get.put<HistoryService>(history, permanent: true);
      debugPrint("✓ HistoryService ready");
    } catch (e) {
      debugPrint("HistoryService failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MotherTongue Translator',
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:get/get.dart';
// import 'AppPages.dart';
// import 'app_routes.dart';
// import 'service/history_service.dart';
// import 'service/storage_service.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Preserve the native splash while services boot
//   FlutterNativeSplash.preserve(
//     widgetsBinding: WidgetsBinding.instance,
//   );
//
//   // Initialize services with individual error handling so one
//   // failing service does NOT prevent the app from launching
//   try {
//     final storage = await StorageService().init();
//     Get.put<StorageService>(storage, permanent: true);
//   } catch (e, st) {
//     debugPrint("StorageService init failed: $e\n$st");
//   }
//
//   try {
//     final history = await HistoryService().init();
//     Get.put<HistoryService>(history, permanent: true);
//   } catch (e, st) {
//     debugPrint("HistoryService init failed: $e\n$st");
//   }
//   runApp(const TranslatorApp());
// }
//
// class TranslatorApp extends StatelessWidget {
//   const TranslatorApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'MotherTongue Translator',
//       initialRoute: AppRoutes.splash,
//       getPages: AppPages.pages,
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:get/get.dart';
//
// import 'AppPages.dart';
// import 'app_routes.dart';
// import 'service/history_service.dart';
// import 'service/storage_service.dart';
//
// Future<void> main() async {
//   // Ensure Flutter is fully initialized before any plugin calls
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Preserve native splash until the app is ready
//   FlutterNativeSplash.preserve(
//     widgetsBinding: WidgetsBinding.instance,
//   );
//
//   // Initialize services safely with try/catch so iOS doesn't crash on second launch
//   try {
//     // Initialize StorageService (SharedPreferences)
//     await Get.putAsync<StorageService>(
//           () async => await StorageService().init(),
//       permanent: true,
//     );
//
//     // Initialize HistoryService (Hive)
//     await Get.putAsync<HistoryService>(
//           () async => await HistoryService().init(),
//       permanent: true,
//     );
//   } catch (e) {
//     debugPrint("Service initialization error: $e");
//     // App should still run even if a service fails to init
//   }
//
//   runApp(const TranslatorApp());
// }
//
// class TranslatorApp extends StatelessWidget {
//   const TranslatorApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'MotherTongue Translator',
//       initialRoute: AppRoutes.splash,
//       getPages: AppPages.pages,
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:get/get.dart';
//
// import 'AppPages.dart';
// import 'app_routes.dart';
// import 'service/history_service.dart';
// import 'service/storage_service.dart';
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:get/get.dart';
//
// import 'AppPages.dart';
// import 'app_routes.dart';
// import 'service/history_service.dart';
// import 'service/storage_service.dart';
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:get/get.dart';
//
// import 'AppPages.dart';
// import 'app_routes.dart';
// import 'service/history_service.dart';
// import 'service/storage_service.dart';

// Future<void> main() async {
//
//   WidgetsFlutterBinding.ensureInitialized();
//
//   FlutterNativeSplash.preserve(
//     widgetsBinding: WidgetsBinding.instance,
//   );
//
//   // Initialize HistoryService
//   await Get.putAsync<HistoryService>(
//         () async => await HistoryService().init(),
//     permanent: true,
//   );
//
//   // Initialize StorageService
//   await Get.putAsync<StorageService>(
//         () async => await StorageService().init(),
//     permanent: true,
//   );
//
//   runApp(const TranslatorApp());
// }
//
// class TranslatorApp extends StatelessWidget {
//   const TranslatorApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'MotherTongue Translator',
//
//       initialRoute: AppRoutes.splash,
//       getPages: AppPages.pages,
//     );
//   }
// }

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // FlutterNativeSplash.preserve(
//   //   widgetsBinding: WidgetsBinding.instance,
//   // );
//
//   runApp(const TranslatorApp());
// }
//
// class TranslatorApp extends StatelessWidget {
//   const TranslatorApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'MotherTongue Translator',
//
//       initialRoute: AppRoutes.splash,
//       getPages: AppPages.pages,
//
//       // initialBinding: InitialBinding(),
//
//       builder: (context, child) {
//
//         // Remove splash safely after first frame
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           // FlutterNativeSplash.remove();
//         });
//
//         return child!;
//       },
//     );
//   }
// }
// class InitialBinding extends Bindings {
//
//   @override
//   void dependencies() {
//
//     Get.putAsync<HistoryService>(
//           () async => await HistoryService().init(),
//       permanent: true,
//     );
//
//     Get.putAsync<StorageService>(
//           () async => await StorageService().init(),
//       permanent: true,
//     );
//   }
// }
// class InitialBinding extends Bindings {
//
//   @override
//   void dependencies() {
//
//     // Prevent duplicate registration
//     if (!Get.isRegistered<HistoryService>()) {
//       Get.putAsync<HistoryService>(
//             () async => await HistoryService().init(),
//         permanent: true,
//       );
//     }
//
//     if (!Get.isRegistered<StorageService>()) {
//       Get.putAsync<StorageService>(
//             () async => await StorageService().init(),
//         permanent: true,
//       );
//     }
//   }
// }

// Future<void> main() async {
//   // 1. Initialize Flutter binding and preserve native splash
//   final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
//   // FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
//
//   // 2. Initialize Hive (safe — has crash recovery built in)
//   await HistoryService.init();
//
//   // 3. Register StorageService exactly once as permanent singleton
//   if (!Get.isRegistered<StorageService>()) {
//     try {
//       await Get.putAsync<StorageService>(
//         () async => await StorageService().init(),
//         permanent: true,
//       );
//     } catch (e) {
//       debugPrint('StorageService init failed: $e — using fallback');
//       Get.put<StorageService>(StorageService(), permanent: true);
//     }
//   }
//
//   // 4. Launch app
//   runApp(const TranslatorApp());
// }
//
// class TranslatorApp extends StatelessWidget {
//   const TranslatorApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'MotherTongue Translator',
//       initialRoute: AppRoutes.splash,
//       getPages: AppPages.pages,
//     );
//   }
// }


