import 'package:drone_app/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class AppText {
  // ================= HEADINGS =================

  /// App title / Splash title
  static  TextStyle appTitle = TextStyle(
    fontSize: 30.sp,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing:0.5,
  );

  /// Screen main headings
  static  TextStyle heading1 = TextStyle(
    fontSize: 22.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Section headings / Card titles
  static TextStyle heading2 = TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ================= BODY TEXT =================

  /// Primary body text
  static TextStyle body = TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  /// Secondary / hint text
  static TextStyle bodySecondary = TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
   // height: 1.4,
  );

  // ================= BUTTON TEXT =================

  /// Primary button text
  static TextStyle buttonPrimary = TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.6,
  );

  /// Secondary button text
  static TextStyle buttonSecondary = TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryAccent,
  );

  // ================= STATUS & LABELS =================

  /// Status indicators (Connected, Armed, etc.)
  static TextStyle status = TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.success,
  );

  /// Warning text (Low battery, sensor alert)
  static TextStyle warning = TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.warning,
  );

  /// Error / emergency text
  static TextStyle error = TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.error,
  );

  // ================= SMALL TEXT =================

  /// Captions, timestamps
  static TextStyle caption = TextStyle(
    fontSize: 11.sp,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );

  /// Input field labels
  static TextStyle inputLabel = TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  /// Input field text
  static TextStyle inputText = TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );
}
