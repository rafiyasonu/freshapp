import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';
import 'package:freshapp/features/auth/otp_screen.dart';import '../../core/localization/t.dart';


import '../../utils/auth_user.dart';

class ResetOtpScreen extends StatefulWidget {
  const ResetOtpScreen({super.key});

  @override
  State<ResetOtpScreen> createState() => _ResetOtpScreenState();
}

class _ResetOtpScreenState extends State<ResetOtpScreen> {
  final TextEditingController emailController = TextEditingController();

  bool isSending = false;
  bool emailRequiredError = false;
  String? emailFormatError;

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  void _clearEmailError() {
    setState(() {
      emailRequiredError = false;
      emailFormatError = null;
    });
  }

  bool _validate() {
    setState(() {
      emailRequiredError = false;
      emailFormatError = null;

      if (emailController.text.isEmpty) {
        emailRequiredError = true;
      } else if (!_isValidEmail(emailController.text.trim())) {
        emailFormatError = t("Invalid email",
        );
      }
    });

    return !emailRequiredError && emailFormatError == null;
  }

  Future<void> _sendOtp() async {
    if (!_validate()) return;

    setState(() {
      isSending = true;
    });

    try {
      final response = await AuthUser().callApi(
        method: "POST",
        api: "password/send-otp",
        data: {
          "email": emailController.text.trim().toLowerCase(),
        },
        requireAuth: false, // 🔥 IMPORTANT
      );

      setState(() {
        isSending = false;
      });

      if (response != null &&
          (response["status"] == 1 || response["status"] == true)) {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response["message"] ??
                  t("OTP sent successfully"),
            ),
            backgroundColor: AppColors.primary,
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VerifyOtpScreen(
              email: emailController.text.trim().toLowerCase(),
            ),
          ),
        );

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response?["message"] ??
                  t("Failed to send OTP"),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        isSending = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t("Something went wrong"),
            ),
          )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      body: Stack(
        children: [

          /// ================= MAIN CONTENT =================
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const SizedBox(height: 100),

                  Text(
                    t("Reset Password"),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    t("Enter your registered email to receive OTP",
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Email Field
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildModernField(
                        controller: emailController,
                        hint: t("Email"),
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        hasError:
                        emailRequiredError || emailFormatError != null,
                        onChanged: (v) => _clearEmailError(),
                      ),

                      if (emailFormatError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            emailFormatError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  /// Send OTP Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: isSending ? null : _sendOtp,
                      child: Ink(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.secondary,
                            ],
                          ),
                          borderRadius:
                          BorderRadius.all(Radius.circular(40)),
                        ),
                        child: Center(
                          child: isSending
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : Text(
                            t("Send OTP"),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Back to Login
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text.rich(
                        TextSpan(
                          text: "${t("Back to ")} ",
                          style: const TextStyle(color: Colors.black54),
                          children: [
                            TextSpan(
                              text: t("Login"),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// ================= TOP CURVED BACKGROUND =================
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
                    color: Color(0xFF9CCC2E),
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
                      color: Color(0xFF5E8E06),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    bool hasError = false,
    TextInputType? keyboardType,
    Function(String)? onChanged,
  }) {
    final Color borderColor =
    hasError ? Colors.red : Colors.grey.shade300;

    final Color iconColor =
    hasError ? Colors.red : AppColors.primary;

    final Color hintColor =
    hasError ? Colors.red : AppColors.primary;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: hasError ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        cursorColor: AppColors.primary,
        cursorHeight: 20,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: hintColor,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}