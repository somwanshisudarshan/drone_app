import 'package:flutter/material.dart';

class AppColors {
  // ================= PRIMARY BRAND COLORS =================

  /// Main app color (AppBar, BottomNav, Headers)
  static const Color primary = Color(0xFF0F172A); // Midnight Blue

  /// Primary action buttons, toggles, active states
  static const Color primaryAccent = Color(0xFF22C1A1); // Sky Teal

  /// Live indicators, GPS, camera highlights
  static const Color secondaryAccent = Color(0xFF38BDF8); // Electric Blue


  // ================= BACKGROUND & SURFACE =================

  /// Main app background
  static const Color background = Color(0xFFF8FAFC); // Soft Cloud White

  /// Card, container backgrounds
  static const Color surface =Colors.white; 
  static Color surface1 = Color.fromARGB(255, 242, 244, 247);// Light Slate

  /// Dark mode background (optional)
  static const Color darkBackground = Color(0xFF020617);


  // ================= TEXT COLORS =================

  /// Main readable text
  static const Color textPrimary = Color(0xFF111827); // Charcoal Black

  /// Secondary text, labels
  static const Color textSecondary = Color(0xFF6B7280); // Cool Gray

  /// Text on dark backgrounds
  static const Color textOnDark = Color(0xFFE5E7EB);


  // ================= STATUS & ALERT COLORS =================

  /// Connected, success, safe state
  static const Color success = Color(0xFF16A34A); // Green

  /// Warning, low battery, caution
  static const Color warning = Color(0xFFFACC15); // Amber

  /// Error, fire detected, emergency
  static const Color error = Color(0xFFDC2626); // Red

  /// Emergency / Stop button
  static const Color emergency = Color(0xFFF97316); // Sunrise Orange


  // ================= ICON & BORDER COLORS =================

  /// Default icon color
  static const Color icon = Color(0xFF334155);

  /// Active icon color
  static const Color iconActive = primaryAccent;

  /// Divider / border color
  static const Color border = Color(0xFFCBD5E1);


  // ================= SPECIAL UI ELEMENTS =================

  /// Camera lens glow
  static const Color cameraGlow = Color(0xFF22D3EE);

  /// GPS marker color
  static const Color gpsMarker = Color(0xFF0284C7);

  /// Disabled buttons
  static const Color disabled = Color(0xFF9CA3AF);
}
