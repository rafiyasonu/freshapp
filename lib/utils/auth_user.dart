import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_config.dart';
import '../core/session/session.dart';

class AuthUser {
  final String baseURL = ApiConfig.baseUrl;

  bool get isLoggedIn {
    return userSession.authToken != null &&
        userSession.authToken!.isNotEmpty;
  }

  Future<Map<String, dynamic>?> getMemberData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final memberData = prefs.getString("member_data");
      return memberData != null ? jsonDecode(memberData) : null;
    } catch (e) {
      return null;
    }
  }

  Future<dynamic> callApi({
    required String method,
    required String api,
    Map<String, dynamic> data = const {},
    Map<String, dynamic> extraQuery = const {},
    bool requireAuth = true,
  }) async {
    print("📡 API: $api");
    print("🔐 AUTH REQUIRED: $requireAuth");

    api = api.startsWith("/") ? api.substring(1) : api;

    final prefs = await SharedPreferences.getInstance();
    final currentLang = prefs.getString("app_language") ?? "en";
    print("🌍 CURRENT LANG: $currentLang");

    Map<String, String> headers = {
      "Accept": "application/json",
      "Language": currentLang, // ✅ ADD THIS ONLY
    };

    /// 🔥 LANGUAGE NOW DYNAMIC
    Map<String, String> queryParams = {
      "originatesoft_lang": currentLang,
      ...extraQuery.map((k, v) => MapEntry(k, v.toString())),
    };

    /// 🔐 Attach JWT token only
    if (requireAuth) {
      final token = userSession.authToken;

      print("🧪 CURRENT TOKEN: $token");

      if (token == null || token.isEmpty) {
        throw Exception("❌ Auth token missing — user not logged in");
      }

      headers["Authorization"] = "Bearer $token";
      print("🔐 FINAL AUTH HEADER: ${headers["Authorization"]}");
    }

    Uri url;

    if (method == "GET") {
      url = Uri.parse(baseURL + api)
          .replace(queryParameters: {...queryParams, ...data});
    } else {
      url = Uri.parse(baseURL + api)
          .replace(queryParameters: queryParams);
    }

    try {
      print("🌍 LANGUAGE SENT: $currentLang");
      print("👤 QUERY PARAMS: $queryParams");
      print("📤 URL: $url");

      http.Response response;

      switch (method) {
        case "GET":
          response = await http.get(url, headers: headers);
          break;

        case "POST":
          response = await http.post(
            url,
            headers: {
              ...headers,
              "Content-Type": "application/x-www-form-urlencoded",
            },
            body: data,
          );
          break;

        case "DELETE":
          response = await http.delete(url, headers: headers);
          break;

        case "CUSTOM_POST":
          response = await _sendMultipartRequest(url, headers, data);
          break;

        default:
          throw Exception("❌ Unsupported HTTP method");
      }

      print("📥 Status: ${response.statusCode}");
      print("📥 Body: ${response.body}");

      return jsonDecode(response.body);

    } catch (e) {
      print("❌ API ERROR: $e");
      return {"status": 0, "message": "Unexpected error occurred"};
    }
  }

  Future<http.Response> _sendMultipartRequest(
      Uri url, Map<String, String> headers, Map<String, dynamic> data) async {

    var request = http.MultipartRequest("POST", url);
    request.headers.addAll(headers);

    for (var entry in data.entries) {
      if (entry.value is File) {
        request.files.add(
          await http.MultipartFile.fromPath(entry.key, entry.value.path),
        );
      } else {
        request.fields[entry.key] = entry.value.toString();
      }
    }

    final streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  }
}