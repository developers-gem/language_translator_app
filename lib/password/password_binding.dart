import 'package:get/get.dart';
import 'package:language_translator_app/password/password_controller.dart';
// import 'package:my_translator/app/modules/password/password_controller.dart';

class PasswordBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PasswordController>(() => PasswordController());
  }
}