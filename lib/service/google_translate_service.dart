import 'dart:convert';
import 'package:http/http.dart' as http;

class GoogleTranslateService {
  static const String apiKey = "AIzaSyDE8wRDLlu4bhyxp0x_FwRk__1g4b0qRYE";

  static Future<String> translate({
    required String text,
    required String from,
    required String to,
  }) async {
    final url = Uri.parse(
      "https://translation.googleapis.com/language/translate/v2?key=$apiKey",
    );

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "q": text,
        "source": from,
        "target": to,
        "format": "text"
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["data"]["translations"][0]["translatedText"];
    } else {
      throw Exception("Translation failed");
    }
  }
}