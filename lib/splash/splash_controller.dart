import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:async';
import '../app_routes.dart';
import '../service/storage_service.dart';

class SplashController extends GetxController {

  final opacity = 0.0.obs;
  final isLoggedIn = false.obs;
  final isReady = false.obs;
  final StorageService _storage = StorageService();

  @override
  void onInit() {
    super.onInit();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startAnimation();
    _navigateNext();

  }

  Future<void> _startAnimation() async {
    Future.delayed(const Duration(milliseconds: 300), () {
      opacity.value = 1.0;
    });
  }


  Future<void> _navigateNext() async {
    // 1. Wait for 2-3 seconds for branding
    await Future.delayed(const Duration(seconds: 3));

    // 2. Check if user is logged in
    bool loggedIn = await _storage.isLoggedIn();

    if(loggedIn) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      print("Navigation sequence started...");
      await Future.delayed(Duration(seconds: 3));
      print("Attempting to go to login...");
      Get.offAllNamed(AppRoutes.signup);
      //Get.offAllNamed(AppRoutes.login);
    }

    await Future.delayed(const Duration(seconds: 2));

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  }

}
