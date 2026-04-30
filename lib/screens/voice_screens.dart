import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:translator/translator.dart';
import '../models/language.dart';
import '../models/language_model.dart';
import 'language_selection.dart'; // Ensure your Language model is here

class VoiceScreen extends StatefulWidget {
  @override
  _VoiceScreenState createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  SpeechToText _speech = SpeechToText();
  FlutterTts _tts = FlutterTts();
  bool _isListening = false;
  String _text = "Tap a microphone to speak";
  final translator = GoogleTranslator();


  LanguageModel langA = LanguageModel(name: "", code: "", locale: "", flag: "", sId: '', iV: null);
  LanguageModel langB = LanguageModel(name: "", code: "", locale: "", flag: "", sId: '', iV: null);


  void _listen(LanguageModel from, LanguageModel to) async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
            localeId: from.locale, // Listens in the selected language
            onResult: (val) async {
              setState(() { _text = val.recognizedWords; });
              if (val.finalResult) {
                setState(() => _isListening = false);

                // 1. Translate recognized words
                var translation = await translator.translate(
                    val.recognizedWords,
                    from: from.code!,
                    to: to.code!
                );

                // 2. Set TTS language and Speak back
                await _tts.setLanguage(to.locale!);
                await _tts.speak(translation.text);

                setState(() { _text = translation.text; });
              }
            }
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _swapLanguages() {
    setState(() {
      final temp = langA;
      langA = langB;
      langB = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Live Conversation"), centerTitle: true),
      body: Column(
        children: [
          // 1. Language Selection Header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _languagePicker(true), // Picker for langA
                IconButton(
                  icon: Icon(Icons.swap_horiz, color: Colors.blueAccent),
                  onPressed: _swapLanguages,
                ),
                _languagePicker(false), // Picker for langB
              ],
            ),
          ),

          // 2. Translation Display Area
          Expanded(
            child: Container(
              padding: EdgeInsets.all(30),
              alignment: Alignment.center,
              child: Text(
                _text,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.blueGrey),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // 3. Dual Microphone Buttons
          Container(
            padding: EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.05),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30))
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _voiceButton(langA, langB, Colors.blue),
                _voiceButton(langB, langA, Colors.redAccent),
              ],
            ),
          ),
        ],
      ),
    );
  }
  void _openLanguagePicker(bool isFirst) async {
    // 1. Open the selection screen and wait for the LanguageModel object
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LanguageSelectionScreen()),
    );

    // 2. If the user picked a language, update langA or langB
    if (result != null && result is LanguageModel) {
      setState(() {
        if (isFirst) {
          langA = result;
        } else {
          langB = result;
        }
      });
    }
  }
  // Widget _dropdown(bool isSource) {
  //
  //   LanguageModel current = isSource ? sourceLang : targetLang;
  //
  //   String displayName = (current.name == null || current.name!.isEmpty)
  //       ? "Select Language"
  //       : current.name.toString();
  //
  //   return InkWell(
  //     onTap: () => _pickLanguage(isSource),
  //     child: Padding(
  //       padding: EdgeInsets.symmetric(vertical: 12,),
  //       child:
  //
  //       Row(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           // Display the name from the selected LanguageModel object
  //           Flexible(
  //             child: Text(
  //               displayName,
  //               textAlign: TextAlign.center, // Optional: centers text if it goes to 2nd line
  //               style: TextStyle(
  //                 fontWeight: FontWeight.bold,
  //                 color: Colors.blueAccent,
  //                 fontSize: 14,
  //               ),
  //               softWrap: true,    // Allows wrapping
  //               maxLines: 2,       // Limits to 2 lines
  //               overflow: TextOverflow.ellipsis, // Adds "..." if it exceeds 2 lines
  //             ),
  //           ),
  //
  //           Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  Widget _languagePicker(bool isFirst) {
    // Determine which language to show based on the boolean
    LanguageModel current = isFirst ? langA : langB;

    String displayName = (current.name == null || current.name!.isEmpty)
        ? "Select"
        : current.name.toString();


    return InkWell(
      onTap: () => _openLanguagePicker(isFirst), // Calls the navigation function
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // This shows the selected name from the LanguageModel
            Text(
                displayName.toString() ?? "Select",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blueAccent)
            ),
            Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
          ],
        ),
      ),
    );
  }


  Widget _voiceButton(LanguageModel from, LanguageModel to, Color color) {
    return Column(
      children: [
        AvatarGlow(
          animate: _isListening,
          glowColor: color,
          child: FloatingActionButton(
            heroTag: "mic_${from.code}",
            backgroundColor: color,
            onPressed: () => _listen(from, to),
            child: Icon(_isListening ? Icons.pause : Icons.mic),
          ),
        ),
        SizedBox(height: 8),
        Text("Speak ${from.name}", style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}