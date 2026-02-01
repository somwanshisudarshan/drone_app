import 'package:drone_app/control/firdetection_controller.dart';
import 'package:drone_app/theme/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../theme/colors.dart';

class FireDetectionScreen extends StatefulWidget {
  const FireDetectionScreen({super.key});

  @override
  State<FireDetectionScreen> createState() => _FireDetectionScreenState();
}

class _FireDetectionScreenState extends State<FireDetectionScreen> {
  late FireDetectionController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(FireDetectionController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ---------------- APP BAR ----------------
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.icon),
          onPressed: () => Get.back(),
        ),
        title: Text("Fire Detection", style: AppText.heading1),
        actions: [
          Obx(() => Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.wifi,
                      color: controller.isConnected.value
                          ? Colors.green
                          : Colors.red,
                      size: 20,
                    ),
                    SizedBox(width: 12.w),
                    const Icon(Icons.settings, color: AppColors.icon),
                  ],
                ),
              )),
        ],
      ),

      // ---------------- BODY (FIXED OVERFLOW) ----------------
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 24.h),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  _autoExtinguisherCard(),
                  SizedBox(height: 16.h),
                  _temperatureCard(),
                ],
              ),
            ),

            _fireStatusIndicator(),
            _debugInfoCard(),

            Padding(
              padding: EdgeInsets.all(16.w),
              child: _returnHomeButton(),
            ),
          ],
        ),
      ),
    );
  }

  // ================= FIRE STATUS INDICATOR =================
  Widget _fireStatusIndicator() {
    return Obx(() => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            color: controller.fireDetected.value
                ? AppColors.emergency.withOpacity(0.2)
                : Colors.green.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: controller.fireDetected.value
                  ? AppColors.emergency
                  : Colors.green,
              width: 2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                controller.fireDetected.value
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle,
                color: controller.fireDetected.value
                    ? AppColors.emergency
                    : Colors.green,
              ),
              SizedBox(width: 10.w),
              Text(
                controller.fireStatus,
                style: AppText.heading2.copyWith(
                  color: controller.fireDetected.value
                      ? AppColors.emergency
                      : Colors.green,
                ),
              ),
            ],
          ),
        ));
  }

  // ================= AUTO EXTINGUISHER =================
  Widget _autoExtinguisherCard() {
    return Obx(() => GestureDetector(
          onTap: controller.toggleAutoExtinguisher,
          child: Container(
            height: 64.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              gradient: LinearGradient(
                colors: controller.autoExtinguisherActive.value
                    ? [AppColors.emergency, const Color(0xFFF59E0B)]
                    : [Colors.grey.shade600, Colors.grey.shade400],
              ),
              boxShadow: [
                BoxShadow(
                  color: controller.autoExtinguisherActive.value
                      ? AppColors.emergency.withOpacity(0.35)
                      : Colors.grey.withOpacity(0.2),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    controller.autoExtinguisherActive.value
                        ? Icons.local_fire_department
                        : Icons.block,
                    color: Colors.white,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    controller.autoExtinguisherActive.value
                        ? "AUTO EXTINGUISHER ACTIVE"
                        : "AUTO EXTINGUISHER OFF",
                    style: AppText.buttonPrimary,
                  ),
                ],
              ),
            ),
          ),
        ));
  }

  // ================= TEMPERATURE CARD =================
  Widget _temperatureCard() {
    return Obx(() => Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              _tempItem(
                value: "${controller.temperature1.value.toStringAsFixed(1)}°C",
                label: "Sensor 1",
                icon: Icons.local_fire_department,
                isHot: controller.temperature1.value > 50,
              ),
              Container(
                height: 60.h,
                width: 1,
                color: AppColors.border,
                margin: EdgeInsets.symmetric(horizontal: 18.w),
              ),
              _tempItem(
                value: "${controller.temperature2.value.toStringAsFixed(1)}°C",
                label: "Sensor 2",
                icon: Icons.local_fire_department,
                isHot: controller.temperature2.value > 50,
              ),
            ],
          ),
        ));
  }

  Widget _tempItem({
    required String value,
    required String label,
    required IconData icon,
    required bool isHot,
  }) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  color: isHot ? AppColors.emergency : AppColors.icon,
                  size: 20),
              SizedBox(width: 6.w),
              Text(
                value,
                style: AppText.heading1.copyWith(
                  color: isHot ? AppColors.emergency : null,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isHot
                  ? AppColors.emergency.withOpacity(0.15)
                  : Colors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Text(
              label,
              style: AppText.warning.copyWith(
                color: isHot ? AppColors.emergency : Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= RETURN HOME =================
  Widget _returnHomeButton() {
    return SizedBox(
      height: 54.h,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => Get.back(),
        icon: const Icon(Icons.home),
        label: Text("Return to Home", style: AppText.buttonPrimary),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryAccent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        ),
      ),
    );
  }

  // ================= DEBUG INFO CARD =================
  Widget _debugInfoCard() {
    return Obx(() => Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: controller.isConnected.value ? Colors.green : Colors.red,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Debug Info", style: AppText.heading2),
              SizedBox(height: 8.h),
              _debugRow("ESP32 IP", controller.espIP.value),
              _debugRow(
                  "Connected", controller.isConnected.value ? "Yes" : "No"),
              _debugRow("Fire",
                  controller.fireDetected.value ? "Detected" : "Safe"),
            ],
          ),
        ));
  }

  Widget _debugRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.body),
          Text(value,
              style: AppText.body.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}