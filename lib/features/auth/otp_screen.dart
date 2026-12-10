import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:freshapp/core/theme/colors.dart';
import 'package:freshapp/features/auth/set_new_password.dart';
import '../../core/localization/t.dart';
import '../../utils/auth_user.dart';

class VerifyOtpScreen extends StatefulWidget {
  final String email;

  const VerifyOtpScreen({super.key, required this.email});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {

  final List<TextEditingController> otpControllers =
  List.generate(6, (_) => TextEditingController());

  final List<FocusNode> focusNodes =
  List.generate(6, (_) => FocusNode());

  bool isSubmitting = false;

  int secondsRemaining = 60;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    secondsRemaining = 60;
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining == 0) {
        timer.cancel();
      } else {
        setState(() {
          secondsRemaining--;
        });
      }
    });
  }

  String getOtp() {
    return otpControllers.map((c) => c.text).join();
  }

  Future<void> _resendOtp() async {
    if (secondsRemaining > 0) return;

    final response = await AuthUser().callApi(
      method: "POST",
      api: "password/send-otp",
      data: {"email": widget.email},
      requireAuth: false,
    );

    if (response != null &&
        (response["status"] == 1 || response["status"] == true)) {

      // ✅ CLEAR OTP FIELDS
      for (var controller in otpControllers) {
        controller.clear();
      }

      // ✅ Move focus to first box
      focusNodes[0].requestFocus();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response["message"] ?? t("OTP resent successfully")),
          backgroundColor: AppColors.primary,
        ),
      );

      startTimer();
    }
  }

  Future<void> _submit() async {
    final otp = getOtp();

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t("Enter 6 digit OTP")),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    final response = await AuthUser().callApi(
      method: "POST",
      api: "password/verify-otp",
      data: {
        "email": widget.email.trim().toLowerCase(),
        "otp": otp,
      },
      requireAuth: false,
    );

    setState(() {
      isSubmitting = false;
    });

    if (response != null &&
        (response["status"] == 1 || response["status"] == true)) {

      final resetToken = response["data"]?["reset_token"];

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response["message"] ?? t("OTP verified successfully")),
          backgroundColor: AppColors.primary,
          duration: const Duration(seconds: 2),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 1000));

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SetNewPasswordScreen(
            email: widget.email,
            resetToken: resetToken,   // 👈 IMPORTANT (from API response)
          ),
        ),
      );

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response?["message"] ?? t("Invalid OTP")),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    for (var c in otpControllers) {
      c.dispose();
    }
    for (var f in focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      body: Stack(
        children: [

          /// MAIN CONTENT
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const SizedBox(height: 100),

                  Text(
                    t("Verify OTP"),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "${t("Enter the 6 digit code sent to")}\n${widget.email}",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// OTP BOXES
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return _buildOtpBox(index);
                    }),
                  ),

                  const SizedBox(height: 15),

                  /// RESEND OTP
                  Center(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        splashFactory: NoSplash.splashFactory,
                        overlayColor: Colors.transparent,
                      ),
                      onPressed: secondsRemaining == 0 ? _resendOtp : null,
                      child: Text(
                        secondsRemaining == 0
                            ? t("Resend OTP")
                            :   "${t("Resend in")} 00:${secondsRemaining.toString().padLeft(2, '0')}",
                        style: TextStyle(
                          color: secondsRemaining == 0
                              ? AppColors.primary
                              : Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// VERIFY BUTTON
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
                      onPressed: isSubmitting ? null : _submit,
                      child: Ink(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.secondary
                            ],
                          ),
                          borderRadius:
                          BorderRadius.all(Radius.circular(40)),
                        ),
                        child: Center(
                          child: isSubmitting
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : Text(
                            t("Verify OTP"),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// TOP CURVED BACKGROUND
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

  Widget _buildOtpBox(int index) {
    return SizedBox(
      width: 45,
      height: 45,
      child: Focus(
        onKey: (FocusNode node, RawKeyEvent event) {
          if (event is RawKeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace) {

            if (otpControllers[index].text.isEmpty && index > 0) {
              focusNodes[index - 1].requestFocus();
              otpControllers[index - 1].clear();
            }
          }
          return KeyEventResult.ignored;
        },
        child: TextField(
          controller: otpControllers[index],
          focusNode: focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          cursorColor: AppColors.primary,
          cursorHeight: 16,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            counterText: "",
            filled: true,
            fillColor: const Color(0xFFFFF9F0),
            contentPadding: EdgeInsets.zero,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
          onChanged: (value) {
            if (value.isNotEmpty && index < 5) {
              focusNodes[index + 1].requestFocus();
            }

            if (index == 5 && value.isNotEmpty) {
              _submit();
            }
          },
        ),
      ),
    );
  }
}