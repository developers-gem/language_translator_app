class AppLanguage {
  final String name;
  final String code;      // For Translation (e.g., 'en')
  final String locale;    // For Voice Recognition (e.g., 'en-US')

  AppLanguage({required this.name, required this.code, required this.locale});

  static List<AppLanguage> all = [
    AppLanguage(name: "English", code: "en", locale: "en-US"),
    AppLanguage(name: "Spanish", code: "es", locale: "es-ES"),
    AppLanguage(name: "French", code: "fr", locale: "fr-FR"),
    AppLanguage(name: "Hindi", code: "hi", locale: "hi-IN"),
    AppLanguage(name: "Arabic", code: "ar", locale: "ar-SA"),
    AppLanguage(name: "Chinese", code: "zh-cn", locale: "zh-CN"),
    AppLanguage(name: "Japanese", code: "ja", locale: "ja-JP"),
    AppLanguage(name: "German", code: "de", locale: "de-DE"),
  ];
}