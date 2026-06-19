// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:language_translator_app/models/language_model.dart';
// import 'package:speech_to_text/speech_to_text.dart';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:translator/translator.dart';
// import '../models/language.dart';
// import '../service/history_service.dart';
// import 'language_selection.dart';
// import 'object_translator_screen.dart';
//
// class HomeScreen extends StatefulWidget {
//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends State<HomeScreen> {
//   final translator = GoogleTranslator();
//   final SpeechToText _speech = SpeechToText();
//
//
//   final FlutterTts _tts = FlutterTts();
//   final TextEditingController _controller = TextEditingController();
//
//   bool _isListening = false;
//   String _sourceText = "";
//   String _translatedText = "";
//    LanguageModel? result;
//   // Selected Languages
//   // Language sourceLang = Language.all[0]; // English
//   // Language targetLang = Language.all[1]; // Spanish
//
//
//   LanguageModel? sourceLang;
//   LanguageModel? targetLang;
//
//   // 1. Logic: Listen to Voice Input
//   void _listen() async {
//     if (!_isListening) {
//       bool available = await _speech.initialize();
//       if (available) {
//         setState(() => _isListening = true);
//         _speech.listen(
//           localeId: sourceLang!.locale,
//           onResult: (val) {
//             setState(() {
//               _controller.text = val.recognizedWords;
//               _sourceText = val.recognizedWords;
//             });
//             if (val.finalResult) {
//               setState(() => _isListening = false);
//               _doTranslation(); // Automatically translate after speaking
//             }
//           },
//         );
//       }
//     } else {
//       setState(() => _isListening = false);
//       _speech.stop();
//     }
//   }
//
//   // 2. Logic: Translate Text
//   void _doTranslation() async {
//     if (_controller.text.isEmpty) return;
//     var translation = await translator.translate(
//         _controller.text,
//         from: sourceLang!.code!,
//         to: targetLang!.code!
//     );
//     setState(() {
//       _sourceText = _controller.text;
//       _translatedText = translation.text;
//
//      /// save history
//       HistoryService.saveTranslation(
//         source: _controller.text,
//         target: _translatedText,
//         sl: sourceLang!.code!,
//         tl: targetLang!.code!,
//       );
//     });
//
//   }
//
//   // 3. Logic: Speak Text (Audio Output)
//   void _speak(String text, String locale) async {
//     await _tts.setLanguage(locale);
//     await _tts.speak(text);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Home Translator"), centerTitle: true),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(20),
//         child: Column(
//           children: [
//             //Language Selector
//             _buildLanguageBar(),
//             SizedBox(height: 20),
//
//             // Input Area with Microphone
//             _buildInputArea(),
//             SizedBox(height: 20),
//
//             // Translate Button
//             ElevatedButton(
//               onPressed: _doTranslation,
//               style: ElevatedButton.styleFrom(
//                 minimumSize: Size(double.infinity, 55),
//                 backgroundColor: Colors.blueAccent,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//               ),
//               child: Text("TRANSLATE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//             ),
//
//             SizedBox(height: 30),
//
//             // Results Display (Both Source and Translated)
//             if (_translatedText.isNotEmpty) _buildResultSection(),
//             // Inside the Column in HomeScreen
//             SizedBox(height: 20),
//             InkWell(
//               onTap: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (context) => ObjectScreen()));
//               },
//               child: Container(
//                 padding: EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(colors: [Colors.blueAccent, Colors.blue]),
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.auto_awesome, color: Colors.white, size: 40),
//                     SizedBox(width: 20),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text("Object Translator", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
//                         Text("Point camera at any item", style: TextStyle(color: Colors.white70, fontSize: 13)),
//                       ],
//                     ),
//                     Spacer(),
//                     Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // UI Components
//   Widget _buildLanguageBar() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 15),
//       decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           _dropdown(true),
//           Icon(Icons.arrow_forward, color: Colors.grey),
//           _dropdown(false),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInputArea() {
//     return Stack(
//       alignment: Alignment.bottomRight,
//       children: [
//         TextField(
//           controller: _controller,
//           maxLines: 5,
//           decoration: InputDecoration(
//             hintText: "Type or tap the mic to speak...",
//             filled: true,
//             fillColor: Colors.white,
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
//           ),
//         ),
//         Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: CircleAvatar(
//             backgroundColor: _isListening ? Colors.red : Colors.blueAccent,
//             child: IconButton(
//               icon: Icon(_isListening ? Icons.stop : Icons.mic, color: Colors.white),
//               onPressed: _listen,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildResultSection() {
//     return Column(
//       children: [
//         _resultCard(_sourceText,sourceLang!, isSource: true),
//         SizedBox(height: 15),
//         _resultCard(_translatedText, targetLang!, isSource: false),
//       ],
//     );
//   }
//
//   Widget _resultCard(String text, LanguageModel lang, {required bool isSource}) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(15),
//       decoration: BoxDecoration(
//         color: isSource ? Colors.grey[100] : Colors.blue[50],
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: isSource ? Colors.grey[300]! : Colors.blue[200]!),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(lang.name!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
//               IconButton(
//                 icon: Icon(Icons.volume_up, color: Colors.blueAccent),
//                 onPressed: () => _speak(text, lang.locale!),
//               )
//             ],
//           ),
//           Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
//         ],
//       ),
//     );
//   }
//
//   // Widget _dropdown(bool isSource) {
//   //
//   //   return DropdownButton<Language>(
//   //     value: isSource ? sourceLang : targetLang,
//   //     underline: SizedBox(),
//   //     onChanged: (l) {
//   //       setState(() {
//   //         _controller.text="";
//   //         _sourceText="";
//   //         _translatedText="";
//   //         if (isSource) sourceLang = l!; else targetLang = l!; });
//   //     },
//   //     items: Language.all.map((l) => DropdownMenuItem(value: l, child: Text(l.name))).toList(),
//   //   );
//   // }
//
//
//   // 1. Add the Navigation Logic
//   void _pickLanguage(bool isSource) async {
//     result = await Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => LanguageSelectionScreen()),
//     );
//
//     if (result! != null && result is LanguageModel) {
//       setState(() {
//         _controller.text = "";
//         _sourceText = "";
//         _translatedText = "";
//         if (isSource) sourceLang = result!; else targetLang = result!;
//       });
//     }
//   }
//
// // 2. Replace your _dropdown widget with this UI
//   Widget _dropdown(bool isSource) {
//     LanguageModel current = isSource ? sourceLang! : targetLang!;
//     return InkWell(
//       onTap: () => _pickLanguage(isSource),
//       child: Padding(
//         padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(current.name.toString(), style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
//             Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
//           ],
//         ),
//       ),
//     );
//   }
//
// }
import 'dart:async';
import 'dart:io';
import 'package:dio/src/response.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_connect/http/src/response/response.dart' hide Response;
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:language_translator_app/models/language_model.dart'; // Use this consistently
import 'package:language_translator_app/payment/subscription_controller.dart';
import 'package:language_translator_app/service/storage_service.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:translator/translator.dart';
import '../payment/subscription_screen.dart';
import '../service/google_translate_service.dart';
import '../service/history_service.dart';
import 'language_selection.dart';
import 'object_translator_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final translator = GoogleTranslator();
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _controller = TextEditingController();


  bool _isListening = false;
  String _sourceText = "";
  String _translatedText = "";

  LanguageModel sourceLang = LanguageModel(
      name: "", code: "", locale: "", flag: "", sId: '', iV: null);
  LanguageModel targetLang = LanguageModel(
      name: "", code: "", locale: "", flag: "", sId: '', iV: null);

  final StorageService _storage = Get.find<StorageService>();

  SubscriptionController _subscriptionController=Get.put(SubscriptionController());
  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          localeId: sourceLang.locale, // Accessing from LanguageModel
          onResult: (val) {
            setState(() {
              _controller.text = val.recognizedWords;
              _sourceText = val.recognizedWords;
            });

            print("final result ${val.finalResult}");
            if (val.finalResult) {
              setState(() => _isListening = false);
              _doTranslation();
            }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _doTranslation() async {
    if(_controller.text.isEmpty) return;
    if(sourceLang.code == targetLang.code) {
      Fluttertoast.showToast(
        msg: "Source and target languages cannot be the same",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }
    try {
      final translatedText = await GoogleTranslateService.translate(
        text: _controller.text,
        from: sourceLang.code!,
        to: targetLang.code!,
      );
      setState(() {
        _sourceText = _controller.text;
        _translatedText = translatedText;
      });
      if(_controller.text.isNotEmpty) _controller.clear();
      _hideKeyboard();
      Get.find<HistoryService>().saveTranslation(
        source: _controller.text,
        target: _translatedText,
        sl: sourceLang.code!,
        tl: targetLang.code!,
      );
    } catch (e) {
      setState(() {
        _translatedText = "Translation not supported or failed";
      });
    }
  }

  void _hideKeyboard() {
    if(Platform.isIOS) {
      SystemChannels.textInput.invokeMethod('TextInput.hide');
      FocusManager.instance.primaryFocus?.unfocus();
    } else {
      // FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  void _speak(String text, String? locale) async {
    if (locale == null) return;
    await _tts.setLanguage(locale);
    await _tts.speak(text);
  }

  void _pickLanguage(bool isSource) async {
    final LanguageModel? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LanguageSelectionScreen()),
    );

    if(result != null) {
      setState(() {
        _controller.text = "";
        _sourceText = "";
        _translatedText = "";

        if (isSource) {
          sourceLang = result;
        } else {
          targetLang = result;
        }
      });
    }
  }

  bool isPremium = false;
  late StreamSubscription<List<PurchaseDetails>> _purchaseSubscription;
  Timer? _redirectTimeout;
  bool _checkedStore = false;

  final Set<String> _productIds = {
    'com.mothertonguetranslator.ios.monthly',
    'com.mothertonguetranslator.ios.yearly',
  };


  @override
  Future<void> initState() async {
    super.initState();

    if(Platform.isIOS) {
      final Stream<List<PurchaseDetails>> purchaseUpdated = InAppPurchase.instance.purchaseStream;
      _purchaseSubscription = purchaseUpdated.listen((purchaseDetailsList) {
        _listenToPurchaseUpdated(purchaseDetailsList);

        },onDone: () {
        _purchaseSubscription.cancel();
      }, onError: (error) {
        debugPrint("App Store Purchase Stream Error: $error");
      });
      _checkActivePlanFromAppStore();
      ///Check Subscription api
      //checkSubscriptionApi();
    }
  }

  void checkSubscriptionApi() async {
    Response<dynamic>? response = await _subscriptionController.syncSubscriptionWithBackend();
    if(response != null) {
      print("Data  ${response.data}");
    }
    // if(!_subscriptionController.isPremium.value)
    if(!isPremium)
      _redirectToSubscription();
  }

  Future<void> _checkActivePlanFromAppStore() async {
    final bool available = await InAppPurchase.instance.isAvailable();
    if (!available) {
      debugPrint("App Store is currently unavailable.");
      _redirectToSubscription();
      return;
    }
    print("App Store restore purchases");
      _redirectTimeout = Timer(const Duration(seconds: 5), () {
      // if(!_subscriptionController.isPremium.value && mounted) {
        if(!isPremium && mounted) {
        _redirectToSubscription();
      }
    });

    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (e) {
      debugPrint("App Store restore purchases failed: $e");
      _redirectToSubscription();
    }
  }

  void _listenToPurchaseUpdated(
      List<PurchaseDetails> purchaseDetailsList) async {
    bool hasActivePlan = false;
    for (var purchase in purchaseDetailsList) {
      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        print("Purchased Product ID: ${purchase.productID}");
        if (_productIds.contains(purchase.productID)) {
          hasActivePlan = true;
          if(purchase.pendingCompletePurchase) {
            await InAppPurchase.instance.completePurchase(purchase);
          }
          break;
        }
      }
    }
    if (hasActivePlan) {
      _redirectTimeout?.cancel();
      setState(() {
        isPremium = true;
      });
      // Fluttertoast.showToast(
      //   msg: "Premium Plan Verified!",
      // );
    }
  }
  void _redirectToSubscription() {
    if(_checkedStore) return;
    _checkedStore = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.to(() => SubscriptionScreen());
      Fluttertoast.showToast(msg: "No active plan. Moving to paywall.");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Image.asset(
              'assets/images/final_logo.png',
              height: 85,
              fit: BoxFit.contain,
            ),
          ),
          toolbarHeight: 80,
          centerTitle: true),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            _buildLanguageBar(),
            SizedBox(height: 20),
            _buildInputArea(),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _doTranslation,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 55),
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              child: Text("TRANSLATE",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 30),
            if (_translatedText.isNotEmpty) _buildResultSection(),
            SizedBox(height: 20),
            _buildObjectTranslatorEntry(),
          ],
        ),
      ),
    );
  }
  Widget _buildLanguageBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _dropdown(true),
          IconButton(
            icon: Icon(Icons.swap_horiz, color: Colors.blueAccent),
            onPressed: _swapLanguages,
          ),
          _dropdown(false),
        ],
      ),
    );
  }

  void _swapLanguages() {
    setState(() {
      final temp = sourceLang;
      sourceLang = targetLang;
      targetLang = temp;
    });
  }

  Widget _dropdown(bool isSource) {
    LanguageModel current = isSource ? sourceLang : targetLang;

    String displayName = (current.name == null || current.name!.isEmpty)
        ? "Select"
        : current.name.toString();

    return InkWell(
      onTap: () => _pickLanguage(isSource),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: 12,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Display the name from the selected LanguageModel object
            Flexible(
              child: Text(
                displayName,
                textAlign: TextAlign.center,
                // Optional: centers text if it goes to 2nd line
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                  fontSize: 14,
                ),
                softWrap: true,
                // Allows wrapping
                maxLines: 2,
                // Limits to 2 lines
                overflow:
                    TextOverflow.ellipsis, // Adds "..." if it exceeds 2 lines
              ),
            ),

            Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
          ],
        ),
      ),
    );
  }


  Widget _buildResultSection() {
    return Column(
      children: [
        _resultCard(_sourceText, sourceLang, isSource: true),
        SizedBox(height: 15),
        _resultCard(_translatedText, targetLang, isSource: false),
      ],
    );
  }

  Widget _resultCard(String text, LanguageModel lang,
      {required bool isSource}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(lang.name!.toUpperCase(),
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            IconButton(
              icon: Icon(Icons.volume_up),
              onPressed: () =>
                  _speak(text, lang.locale!), // uses locale from model
            )
          ],
        ),
        Text(text, style: TextStyle(fontSize: 18)),
      ],
    );
  }

  Widget _buildObjectTranslatorEntry() {
    return InkWell(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (context) => ObjectScreen())),
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Colors.blueAccent, Colors.blue]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.white, size: 40),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Object Translator",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18)),
                Text("Point camera at any item",
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
            Spacer(),
            Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        TextField(
          controller: _controller,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: "Type or tap the mic to speak...",
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: _isListening ? Colors.red : Colors.blueAccent,
            child: IconButton(
              icon: Icon(_isListening ? Icons.stop : Icons.mic,
                  color: Colors.white),
              onPressed: _listen,
            ),
          ),
        ),
      ],
    );
  }
}
