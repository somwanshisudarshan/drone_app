import 'package:drone_app/theme/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../theme/colors.dart';


class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ---------------- APP BAR ----------------
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading:  GestureDetector(
          onTap:()=>Get.back(),
          child: Icon(Icons.arrow_back, color: AppColors.icon)),
        title: Text("Settings", style: AppText.heading1),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.settings, color: AppColors.icon),
          )
        ],
      ),

      // ---------------- BODY ----------------
      body: Column(
        children: [
          
          
          // -------- SETTINGS LIST --------
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                _settingsTile(
                  icon: Icons.tune,
                  iconBg: AppColors.primaryAccent,
                  title: "Sensor Calibration",
                ),
                SizedBox(height: 14.h),

                _settingsTile(
                  icon: Icons.settings_input_component,
                  iconBg: AppColors.icon,
                  title: "Motor & ESC Calibration",
                ),
                SizedBox(height: 14.h),

                _settingsTile(
                  icon: Icons.camera_alt,
                  iconBg: AppColors.icon,
                  title: "Camera Settings",
                ),
                SizedBox(height: 14.h),

                _settingsTile(
                  icon: Icons.settings,
                  iconBg: AppColors.icon,
                  title: "General Settings",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= SETTINGS TILE =================
  Widget _settingsTile({
    required IconData icon,
    required Color iconBg,
    required String title,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // -------- ICON BOX --------
          Container(
            height: 36.sp,
            width: 36.sp,
            decoration: BoxDecoration(
              color: iconBg.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: iconBg, size: 20),
          ),

          SizedBox(width: 14.w),

          // -------- TITLE --------
          Expanded(
            child: Text(
              title,
              style: AppText.body.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // -------- ARROW --------
          const Icon(
            Icons.chevron_right,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
