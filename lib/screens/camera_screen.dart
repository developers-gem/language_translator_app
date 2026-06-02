import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:translator/translator.dart';
import '../models/language_model.dart';
import '../service/google_translate_service.dart';
import 'language_selection.dart';

class CameraScreen extends StatefulWidget {

  @override
  _CameraScreenState createState() => _CameraScreenState();

}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
   CameraController? _controller;
   //final TextRecognizer _textRecognizer = TextRecognizer();


   final _textRecognizer = TextRecognizer(
     script: TextRecognitionScript.latin,
   );

   String _scannedText = "Tap the camera to scan";
   bool _isProcessing = false;
   final translator = GoogleTranslator();
   LanguageModel targetLang = LanguageModel(name: "", code: "", locale: "", flag: "", sId: '', iV: null);


   bool _hasError = false;
   String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _textRecognizer.close();
    super.dispose();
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
      _controller = CameraController(cameras[0], ResolutionPreset.medium);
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


      var translation = await GoogleTranslateService.translate(
        text: recognizedText.text,
        from: "",
        to:  targetLang.code!,
      );



      setState(() {
         //_scannedText = translation.text;
        _scannedText = translation;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _scannedText = "Error: $e";
        _isProcessing = false;
      });
    }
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
    if (_hasError) {
      return Scaffold(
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
                child: SelectableText(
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