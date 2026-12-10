import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/auth_user.dart';

class TranslationService {
  static Map<String, String> _translations = {};
  static String _currentLang = "en";

  static String get currentLang => _currentLang;
  static final Set<String> _generatedKeys = {};
  static bool _hasPrintedKeys = false;
  /// 🔥 Initialize on app start
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLang = prefs.getString("app_language") ?? "en";

    await loadFromCache(_currentLang);
    await loadFromApi(_currentLang);
  }

  /// 🔥 Change language
  static Future<void> setLanguage(String langCode) async {
    _currentLang = langCode;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("app_language", langCode);

    await loadFromApi(langCode);
  }

  /// 🔥 Load from API
  static Future<void> loadFromApi(String langCode) async {
    final authUser = AuthUser();

    final response = await authUser.callApi(
      method: "GET",
      api: "languages/lists/$langCode",
      requireAuth: false,
    );

    if (response != null && response["status"] == 1) {
      final data = Map<String, dynamic>.from(response["data"]);

      _translations = data.map(
            (key, value) =>
            MapEntry(key.toLowerCase(), value.toString()),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        "cached_translations_$langCode",
        jsonEncode(_translations),
      );
    }
  }

  /// 🔥 Load from cache
  static Future<void> loadFromCache(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    final cached =
    prefs.getString("cached_translations_$langCode");

    if (cached != null) {
      _translations =
      Map<String, String>.from(jsonDecode(cached));
    }
  }


  /// 🔥 Translate method
  static String translate(String text, {String? fallback}) {
    final key = text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'[^a-z0-9_&]'), '')
        .replaceAll(RegExp(r'_+'), '_'); // remove double underscores

    _generatedKeys.add(key);

    Future.delayed(const Duration(milliseconds: 500), () {
      print("🧠 GENERATED KEYS: ${_generatedKeys.join(", ")}");
    });

    return _translations[key] ?? fallback ?? text;
  }

  /// 🔥 Language Name (Dynamic)
  static String get languageName {
    switch (_currentLang) {
      case "es":
        return "Español";
      case "fr":
        return "Français";
      case "de":
        return "Deutsch";
      case "ar":
        return "العربية";
      default:
        return "English";
    }
  }

  /// 🔥 Language Flag (Dynamic)
  static String get languageFlag {
    switch (_currentLang) {
      case "es":
        return "🇪🇸";
      case "fr":
        return "🇫🇷";
      case "de":
        return "🇩🇪";
      case "ar":
        return "🇸🇦";
      default:
        return "🇺🇸";
    }
  }
}