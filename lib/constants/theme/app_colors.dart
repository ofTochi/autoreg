import 'package:flutter/material.dart';

class AppColors {
  // -------------------------
  // Primary Brand Colors
  // -------------------------
  static const Color primary = Color(0xFF0066FF);
  static const Color primaryLight = Color(0xFF4D9AFF);
  static const Color primaryDark = Color(0xFF0047B3);

  static const Color secondary = Color(0xFF00CC99);
  static const Color secondaryLight = Color(0xFF66E0C3);
  static const Color secondaryDark = Color(0xFF009966);

  // -------------------------
  // Backgrounds & Surfaces
  // -------------------------
  static const Color background = Color(0xFFF5F7FA); // scaffold
  static const Color cardBackground = Colors.white; // cards
  static const Color surface = Color(0xFFEFF3F8); // subtle containers
  // Add this for shared UI elements
  static const Color surfacePrimary = primary;

  // -------------------------
  // Text
  // -------------------------
  static const Color textPrimary = Color(0xFF111111); // main text
  static const Color textSecondary = Color(
    0xFF555555,
  ); // secondary text / description
  static const Color textHint = Color(0xFFAAAAAA); // placeholder or hint
  static const Color textOnPrimary =
      Colors.white; // for buttons/appbar on primary

  // -------------------------
  // Feedback / Status
  // -------------------------
  static const Color success = Color(0xFF28A745);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFDC3545);

  // -------------------------
  // Dividers / Shadows
  // -------------------------
  static const Color divider = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x22000000); // semi-transparent black
}
