import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import '../app_routes.dart';
import '../service/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
// import '../../../services/storage_service.dart';
// import '../../../routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
class SplashController extends GetxController {
  final opacity = 0.0.obs;

  @override
  void onReady() async {
    super.onReady();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Fade in animation

    _startAnimation();

    _navigateNext();
    // await Future.delayed(const Duration(milliseconds: 100));
    // opacity.value = 1.0;
    //
    // FlutterNativeSplash.remove();
    // // Wait and navigate
    // await Future.delayed(const Duration(milliseconds: 1500));
    //
    //
    // final isLoggedIn = await _isLoggedIn();
    //
    // // Fade out and navigate
    // opacity.value = 0.0;
    // await Future.delayed(const Duration(milliseconds: 300));
    //
    // Get.offAllNamed(
    //   isLoggedIn ? AppRoutes.home : AppRoutes.login,
    //   // transition: Transition.fadeIn,
    //   // : const Duration(milliseconds: 400),
    // );
  }

  Future<void> _startAnimation() async {
    FlutterNativeSplash.remove();
    Future.delayed(const Duration(milliseconds: 300), () {
      opacity.value = 1.0;
    });
  }

  Future<void> _navigateNext() async {
    // 2. Trigger your Flutter fade-in animation
    // opacity.value = 1.0;

    await Future.delayed(const Duration(seconds: 3));
    // Wait and navigate
    // await Future.delayed(const Duration(milliseconds: 1500));

    final isLoggedIn = await _isLoggedIn();

    // Fade out and navigate
    // opacity.value = 0.0;
    await Future.delayed(const Duration(milliseconds: 300));

    Get.offAllNamed(
      isLoggedIn ? AppRoutes.home : AppRoutes.login,
      // transition: Transition.fadeIn,
      // : const Duration(milliseconds: 400),
    );
    // bool loggedIn = await _storage.isLoggedIn();
    //
    // if(loggedIn) {
    //   Get.offAllNamed(AppRoutes.dashboard);
    // } else {
    //   print("Navigation sequence started...");
    //   await Future.delayed(Duration(seconds: 3));
    //   print("Attempting to go to login...");
    //   // Get.offAllNamed(AppRoutes.signup);
    //   Get.offAllNamed(AppRoutes.LOGIN);
    //
    //
    // }
    await Future.delayed(const Duration(seconds: 2));
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  Future<bool> _isLoggedIn() async {
    try {
      if (Get.isRegistered<StorageService>()) {
        final storage = Get.find<StorageService>();

        final isLoggedIn = await storage.isLoggedIn();
        // Get device token from preferences
        final deviceToken = await storage.getAuthToken();

        return isLoggedIn &&
            deviceToken != null &&
            deviceToken.isNotEmpty;
      }
      return false;
    } catch (e) {
      debugPrint('Splash Error: $e');
      return false;
    }
  }
  // Future<bool> _isLoggedIn() async {
  //   try {
  //     if (Get.isRegistered<StorageService>()) {
  //       return await Get.find<StorageService>().isLoggedIn();
  //     }
  //     return false;
  //   } catch (e) {
  //     return false;
  //   }
  // }
}



// class SplashController extends GetxController {
//   final opacity = 0.0.obs;
//   @override
//   void onReady() {
//     super.onReady();
//     _initialize();
//   }
//   Future<void> _initialize() async {
//     // Small delay for splash visibility
//     await Future.delayed(const Duration(milliseconds: 1500));
//     // Remove splash screen
//     FlutterNativeSplash.remove();
//     // Check login status
//     final isLoggedIn = await _isLoggedIn();
//
//     // Navigate
//     Get.offAllNamed(isLoggedIn ? AppRoutes.home : AppRoutes.login);
//   }
//
//   Future<bool> _isLoggedIn() async {
//     try {
//       if (Get.isRegistered<StorageService>()) {
//         return await Get.find<StorageService>().isLoggedIn();
//       }
//       return false;
//     } catch (e) {
//       debugPrint("Login check error: $e");
//       return false;
//     }
//   }
// }

// class SplashController extends GetxController {
//   bool _splashRemoved = false;
//   bool _navigated = false;
//
//   @override
//   void onInit() {
//     super.onInit();
//     _initializeApp();
//   }
//
//   void _removeSplashSafely() {
//     if (_splashRemoved) return;
//     try {
//       FlutterNativeSplash.remove();
//     } catch (e, stack) {
//       debugPrint("FlutterNativeSplash.remove error: $e");
//       FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//     }
//     _splashRemoved = true;
//   }
//
//   Future<void> _initializeApp() async {
//     try {
//       // Set UI mode safely
//       try {
//         await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//       } catch (e) {
//         debugPrint("SystemChrome error: $e");
//       }
//
//       // Minimal delay for splash screen visibility
//       await Future.delayed(const Duration(milliseconds: 500));
//
//       // Check login status safely
//       final bool loggedIn = await _checkLoginStatus();
//
//       // Remove splash before navigation
//       _removeSplashSafely();
//
//       // Navigate after a short frame to ensure smooth transition
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         _navigate(loggedIn);
//       });
//
//     } catch (e, stack) {
//       debugPrint("Splash init error: $e\n$stack");
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       _removeSplashSafely();
//       _navigate(false); // Fallback to login
//     }
//   }
//
//   Future<bool> _checkLoginStatus() async {
//     try {
//       // Wait for services to be registered
//       await Future.delayed(const Duration(milliseconds: 50));
//
//       if (Get.isRegistered<StorageService>()) {
//         final storage = Get.find<StorageService>();
//         return await storage.isLoggedIn();
//       } else {
//         debugPrint("StorageService not registered yet");
//         return false;
//       }
//     } catch (e, stack) {
//       debugPrint("isLoggedIn check failed: $e");
//       // await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       return false;
//     }
//   }
//
//   void _navigate(bool loggedIn) {
//     if (_navigated) return;
//     _navigated = true;
//
//     try {
//       if (loggedIn) {
//         Get.offAllNamed(AppRoutes.home);
//       } else {
//         Get.offAllNamed(AppRoutes.login);
//       }
//     } catch (e, stack) {
//       debugPrint("Navigation error: $e");
//       // FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       // Fallback navigation
//       Get.offAllNamed(AppRoutes.login);
//     }
//   }
//
//   @override
//   void onClose() {
//     // Ensure splash is removed if controller closes
//     _removeSplashSafely();
//     super.onClose();
//   }
// }

//
// class SplashController extends GetxController {
//   final opacity = 0.0.obs;
//
//   bool _splashRemoved = false;
//   bool _navigated = false;
//
//   @override
//   void onInit() {
//     super.onInit();
//     // Remove native splash IMMEDIATELY when this controller mounts.
//     // Do not delay this — the native splash hanging is what causes
//     // the white screen issue on iOS second launch.
//     _removeSplashSafely();
//     _initializeApp();
//   }
//
//   void _removeSplashSafely() {
//     if (_splashRemoved) return;
//     try {
//       FlutterNativeSplash.remove();
//     } catch (e) {
//       debugPrint("FlutterNativeSplash.remove error: $e");
//     }
//     _splashRemoved = true;
//   }
//
//   Future<void> _initializeApp() async {
//     try {
//       // Set UI mode (don't await on this — it can hang on some iOS versions)
//       SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//       // Fade in animation
//       // await Future.delayed(const Duration(milliseconds: 100));
//       // opacity.value = 1.0;
//       // Show splash UI for a brief moment (don't make this too long)
//       await Future.delayed(const Duration(milliseconds: 600));
//       //Check login status SAFELY
//       bool loggedIn = false;
//       try {
//         if(Get.isRegistered<StorageService>()) {
//           final storage = Get.find<StorageService>();
//           loggedIn = await storage.isLoggedIn();
//         }
//       } catch (e) {
//         debugPrint("isLoggedIn check failed: $e");
//         loggedIn = false;
//       }
//       _navigate(loggedIn);
//     } catch (e, st) {
//       debugPrint("Splash init error: $e\n$st");
//       _navigate(false); // Fallback to login
//     }
//   }
//
//   void _navigate(bool loggedIn) {
//     if (_navigated) return;
//     _navigated = true;
//     if (loggedIn) {
//       Get.offAllNamed(AppRoutes.home);
//     } else {
//       Get.offAllNamed(AppRoutes.login);
//     }
//   }
// }


// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:get/get.dart';
//
// import '../app_routes.dart';
// import '../service/storage_service.dart';
//
// class SplashController extends GetxController {
//   // Animation opacity
//   final opacity = 0.0.obs;
//
//   // Storage service
//   StorageService? _storage;
//
//   // Flag to prevent double-removal of native splash (causes iOS crash)
//   bool _splashRemoved = false;
//
//   @override
//   void onInit() {
//     super.onInit();
//     _initializeApp();
//   }
//
//   /// Safely remove native splash only once.
//   /// Calling FlutterNativeSplash.remove() twice on iOS can crash the app.
//   void _removeSplashSafely() {
//     if (!_splashRemoved) {
//       try {
//         FlutterNativeSplash.remove();
//       } catch (e) {
//         debugPrint("Splash remove error: $e");
//       }
//       _splashRemoved = true;
//     }
//   }
//
//   Future<void> _initializeApp() async {
//     try {
//       // Hide system UI during splash
//       await SystemChrome.setEnabledSystemUIMode(
//         SystemUiMode.immersiveSticky,
//       );
//
//       // Get initialized storage service (safe lookup)
//       if (Get.isRegistered<StorageService>()) {
//         _storage = Get.find<StorageService>();
//
//       }
//
//       // Small delay for smooth UI build
//       await Future.delayed(const Duration(milliseconds: 500));
//
//       // Remove native splash (only once)
//       _removeSplashSafely();
//
//       // Start fade animation
//       opacity.value = 1.0;
//
//       // Splash screen duration
//       await Future.delayed(const Duration(seconds: 2));
//
//       // Check login status (default to false if service unavailable)
//       bool loggedIn = false;
//       if (_storage != null) {
//         loggedIn = await _storage!.isLoggedIn();
//       }
//
//       // Restore normal UI mode BEFORE navigation
//       await SystemChrome.setEnabledSystemUIMode(
//         SystemUiMode.edgeToEdge,
//       );
//
//       // Navigate
//       if (loggedIn) {
//         Get.offAllNamed(AppRoutes.home);
//       } else {
//         Get.offAllNamed(AppRoutes.login);
//       }
//     } catch (e) {
//       debugPrint("Splash Error: $e");
//
//       // Ensure splash is removed even on error
//       _removeSplashSafely();
//
//       // Restore UI mode
//       try {
//         await SystemChrome.setEnabledSystemUIMode(
//           SystemUiMode.edgeToEdge,
//         );
//       } catch (_) {}
//
//       // Fallback navigation
//       Get.offAllNamed(AppRoutes.login);
//     }
//   }
// }
// import 'package:flutter/services.dart';
// // import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:get/get.dart';
// import 'dart:async';
// import '../app_routes.dart';
// import '../service/storage_service.dart';
// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_native_splash/flutter_native_splash.dart';
// import 'package:get/get.dart';
//
// import '../app_routes.dart';
// import '../service/storage_service.dart';
//
// class SplashController extends GetxController {
//   // Animation opacity
//   final opacity = 0.0.obs;
//
//   // Storage service
//   late final StorageService _storage;
//
//   @override
//   void onInit() {
//     super.onInit();
//
//     _initializeApp();
//   }
//
//   Future<void> _initializeApp() async {
//     try {
//       // Hide system UI during splash
//       SystemChrome.setEnabledSystemUIMode(
//         SystemUiMode.immersiveSticky,
//       );
//
//       // Get initialized storage service
//       _storage = Get.find<StorageService>();
//
//       // Small delay for smooth UI build
//       await Future.delayed(
//         const Duration(milliseconds: 500),
//       );
//
//       // Remove native splash
//       FlutterNativeSplash.remove();
//
//       // Start fade animation
//       opacity.value = 1.0;
//
//       // Splash screen duration
//       await Future.delayed(
//         const Duration(seconds: 2),
//       );
//
//       // Check login status
//       bool loggedIn = await _storage.isLoggedIn();
//
//       // Navigate
//       if (loggedIn) {
//         Get.offAllNamed(AppRoutes.home);
//       } else {
//         Get.offAllNamed(AppRoutes.login);
//       }
//
//       // Restore normal UI mode
//       SystemChrome.setEnabledSystemUIMode(
//         SystemUiMode.edgeToEdge,
//       );
//     } catch (e) {
//       debugPrint("Splash Error: $e");
//
//       // Remove splash even if error occurs
//       FlutterNativeSplash.remove();
//
//       // Fallback navigation
//       Get.offAllNamed(AppRoutes.login);
//     }
//   }
// }
// class SplashController extends GetxController {
//
//   final opacity = 0.0.obs;
//   final isLoggedIn = false.obs;
//   final isReady = false.obs;
//   final StorageService _storage = StorageService();
//
//   @override
//   void onInit() {
//     super.onInit();
//
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//     _startAnimation();
//     _navigateNext();
//   }
//
//   Future<void> _startAnimation() async {
//     FlutterNativeSplash.remove();
//
//     Future.delayed(const Duration(milliseconds: 300), () {
//       opacity.value = 1.0;
//     });
//
//   }
//
//   Future<void> _navigateNext() async {
//     await Future.delayed(const Duration(seconds: 3));
//     bool loggedIn = await _storage.isLoggedIn();
//
//     if(loggedIn) {
//       Get.offAllNamed(AppRoutes.home);
//     } else {
//       print("Navigation sequence started...");
//       await Future.delayed(Duration(seconds: 3));
//       print("Attempting to go to login...");
//       // Get.offAllNamed(AppRoutes.signup);
//       Get.offAllNamed(AppRoutes.login);
//     }
//     await Future.delayed(const Duration(seconds: 2));
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//   }
//
// }
