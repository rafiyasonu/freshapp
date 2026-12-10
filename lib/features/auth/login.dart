import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';
import 'package:freshapp/features/auth/forgot_password.dart';
import 'package:freshapp/features/auth/register.dart';
import 'package:freshapp/features/home/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/localization/t.dart';
import '../../core/session/session.dart';
import '../../utils/auth_user.dart';
import '../product/product_detail_screen.dart';

class LoginScreen extends StatefulWidget {
  final bool redirectToRating;
  // final int? productId;
  final String? lotToken;

  const LoginScreen({
    super.key,
    this.redirectToRating = false,
    // this.productId,
    this.lotToken,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}


class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;

  bool isLoading = false;
  final AuthUser authUser = AuthUser();

  // Validation error messages
  String? emailError;
  String? passwordError;

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  void _clearFieldError(String field) {
    setState(() {
      if (field == 'email') {
        emailError = null;
      } else if (field == 'password') {
        passwordError = null;
      }
    });
  }

  bool _validateFields() {
    setState(() {
      emailError = null;
      passwordError = null;

      if (emailController.text.trim().isEmpty) {
        emailError = '';
      }

      if (passwordController.text.trim().isEmpty) {
        passwordError = '';
      }
    });

    return emailError == null && passwordError == null;
  }


  Future<void> loginUser() async {
    if (!_validateFields()) {
      return;
    }

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    setState(() {
      isLoading = true;
    });

    final response = await authUser.callApi(
      method: "POST",
      api: "login",
      requireAuth: false, // 🔥 login does NOT need token
      data: {
        "email": email,
        "password": password,
      },
    );

    setState(() {
      isLoading = false;
    });

    if (response != null && response["status"] == 1) {
      final token = response["access_token"];
      final userData = response["data"];
      print("USER DATA: $userData");
      final fullName = userData["name"] ?? "";
      final nameParts = fullName.split(" ");

      await userSession.setUser(
        userId: userData["id"].toString(),
        authToken: token,
        firstName: nameParts.isNotEmpty ? nameParts[0] : "",
        lastName: nameParts.length > 1 ? nameParts[1] : "",
        email: userData["email"],
        address: userData["address"],
        country: userData["country"],
        avatar: userData["avatar"],
      );

// Save minimal data in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("auth_token", token);
      await prefs.setString("user_data", jsonEncode(userData));


      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response["message"] ??
                t("Logged in successfully"),
          ),
          backgroundColor: AppColors.primary,
        ),
      );

      if (widget.redirectToRating && widget.lotToken != null) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
              (route) => false,
        );

        Future.microtask(() {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(
                token: widget.lotToken!,
              ),
            ),
          );
        });

        return;
      }
      else {
        // Normal login → go to Dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
      }

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response?["message"] ??
                t("Login failed"),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor, // soft beige background
      body: Stack(
        children: [

          /// 🔵 Top Green Curved Background (Exact Style)
          Positioned(
            top: -220,
            left: -80,
            child: Stack(
              children: [

                /// Light green outer curve
                Container(
                  height: 320,
                  width: 320,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF9CCC2E), // light green shade
                  ),
                ),

                /// Dark green inner curve
                Positioned(
                  top: 25,
                  left: 25,
                  child: Container(
                    height: 280,
                    width: 280,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF5E8E06), // darker green shade
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// 🔵 Login Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const SizedBox(height: 160),

                  /// Title
                  Text(
                    t("Account Login"),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 0),

                  Text(
                    t("Ready to continue your journey"),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// 🔹 Email Field
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9F0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: emailError != null
                            ? Colors.red
                            : Colors.grey.shade300,
                        width: emailError != null ? 1.5 : 1,
                      ),
                    ),
                    child: TextField(
                      controller: emailController,
                      focusNode: _emailFocusNode,
                      keyboardType: TextInputType.emailAddress,
                      cursorColor: AppColors.primary,
                      cursorHeight: 20,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.mail_outline,
                          color: emailError != null
                              ? Colors.red
                              : AppColors.primary,
                          size: 20,
                        ),
                        hintText: t("Email"),
                        hintStyle: TextStyle(
                          color: emailError != null
                              ? Colors.red
                              : AppColors.primary,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onChanged: (value) => _clearFieldError('email'),
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// 🔹 Password Field
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9F0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: passwordError != null
                            ? Colors.red
                            : Colors.grey.shade300,
                        width: passwordError != null ? 1.5 : 1,
                      ),
                    ),
                    child: TextField(
                      controller: passwordController,
                      focusNode: _passwordFocusNode,
                      obscureText: obscurePassword,
                      cursorColor: AppColors.primary,
                      cursorHeight: 20,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: passwordError != null
                              ? Colors.red
                              : AppColors.primary,
                          size: 20,
                        ),
                        hintText: t("Password"),
                        hintStyle: TextStyle(
                          color: passwordError != null
                              ? Colors.red
                              : AppColors.primary,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 14),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                        ),
                      ),
                      onChanged: (value) => _clearFieldError('password'),
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ResetOtpScreen(),
                          ),
                        );
                      },
                      child: Text(
                        t("Forgot Password?"),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  /// 🔹 Proceed Button (Gradient + Rounded)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: isLoading ? null : loginUser,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.secondary,
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            t("Proceed"),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// Signup Text
                  Center(
                    child: GestureDetector(
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RegisterScreen(
                              redirectToRating: widget.redirectToRating,
                              lotToken: widget.lotToken,
                            ),
                          ),
                        );

                        if (result == true) {
                          Navigator.pop(context, true);
                        }
                      },
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: "${t("dont_have_an_account")}? ",
                            ),
                            TextSpan(
                              text: t("Signup"),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

}