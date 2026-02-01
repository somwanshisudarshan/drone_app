import 'package:drone_app/control/car_controller.dart';
import 'package:drone_app/control/spayer_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../theme/colors.dart';
import '../theme/text_style.dart';

class SprayingSpreaderScreen extends StatefulWidget {
  const SprayingSpreaderScreen({super.key});

  @override
  State<SprayingSpreaderScreen> createState() =>
      _SprayingSpreaderScreenState();
}

class _SprayingSpreaderScreenState extends State<SprayingSpreaderScreen> {
  late final SprayingSpreaderController controller;

  final CarControlController carController =
      Get.put(CarControlController());

  @override
  void initState() {
    super.initState();
    controller = Get.put(SprayingSpreaderController());
  }

  @override
  void dispose() {
    Get.delete<SprayingSpreaderController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: AppColors.icon),
        title: Text("Spraying & Spreader", style: AppText.heading1),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            _sprayControlCard(),
            SizedBox(height: 18.h),
            _connectionCard(),
            SizedBox(height: 18.h),
            _categoryChips(),
          ],
        ),
      ),
    );
  }

  // ================= SPRAY CONTROL CARD =================
  Widget _sprayControlCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // -------- ON / OFF --------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.power_settings_new,
                      color: AppColors.primaryAccent),
                  SizedBox(width: 8.w),
                  Text("ON / OFF", style: AppText.heading2),
                ],
              ),

              /// ✅ FIXED SWITCH
              Obx(() => Switch(
                    value: carController.grassMotorOn.value,
                    activeColor: AppColors.primaryAccent,
                    onChanged: (_) {
                      if (!controller.isArmed.value) {
                        Get.snackbar(
                          "Safety Lock",
                          "Please Arm system first",
                        );
                        return;
                      }

                      carController.toggleGrassMotor();
                    },
                  )),
            ],
          ),

          SizedBox(height: 10.h),

          // -------- FLOW RATE --------
          Row(
            children: [
              Text("Flow rate", style: AppText.bodySecondary),
              SizedBox(width: 12.w),
              Expanded(
                child: Container(
                  height: 10.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF7ED6E6),
                        Color(0xFF5CC3D6),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Obx(() => Text(
                    "${controller.flowRatePercent}%",
                    style: AppText.heading2,
                  )),
            ],
          ),

          SizedBox(height: 8.h),

          Obx(() => Slider(
                value: controller.flowRate.value,
                onChanged: controller.updateFlowRate,
                activeColor: AppColors.primaryAccent,
                inactiveColor: AppColors.border,
              )),

          SizedBox(height: 14.h),

          _armDisarmButtons(),

          SizedBox(height: 10.h),

          // -------- FOOTER --------
          Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle,
                          color: AppColors.primaryAccent, size: 18),
                      SizedBox(width: 6.w),
                      Text(
                        "${controller.tankLevelPercent}% Tank Level",
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ],
              )),
        ],
      ),
    );
  }

  // ================= ARM / DISARM =================
  Widget _armDisarmButtons() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52.h,
            child: Obx(() => ElevatedButton(
                  onPressed:
                      controller.isArmed.value ? null : controller.armSystem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Text("Arm", style: AppText.buttonPrimary),
                )),
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: SizedBox(
            height: 52.h,
            child: Obx(() => OutlinedButton(
                  onPressed: controller.isArmed.value
                      ? controller.disarmSystem
                      : null,
                  child: Text("Disarm", style: AppText.buttonSecondary),
                )),
          ),
        ),
      ],
    );
  }

  // ================= CONNECTION =================
  Widget _connectionCard() {
    return Obx(() => Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              Icon(
                Icons.circle,
                size: 14,
                color: carController.isConnected.value
                    ? Colors.green
                    : Colors.red,
              ),
              SizedBox(width: 10.w),
              Text(
                carController.isConnected.value
                    ? "Connected"
                    : "Not Connected",
                style: AppText.body,
              ),
            ],
          ),
        ));
  }

  // ================= CHIPS =================
  Widget _categoryChips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _chip("Farm", Icons.eco),
        _chip("Seeds", Icons.grass),
        _chip("Vera", Icons.water_drop),
      ],
    );
  }

  Widget _chip(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryAccent),
        SizedBox(width: 6.w),
        Text(label, style: AppText.bodySecondary),
      ],
    );
  }
}
