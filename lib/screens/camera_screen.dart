import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:translator/translator.dart';

import '../models/language.dart';
//
// class CameraScreen extends StatefulWidget {
//   @override
//   _CameraScreenState createState() => _CameraScreenState();
// }
//
// class _CameraScreenState extends State<CameraScreen> {
//   CameraController? _controller;
//   final TextRecognizer _textRecognizer = TextRecognizer();
//   String _scannedText = "Scanning...";
//   final translator = GoogleTranslator();
//   @override
//   void initState() {
//     super.initState();
//     _initCamera();
//   }
//
//   // Inside CameraScreen State
//   Language targetLang = Language.all[1]; // Default to Spanish
//
//   void _processImage() async {
//     final image = await _controller!.takePicture();
//     final inputImage = InputImage.fromFilePath(image.path);
//     final recognizedText = await _textRecognizer.processImage(inputImage);
//
//     // Translate the scanned text to the selected Target Language
//     var translation = await translator.translate(recognizedText.text, to: targetLang.code);
//
//     setState(() { _scannedText = translation.text; });
//   }
//
// // UI: Add a Floating Overlay at the top of the camera for Target selection.
//   void _initCamera() async {
//     final cameras = await availableCameras();
//     _controller = CameraController(cameras[0], ResolutionPreset.medium);
//     await _controller!.initialize();
//     setState(() {});
//   }
//
//   // void _processImage() async {
//   //   final image = await _controller!.takePicture();
//   //   final inputImage = InputImage.fromFilePath(image.path);
//   //   final recognizedText = await _textRecognizer.processImage(inputImage);
//   //   setState(() {
//   //     _scannedText = recognizedText.text;
//   //   });
//   // }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_controller == null || !_controller!.value.isInitialized) return Container();
//     return Scaffold(
//       body: Stack(
//         children: [
//           CameraPreview(_controller!),
//           Positioned(
//             bottom: 50, left: 0,
//             child: FloatingActionButton(onPressed: _processImage, child: Icon(Icons.camera_enhance)),
//           ),
//           Align(
//             alignment: Alignment.topCenter,
//             child: Container(
//               margin: EdgeInsets.only(top: 100),
//               padding: EdgeInsets.all(10),
//               color: Colors.black54,
//               child: Text(_scannedText, style: TextStyle(color: Colors.white)),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:translator/translator.dart';

import '../models/language.dart';
import '../models/language_model.dart';
import 'language_selection.dart';

class CameraScreen extends StatefulWidget {
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  final TextRecognizer _textRecognizer = TextRecognizer();
  String _scannedText = "Tap the camera to scan";
  bool _isProcessing = false;
  final translator = GoogleTranslator();

  // Default target language
  // Language targetLang = Language.all[0];

  LanguageModel targetLang = LanguageModel(name: "", code: "", locale: "", flag: "", sId: '', iV: null);

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  void _initCamera() async {
    final cameras = await availableCameras();
    _controller = CameraController(cameras[0], ResolutionPreset.medium);
    await _controller!.initialize();
    if (!mounted) return;
    setState(() {});
  }

  void _processImage() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _scannedText = "Scanning...";
    });

    try {
      final image = await _controller!.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      if (recognizedText.text.isEmpty) {
        setState(() {
          _scannedText = "No text found";
          _isProcessing = false;
        });
        return;
      }

      // Translate the scanned text
      var translation = await translator.translate(
          recognizedText.text,
          to: targetLang.code!
      );

      setState(() {
        _scannedText = translation.text;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _scannedText = "Error: $e";
        _isProcessing = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  void _openLanguagePicker() async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LanguageSelectionScreen()),
    );

    if (result != null && result is LanguageModel) {
      setState(() {
        targetLang = result;
      });
      print("Camera Target Language set to: ${result.name}");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(child: CameraPreview(_controller!)),
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: InkWell(
              onTap: _openLanguagePicker,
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
                          targetLang.name==""?"  Select": targetLang.name?? "Select",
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
            alignment: Alignment.center,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SingleChildScrollView(
                child: Text(
                  _scannedText,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),

          // 4. Capture Button (Bottom)
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton(
                backgroundColor: Colors.white,
                onPressed: _processImage,
                child: _isProcessing
                    ? CircularProgressIndicator()
                    : Icon(Icons.camera_enhance, color: Colors.blue),
              ),
            ),
          ),
        ],
      ),
    );
  }
}