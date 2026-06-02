import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:language_translator_app/service/history_service.dart';
import 'package:language_translator_app/service/storage_service.dart';
import 'AppPages.dart';
import 'app_routes.dart';

Future<void> main() async {

   WidgetsFlutterBinding.ensureInitialized();

   // Always enable edge-to-edge
   SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
   // 🌍 Global white navigation bar

   SystemChrome.setSystemUIOverlayStyle(
     const SystemUiOverlayStyle(
       systemNavigationBarColor: Colors.white,
       systemNavigationBarIconBrightness: Brightness.dark,
       statusBarColor: Colors.transparent,
       statusBarIconBrightness: Brightness.dark,
     ),
   );

   await HistoryService.init();
   Get.lazyPut(()=>StorageService());

   runApp(TranslatorApp());
}


class TranslatorApp extends StatelessWidget {

  const TranslatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,

    );
  }
}

