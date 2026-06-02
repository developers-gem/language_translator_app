import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For HapticFeedback
import 'package:camera/camera.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:google_mlkit_object_detection/google_mlkit_object_detection.dart';
import 'package:translator/translator.dart';
import '../models/language_model.dart';
import '../service/google_translate_service.dart';
import 'language_selection.dart';


class ObjectScreen extends StatefulWidget {
  @override
  _ObjectScreenState createState() => _ObjectScreenState();
}

class _ObjectScreenState extends State<ObjectScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  CameraController? _controller;
  final ImageLabeler _labeler = ImageLabeler(options: ImageLabelerOptions(confidenceThreshold: 0.4));

  final GoogleTranslator _translator = GoogleTranslator();

  String _translatedName = "";
  String _objectName = "Point at an object";
  bool _isProcessing = false;

  LanguageModel targetLang = LanguageModel(name: "", code: "", locale: "", flag: "", sId: '', iV: null);


  late AnimationController _animationController;
  late ObjectDetector _objectDetector;
  bool _hasError = false;
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
    _initObjectDetector();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
      _controller = null;
      if (mounted) {
        setState(() {});
      }
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  void _initObjectDetector() {

    final options = ObjectDetectorOptions(
      mode: DetectionMode.single, // Focuses on the center object
      classifyObjects: true,      // Tells it to try and name the object
      multipleObjects: false,     // Higher accuracy for one thing
    );
    _objectDetector = ObjectDetector(options: options);
  }

  void _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = "No camera found on this device.";
          });
        }
        return;
      }
      _controller = CameraController(cameras[0], ResolutionPreset.high, enableAudio: false);
      await _controller!.initialize();
      if (!mounted) return;
      setState(() {});
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = "Failed to initialize camera: $e";
        });
      }
    }
  }


  void _scanObject() async {
    if (_isProcessing || _controller == null) return;
    setState(() {
      _isProcessing = true;
      _translatedName = "Analyzing...";
    });
    HapticFeedback.mediumImpact();
    try {
      final image = await _controller!.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);

      final List<ImageLabel> labels = await _labeler.processImage(inputImage);



      if (labels.isNotEmpty) {
        String topLabel = labels.first.label;

        // 3. Translate
        // var translation = await _translator.translate(topLabel, to: targetLang.code!);

        var translation = await GoogleTranslateService.translate(
          text: topLabel,
          from: "",
          to:  targetLang.code!,
        );

        setState(() {
          _objectName = topLabel;
          _translatedName = translation;
        });


      } else {
        setState(() => _translatedName = "Not recognized");
      }
    } catch (e) {
      setState(() => _translatedName = "Try again");
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _openLanguagePicker() async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LanguageSelectionScreen()),
    );

    if(result != null && result is LanguageModel) {
      setState(() {
        targetLang = result;
      });
      print("Camera Target Language set to: ${result.name}");
    }
  }
  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. Full Screen Camera
          Positioned.fill(child: CameraPreview(_controller!)),

          // 2. Scanning Line Animation (only shows when processing)
          if (_isProcessing)
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Positioned(
                  top: MediaQuery.of(context).size.height * 0.2 + (_animationController.value * 300),
                  left: 50,
                  right: 50,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      boxShadow: [BoxShadow(color: Colors.blueAccent, blurRadius: 10, spreadRadius: 2)],
                      color: Colors.blueAccent,
                    ),
                  ),
                );
              },
            ),

          // 3. Modern Header with Glassmorphism effect

          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: InkWell(
              onTap: _openLanguagePicker, // Opens the language selection screen
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15), // Increased vertical padding for better touch
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.translate, color: Colors.blueAccent, size: 20),
                        SizedBox(width: 10),
                        Text(
                          "Translate to: ",
                          style: TextStyle(color: Colors.black54, fontSize: 14),
                        ),
                        // Shows the selected language name from the LanguageModel object
                        Text(
                          targetLang?.name ?? "Select Language",
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 16
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.arrow_drop_down, color: Colors.black54),
                  ],
                ),
              ),
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_objectName.toUpperCase(), style: TextStyle(color: Colors.blueAccent, letterSpacing: 2, fontWeight: FontWeight.w300)),
                  SizedBox(height: 10),

                  // SMOOTH TRANSITION HERE
                  AnimatedSwitcher(
                    duration: Duration(milliseconds: 400),
                    child: Text(
                      _translatedName.isEmpty ? "READY TO SCAN" : _translatedName,
                      key: ValueKey(_translatedName), // Required for AnimatedSwitcher
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  SizedBox(height: 30),

                  // Capture Button
                  GestureDetector(
                    onTap: _scanObject,
                    child: Container(
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: _isProcessing ? Colors.grey : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.5), blurRadius: 20)],
                      ),
                      child: _isProcessing
                          ? CircularProgressIndicator(color: Colors.blueAccent)
                          : Icon(Icons.camera, size: 40, color: Colors.blueAccent),
                    ),
                  ),
                  SizedBox(height: 35),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    _controller?.dispose();
    _labeler.close();
    super.dispose();
  }
}

