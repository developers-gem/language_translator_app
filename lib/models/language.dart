


class Language {
  final String name;
  final String code;      // For Translator (e.g., 'es')
  final String locale;    // For Voice Recognition (e.g., 'es_ES')

  Language({required this.name, required this.code, required this.locale});

  static List<Language> all = [
    Language(name: 'English', code: 'en', locale: 'en_US'),
    Language(name: 'Spanish', code: 'es', locale: 'es_ES'),
    Language(name: 'French', code: 'fr', locale: 'fr_FR'),
    Language(name: 'German', code: 'de', locale: 'de_DE'),
    Language(name: 'Chinese', code: 'zh-cn', locale: 'zh_CN'),
    Language(name: 'Hindi', code: 'hi', locale: 'hi_IN'),
    Language(name: 'Arabic', code: 'ar', locale: 'ar_SA'),
    Language(name: 'Japanese', code: 'ja', locale: 'ja_JP'),
  ];
}