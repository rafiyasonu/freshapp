import 'package:flutter/material.dart';
import 'package:freshapp/features/auth/login.dart';
import '../../core/localization/t.dart';
import '../../core/theme/colors.dart';
import '../../utils/auth_user.dart';

class SetNewPasswordScreen extends StatefulWidget {
  final String email;
  final String resetToken;

  const SetNewPasswordScreen({
    super.key,
    required this.email,
    required this.resetToken,
  });

  @override
  State<SetNewPasswordScreen> createState() =>
      _SetNewPasswordScreenState();
}

class _SetNewPasswordScreenState
    extends State<SetNewPasswordScreen> {

  final TextEditingController newPasswordController =
  TextEditingController();
  final TextEditingController confirmPasswordController =
  TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  String? passwordError;
  String? confirmPasswordError;

  void _clearFieldError(String field) {
    setState(() {
      if (field == "password") passwordError = null;
      if (field == "confirm") confirmPasswordError = null;
    });
  }

  bool _validate() {
    setState(() {
      passwordError = null;
      confirmPasswordError = null;

      if (newPasswordController.text.isEmpty) {
        passwordError = t("Enter new password");
      } else if (newPasswordController.text.length < 6) {
        passwordError = t("Minimum 6 characters required");
      }

      if (confirmPasswordController.text.isEmpty) {
        confirmPasswordError = t("Please confirm password");
      } else if (newPasswordController.text !=
          confirmPasswordController.text) {
        confirmPasswordError = t("Passwords do not match");
      }
    });

    return passwordError == null &&
        confirmPasswordError == null;
  }

  Future<void> _resetPassword() async {
    if (!_validate()) return;

    setState(() => isLoading = true);

    final response = await AuthUser().callApi(
      method: "POST",
      api: "password/reset",
      requireAuth: false,
      data: {
        "email": widget.email.trim().toLowerCase(),
        "reset_token": widget.resetToken,
        "password": newPasswordController.text,
        "password_confirmation":
        confirmPasswordController.text,
      },
    );

    setState(() => isLoading = false);

    if (response != null &&
        (response["status"] == 1 ||
            response["status"] == true)) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              response["message"] ??
                  t("Password reset successfully")),
          backgroundColor: AppColors.primary,
        ),
      );

      await Future.delayed(const Duration(seconds: 1));

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text(response?["message"] ?? t("Password reset failed")),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      body: Stack(
        children: [

          /// ================= MAIN CONTENT =================
          SafeArea(
            child: SingleChildScrollView(
              padding:
              const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  const SizedBox(height: 90),

                 Text(
                    t("Set New Password"),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  Text(
                    t("Create a strong password"),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// New Password
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      _buildModernField(
                        controller:
                        newPasswordController,
                        hint: t("New Password"),
                        icon: Icons.lock_outline,
                        obscure: obscurePassword,
                        hasError: passwordError != null,
                        onChanged: (v) =>
                            _clearFieldError("password"),
                        suffix: IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword =
                              !obscurePassword;
                            });
                          },
                        ),
                      ),
                      if (passwordError != null)
                        Padding(
                          padding:
                          const EdgeInsets.only(top: 5),
                          child: Text(
                            passwordError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  /// Confirm Password
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      _buildModernField(
                        controller:
                        confirmPasswordController,
                        hint: t("Confirm Password"),
                        icon: Icons.lock_outline,
                        obscure: obscureConfirmPassword,
                        hasError:
                        confirmPasswordError != null,
                        onChanged: (v) =>
                            _clearFieldError("confirm"),
                        suffix: IconButton(
                          icon: Icon(
                            obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              obscureConfirmPassword =
                              !obscureConfirmPassword;
                            });
                          },
                        ),
                      ),
                      if (confirmPasswordError != null)
                        Padding(
                          padding:
                          const EdgeInsets.only(top: 5),
                          child: Text(
                            confirmPasswordError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  /// Reset Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(40),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed:
                      isLoading ? null : _resetPassword,
                      child: Ink(
                        decoration:
                        const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.secondary
                            ],
                          ),
                          borderRadius:
                          BorderRadius.all(
                              Radius.circular(40)),
                        ),
                        child: Center(
                          child: isLoading
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : Text(
                            t("Reset Password"),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                              FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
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
                Container(
                  height: 320,
                  width: 320,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF9CCC2E),
                  ),
                ),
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
    Widget? suffix,
    bool hasError = false,
    Function(String)? onChanged,
  }) {
    final borderColor =
    hasError ? Colors.red : Colors.grey.shade300;

    final iconColor =
    hasError ? Colors.red : AppColors.primary;

    final hintColor =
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
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}