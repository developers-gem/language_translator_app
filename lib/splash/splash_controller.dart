import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import '../app_routes.dart';
import '../payment/subscription_controller.dart';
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

  final StorageService _storage = Get.find<StorageService>();

  final SubscriptionController _subscriptionController=Get.put(SubscriptionController());
  @override
  void onReady() async {
    super.onReady();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    //Fade in animation
    _startAnimation();
    _navigateNext();
  }

  Future<void> _startAnimation() async {
    FlutterNativeSplash.remove();
    Future.delayed(const Duration(milliseconds: 300), () {
      opacity.value = 1.0;
    });
  }

  Future<void> _navigateNext() async {
    //Trigger your Flutter fade-in animation
    await Future.delayed(const Duration(seconds: 3));
    //Wait and navigate
    //await Future.delayed(const Duration(milliseconds: 1500));
    final isLoggedIn = await _isLoggedIn();
    //Fade out and navigate
    //opacity.value = 0.0;
    await Future.delayed(const Duration(milliseconds: 300));

    if (isLoggedIn) {
      // Load cached premium status

      if (Platform.isIOS) {
        final isPremium = await _storage.getUserPremiumStatus();

        Get.find<SubscriptionController>().isPremium.value = isPremium!;

        // Sync in background
        Future.microtask(() async {
          await _subscriptionController.syncSubscriptionWithBackend();
        });
      }
    }

    Get.offAllNamed(
      isLoggedIn ? AppRoutes.home : AppRoutes.login,
      // transition: Transition.fadeIn,
      //:const Duration(milliseconds: 400),
    );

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

        return isLoggedIn && deviceToken != null && deviceToken.isNotEmpty;
      }
      return false;
    } catch (e) {
      debugPrint('Splash Error: $e');
      return false;
    }
  }
}