// class ObjectScreen extends StatefulWidget {
//   @override
//   _ObjectScreenState createState() => _ObjectScreenState();
// }
//
// class _ObjectScreenState extends State<ObjectScreen> {
//   CameraController? _controller;
//   final ImageLabeler _labeler = ImageLabeler(options: ImageLabelerOptions(confidenceThreshold: 0.7));
//   final GoogleTranslator _translator = GoogleTranslator();
//
//   String _objectName = "Point at an object...";
//   String _translatedName = "";
//   bool _isProcessing = false;
//
//   // Feature 3: Language Selection state
//   Language targetLang = Language.all[0]; // Default: Spanish
//
//   @override
//   void initState() {
//     super.initState();
//     _initCamera();
//   }
//
//   void _initCamera() async {
//     final cameras = await availableCameras();
//     _controller = CameraController(cameras[0], ResolutionPreset.high);
//     await _controller!.initialize();
//     if (!mounted) return;
//     setState(() {});
//   }
//
//   // AI Logic: Detect Object -> Translate
//   void _scanObject() async {
//     if (_isProcessing || _controller == null) return;
//     setState(() => _isProcessing = true);
//
//     try {
//       final image = await _controller!.takePicture();
//       final inputImage = InputImage.fromFilePath(image.path);
//
//       // 1. Detect Object Label
//       final List<ImageLabel> labels = await _labeler.processImage(inputImage);
//
//       if (labels.isNotEmpty) {
//         String topLabel = labels.first.label;
//
//         // 2. Translate Label to Selected Language
//         var translation = await _translator.translate(topLabel, to: targetLang.code);
//
//         setState(() {
//           _objectName = topLabel;
//           _translatedName = translation.text;
//         });
//       } else {
//         setState(() => _objectName = "No object detected");
//       }
//     } catch (e) {
//       print("Error scanning: $e");
//     } finally {
//       setState(() => _isProcessing = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_controller == null || !_controller!.value.isInitialized) {
//       return Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator()));
//     }
//
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         title: Text("Object Translator"),
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//       ),
//       extendBodyBehindAppBar: true,
//       body: Stack(
//         children: [
//           // 1. Camera Feed
//           Positioned.fill(child: CameraPreview(_controller!)),
//
//           // 2. Feature 3: Language Selector Overlay
//           Positioned(
//             top: 100,
//             left: 20,
//             right: 20,
//             child: Container(
//               padding: EdgeInsets.symmetric(horizontal: 20),
//               decoration: BoxDecoration(
//                 color: Colors.black54,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Row(
//                 children: [
//                   Text("Translate to: ", style: TextStyle(color: Colors.white70)),
//                   Spacer(),
//                   DropdownButton<Language>(
//                     dropdownColor: Colors.black87,
//                     value: targetLang,
//                     underline: SizedBox(),
//                     onChanged: (lang) => setState(() => targetLang = lang!),
//                     items: Language.all.map((l) => DropdownMenuItem(
//                       value: l,
//                       child: Text(l.name, style: TextStyle(color: Colors.white)),
//                     )).toList(),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           // 3. Result Display
//           Align(
//             alignment: Alignment.center,
//             child: Container(
//               margin: EdgeInsets.symmetric(horizontal: 40),
//               padding: EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.black54,
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(color: Colors.blueAccent, width: 2),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(_objectName, style: TextStyle(color: Colors.white70, fontSize: 16)),
//                   SizedBox(height: 10),
//                   Text(
//                     _translatedName.isEmpty ? "Tap to Scan" : _translatedName,
//                     style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           // 4. Scan Button
//           Align(
//             alignment: Alignment.bottomCenter,
//             child: Padding(
//               padding: const EdgeInsets.only(bottom: 50.0),
//               child: FloatingActionButton.large(
//                 backgroundColor: Colors.blueAccent,
//                 onPressed: _isProcessing ? null : _scanObject,
//                 child: _isProcessing
//                     ? CircularProgressIndicator(color: Colors.white)
//                     : Icon(Icons.center_focus_strong, size: 40, color: Colors.white),
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _controller?.dispose();
//     _labeler.close();
//     super.dispose();
//   }
// }