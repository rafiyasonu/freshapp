
import 'package:freshapp/core/localization/translation_service.dart';

String t(String key, {String? fallback}) {
  return TranslationService.translate(key, fallback: fallback);
}