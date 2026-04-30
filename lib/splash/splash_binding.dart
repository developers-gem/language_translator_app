import 'package:get/get.dart';
import 'package:language_translator_app/splash/splash_controller.dart';
// import 'package:my_translator/app/modules/splash/splash_controller.dart';

class SplashBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(() => SplashController());
  }
}