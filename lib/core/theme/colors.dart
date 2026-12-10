import 'package:flutter/material.dart';

class AppColors {
  // ==============================
  // 🌿 BRAND GREENS (From ScanScreen)
  // ==============================

  /// Logo / Dark Heading Green
  static const Color primary = Color(0xFF216011);

  /// Secondary Heading Green
  static const Color secondary = Color(0xFF6C8603);

  /// Gradient Start (QR Card)
  static const Color gradientStart = Color(0xFF216011);

  /// Gradient End (QR Card)
  static const Color gradientEnd = Color(0xFF6C8603);

  /// Shared Green Gradient
  static const LinearGradient mainGreenGradient = LinearGradient(
    colors: [
      gradientStart,
      gradientEnd,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ==============================
  // 🎨 BACKGROUNDS
  // ==============================

  /// Main App Background (ScanScreen)
  // static const LinearGradient backgroundGradient = LinearGradient(
  //   colors: [
  //     Color(0xFFFAEFE0),
  //     Color(0xFFFFF7EB),
  //     Color(0xFFFAEFE0),
  //     Color(0xFFFFF7EB),
  //
  //   ],
  //   begin: Alignment.topLeft,
  //   end: Alignment.bottomRight,
  // );

  /// Feature Box Light Green
  static const Color lightGreenBox = Color(0xFFE6EBDA);
  static const Color backGroundColor = Color(0xFFFBF3E5);
  /// Card Background (QR inner white box)
  static const Color cardColor = Colors.white;

  /// Border Color (Language selector)
  static const Color borderColor = Color(0xFFD8D7D7);

  // ==============================
  // ✍ TEXT COLORS
  // ==============================

  /// Main Heading Text
  static const Color textPrimary = Colors.black87;

  /// Sub Heading / Medium Text
  static const Color textSecondary = Color(0xFF4F4F4F);

  /// White Text (On Gradient)
  static const Color textOnPrimary = Colors.white;

  // ==============================
  // 🔘 BUTTONS
  // ==============================

  static const Color buttonPrimary = gradientStart;
  static const Color buttonText = Colors.white;

  // ==============================
  // 🚦 STATUS COLORS
  // ==============================

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFE53935);

  /// Rating Star Yellow
  static const Color rating = Color(0xFFFFC107);
}
