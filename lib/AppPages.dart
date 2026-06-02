import 'package:get/get.dart';
import 'package:language_translator_app/history.dart';
import 'package:language_translator_app/login_screen/login_controller.dart';
import 'package:language_translator_app/password/ForgotPasswordController.dart';
import 'package:language_translator_app/password/ForgotPasswordView.dart';
import 'package:language_translator_app/screens/root_navigation.dart';
import 'package:language_translator_app/signup_screen/signup_controller.dart';
import 'package:language_translator_app/signup_screen/singup_view.dart';
import 'package:language_translator_app/splash/splash_controller.dart';
import 'package:language_translator_app/splash/splash_view.dart';
import '../screens/home_screen.dart';
import '../screens/object_translator_screen.dart';

import 'app_routes.dart';
import 'login_screen/login_view.dart';

abstract class AppPages {
  static final pages = [

    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: BindingsBuilder(() {
        Get.put(SplashController());
      }),
    ),

    // GetPage(
    //   name: AppRoutes.home,
    //   page: () => HomeScreen(),
    // ),
    GetPage(
      name: AppRoutes.object,
      page: () => ObjectScreen(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => LoginView(),
        // binding: BindingsBuilder(() {
        //   Get.put(LoginController());
        // })
    ),
    GetPage(
        name: AppRoutes.signup,
        page: () => SignUpView(),
        binding: BindingsBuilder(() {
          Get.put(SignUpController());
        })
    ),
    GetPage(
        name: AppRoutes.forgotpassword,
        page: () => ForgotPasswordView(),
        binding: BindingsBuilder(() {
          Get.put(ForgotPasswordController());
        })
    ),

    GetPage(
      name: AppRoutes.home,
      page: () =>  RootNavigation(),
      // binding: HomeBinding(), // If you have a controller for the home/root logic
    ),

    GetPage(
      name: AppRoutes.history,
      page: () =>  HistoryScreen(isPremium: false),
      // binding: HomeBinding(), // If you have a controller for the home/root logic
    ),
  ];
}