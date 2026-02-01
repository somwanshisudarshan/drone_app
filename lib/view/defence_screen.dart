import 'package:drone_app/control/defence_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:drone_app/theme/colors.dart';
import 'package:drone_app/theme/text_style.dart';

class DefenseScreen extends StatelessWidget {
  DefenseScreen({super.key});

  final DefenseController controller = Get.put(DefenseController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.icon),
        title: Text("Defense", style: AppText.heading1),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [

            /// ================= Enemy Detection Card =================
            _card(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Enemy Detection", style: AppText.heading2),

                      /// SWITCH CONTROLS START/STOP
                      Obx(() => Switch(
                            value: controller.detectionEnabled.value,
                            activeColor: AppColors.primaryAccent,
                            onChanged: controller.toggleDetection,
                          )),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  _infoRow("Status", controller.statusText),
                  _infoRow("Detection Radius", controller.detectionRadiusText),
                  _infoRow("Sensor", controller.sensorText),
                ],
              ),
            ),

            SizedBox(height: 16.h),

            /// ================= Live Detection Card =================
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Live Detection", style: AppText.heading2),
                  SizedBox(height: 10.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(() => _badge(controller.threatLevelText.value)),
                      Obx(() => Text(
                            "Distance: ${controller.distanceText.value}",
                            style: AppText.body,
                          )),
                    ],
                  ),

                  SizedBox(height: 6.h),

                  Obx(() => Text(
                        "Direction: ${controller.directionText.value}",
                        style: AppText.bodySecondary,
                      )),
                ],
              ),
            ),

            SizedBox(height: 16.h),

            /// ================= Enemy Detected Action Card =================
            Obx(() => controller.enemyDetected.value
                ? _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Enemy Detected", style: AppText.heading2),
                        SizedBox(height: 6.h),

                        Text(
                          "Distance: ${controller.distanceText.value}",
                          style: AppText.body,
                        ),

                        SizedBox(height: 14.h),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: controller.engageEnemy,
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: AppColors.primaryAccent,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                ),
                                child: Text(
                                  "Engage",
                                  style: AppText.buttonSecondary,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: controller.ignoreEnemy,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryAccent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                ),
                                child: Text(
                                  "Ignore",
                                  style: AppText.buttonPrimary,
                                ),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  )
                : const SizedBox()),

            SizedBox(height: 24.h),

            /// ================= Start/Stop Detection Button =================
            SizedBox(
              width: double.infinity,
              height: 52.h,
              child: Obx(() => ElevatedButton(
                    onPressed: () => controller.toggleDetection(
                        !controller.detectionEnabled.value),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.r),
                      ),
                    ),
                    child: Text(
                      controller.detectionEnabled.value
                          ? "Stop Detection"
                          : "Start Detection",
                      style: AppText.buttonPrimary,
                    ),
                  )),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= Reusable Widgets =================

  Widget _card({required Widget child}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _infoRow(String label, RxString value) {
    return Obx(() => Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppText.bodySecondary),
              Text(value.value, style: AppText.body),
            ],
          ),
        ));
  }

  Widget _badge(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(text.toUpperCase(), style: AppText.warning),
    );
  }
}