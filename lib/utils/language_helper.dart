class LanguageHelper {
  static const Map<String, String> languageMap = {
    "en": "English",
    "fr": "Français",
    "es": "Español",
    "de": "Deutsch",
    "ar": "العربية",
  };

  static String getLanguageName(String? code) {
    if (code == null) return "English"; // default
    return languageMap[code] ?? "English";
  }

  /// 👇 ADD THIS METHOD
  static String getLanguageCode(String languageName) {
    return languageMap.entries
        .firstWhere(
          (entry) => entry.value == languageName,
      orElse: () => const MapEntry("en", "English"),
    )
        .key;
  }
}
