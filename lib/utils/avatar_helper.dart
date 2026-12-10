import 'package:flutter/material.dart';

class AvatarHelper {
  static String getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return "";

    final cleaned = name.trim();

    // Always first 2 letters only
    return cleaned.length >= 2
        ? cleaned.substring(0, 2).toUpperCase()
        : cleaned.substring(0, 1).toUpperCase();
  }

  static Color getTextColor(String? name) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.red,
      Colors.teal,
      Colors.indigo,
      Colors.brown,
    ];

    if (name == null || name.isEmpty) return Colors.blue;

    final index = name.hashCode.abs() % colors.length;
    return colors[index];
  }

  static Color getBackgroundColor(String? name) {
    final base = getTextColor(name);
    return base.withOpacity(0.15);
  }
}