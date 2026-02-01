import 'package:drone_app/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';


class AppSnackBar {
  // ================= SUCCESS =================
  static void success(String message, {String title = "Success"}) {
    Get.snackbar(
      title,
      message,
      
      backgroundColor:AppColors.success,
      colorText: Colors.white,
      margin: EdgeInsets.all(16.w),
      borderRadius: 12.r,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      duration: const Duration(seconds: 3),
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOut,
    );
  }

  // ================= ERROR =================
  static void error(String message, {String title = "Error"}) {
    Get.snackbar(
      title,
      message,
      
      backgroundColor: AppColors.error,
      colorText: Colors.white,
      margin:  EdgeInsets.all(16.w),
      borderRadius: 12.r,
      icon: const Icon(Icons.error_outline, color: Colors.white),
      duration: const Duration(seconds: 4),
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOut,
    );
  }

  // ================= WARNING =================
  static void warning(String message, {String title = "Warning"}) {
    Get.snackbar(
      title,
      message,
      
      backgroundColor: AppColors.warning,
      colorText: AppColors.textPrimary,
      margin:EdgeInsets.all(16.w),
      borderRadius: 12.r,
      icon: const Icon(Icons.warning_amber_rounded, color: AppColors.textPrimary),
      duration: const Duration(seconds: 4),
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOut,
    );
  }

  // ================= INFO =================
  static void info(String message, {String title = "Info"}) {
    Get.snackbar(
      title,
      message,
     
      backgroundColor: AppColors.secondaryAccent,
      colorText: Colors.white,
      margin:EdgeInsets.all(16.w),
      borderRadius: 12.r,
      icon: const Icon(Icons.info_outline, color: Colors.white),
      duration: const Duration(seconds: 3),
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOut,
    );
  }
}
