import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();
  factory UserSession() => _instance;
  UserSession._internal();

  ValueNotifier<bool> isLoggedIn = ValueNotifier(false);

  String? userId;
  String? firstName;
  String? lastName;
  String? email;
  String? address;
  String? country;
  String? avatar;
  String? authToken;

  String get fullName => "${firstName ?? ""} ${lastName ?? ""}".trim();

  /// ================= SET USER =================
  Future<void> setUser({
    required String userId,
    required String authToken,
    String? firstName,
    String? lastName,
    String? email,
    String? address,
    String? country,
    String? avatar,
  }) async {
    this.userId = userId;
    this.authToken = authToken;
    this.firstName = firstName;
    this.lastName = lastName;
    this.email = email;
    this.address = address;
    this.country = country;
    this.avatar = avatar;

    isLoggedIn.value = true;

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("auth_token", authToken);
    await prefs.setString(
      "user_data",
      jsonEncode({
        "id": userId,
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "address": address,
        "country": country,
        "avatar": avatar,
      }),
    );
  }

  /// ================= LOAD USER (AUTO LOGIN) =================
  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("auth_token");
    final userDataString = prefs.getString("user_data");

    if (token != null && userDataString != null) {
      final userData = jsonDecode(userDataString);

      userId = userData["id"]?.toString();
      authToken = token;
      firstName = userData["firstName"]?.toString();
      lastName = userData["lastName"]?.toString();
      email = userData["email"]?.toString();
      address = userData["address"]?.toString();
      country = userData["country"]?.toString();
      avatar = userData["avatar"]?.toString();

      isLoggedIn.value = true;
    }
  }

  /// ================= LOGOUT =================
  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();   // 🔥 clears everything safely

    userId = null;
    authToken = null;
    firstName = null;
    lastName = null;
    email = null;
    address = null;
    country = null;
    avatar = null;

    isLoggedIn.value = false;
  }

}

final userSession = UserSession();
