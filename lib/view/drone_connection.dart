import 'package:drone_app/control/drone_connction_controller.dart';
import 'package:drone_app/theme/colors.dart';
import 'package:drone_app/theme/text_style.dart';
import 'package:drone_app/view/change_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class DroneConnectionScreen extends StatelessWidget {
  DroneConnectionScreen({super.key});

  final DroneConnectionController controller =
      Get.put(DroneConnectionController());

  @override
  Widget build(BuildContext context) {

    /// ✅ React to connection change (SAFE)
    ever(controller.isConnected, (bool connected) {
      if (connected) {
        Get.off(() => MainNavigationScreen());
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.icon),
        title: Text("Drone Connection", style: AppText.heading1),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [

            /// Wi-Fi Connection Card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                  )
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(15.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        Icon(Icons.wifi, color: AppColors.primaryAccent),
                        SizedBox(width: 10.w),
                        Text("Wi-Fi Hotspot", style: AppText.heading2),
                      ],
                    ),

                    SizedBox(height: 15.h),

                    /// IP Address
                    TextField(
                      controller: controller.ipController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "IP Address",
                        hintStyle: AppText.bodySecondary,
                        fillColor: AppColors.surface1,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    /// Port
                    TextField(
                      controller: controller.portController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "Port",
                        hintStyle: AppText.bodySecondary,
                        fillColor: AppColors.surface1,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    /// Connect Button
                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15.r),
                          ),
                        ),
                        onPressed: controller.connectToDrone,
                        child: Text("Connect", style: AppText.buttonPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20.h),

            /// Connection Status Card
            Obx(() => Container(
              width: double.infinity,
              height: 50.h,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(15.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: Row(
                children: [
                  Icon(
                    Icons.wifi,
                    color: controller.isConnected.value
                        ? AppColors.success
                        : AppColors.emergency,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    controller.connectionStatusText.value,
                    style: controller.isConnected.value
                        ? AppText.status
                        : AppText.error,
                  ),
                ],
              ),
            )),

            SizedBox(height: 30.h),

            Image.asset(
              "assets/drone_sketch.png",
              height: 220.h,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}