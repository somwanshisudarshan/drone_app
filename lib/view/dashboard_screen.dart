import 'package:drone_app/control/dashaboard_controller.dart';
import 'package:drone_app/view/setting.dart';
import 'package:drone_app/view/sprayer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:drone_app/theme/colors.dart';
import 'package:drone_app/theme/text_style.dart';

class DashboardScreen extends StatelessWidget {
  DashboardScreen({super.key});

  // Inject controller
  final DashboardController controller =
      Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ---------------- APP BAR ----------------
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: AppColors.icon),
        centerTitle: true,
        title: Text("Dashboard", style: AppText.heading1),
        actions:[
          Padding(
            padding: EdgeInsets.only(right: 16),
            child:  GestureDetector(
              onTap: () => Get.to(()=>SettingsScreen()),
              child: Icon(Icons.settings, color: AppColors.icon)),
          )
        ],
      ),

      // ---------------- BODY ----------------
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            _batteryCard(),
            SizedBox(height: 14.h),
            _gpsCard(),
            SizedBox(height: 14.h),
            _payloadCard(),
            SizedBox(height: 14.h),
            _armDisarmButtons(),
            SizedBox(height: 14.h),
            _connectionCard(),
            // Add this below the _connectionCard() call in your Column
SizedBox(height: 16.h),

// ================= SPRAYER NAVIGATION BUTTON =================
SizedBox(
  width: double.infinity,
  height: 52.h,
  child: ElevatedButton(
    onPressed: () {
      // Navigate to your Sprayer screen
      Get.to(() => SprayingSpreaderScreen());
    },
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryAccent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26.r),
      ),
    ),
    child: Text(
      "Open Sprayer",
      style: AppText.buttonPrimary,
    ),
  ),
),
          ],
        ),
      ),


    );
  }

  // ================= BATTERY CARD =================
  Widget _batteryCard() {
    return Container(
      height: 92.h,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF164E63),
            Color(0xFF020617),
            Color(0xFF0F172A),
          ],
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            "assets/drone.png",
            height: 60.h,
          ),
          SizedBox(width: 14.w),

          // Battery %
          Obx(() => Text(
                "${(controller.batteryLevel.value * 100).toInt()}%",
                style: AppText.heading1.copyWith(
                  color: AppColors.textOnDark,
                  fontSize: 26.sp,
                ),
              )),

          SizedBox(width: 16.w),

          // Battery bar
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Obx(() => LinearProgressIndicator(
                    value: controller.batteryLevel.value,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(
                      AppColors.primaryAccent,
                    ),
                    minHeight: 8.h,
                  )),
            ),
          ),
        ],
      ),
    );
  }

  // ================= GPS CARD =================
  Widget _gpsCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Icon(Icons.gps_fixed, color: AppColors.gpsMarker),
          SizedBox(width: 12.w),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("GPS", style: AppText.heading2),
              SizedBox(height: 4.h),
              Obx(() => Text(
                    "${controller.satelliteCount.value} Sat GPS Locked",
                    style: AppText.bodySecondary,
                  )),
            ],
          ),

          const Spacer(),

          // GPS switch
          Obx(() => Switch(
                value: controller.gpsEnabled.value,
                activeColor: Colors.white,
                activeTrackColor: AppColors.primaryAccent,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: AppColors.border,
                onChanged: controller.toggleGps,
              )),

          // GPS strength
          Container(
            padding:
                EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.primaryAccent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Obx(() => Text(
                  "${(controller.gpsStrength.value * 100).toInt()}%",
                  style: AppText.status.copyWith(
                    color: AppColors.primaryAccent,
                  ),
                )),
          ),
        ],
      ),
    );
  }

  // ================= PAYLOAD CARD =================
  Widget _payloadCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2,
                  color: AppColors.primaryAccent),
              SizedBox(width: 10.w),
              Text("Payload", style: AppText.heading2),
              const Spacer(),
              Obx(() => Text(
                    "${controller.payloadWeight.value.toStringAsFixed(1)} kg",
                    style: AppText.body,
                  )),
            ],
          ),

          Obx(() => Slider(
                value: controller.payloadWeight.value,
                min: 0,
                max: 10,
                activeColor: AppColors.primaryAccent,
                inactiveColor: AppColors.border,
                onChanged: controller.updatePayload,
              )),
        ],
      ),
    );
  }

  // ================= ARM / DISARM =================
 Widget _armDisarmButtons() {
  return Obx(() {
    final bool armed = controller.isArmed.value;

    return Row(
      children: [
        // ================= ARM BUTTON =================
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: armed
                  ?  
                Colors.transparent :AppColors.primaryAccent,
              side: BorderSide(
                color: armed ?  AppColors.border: Colors.transparent,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 14.h),
            ),
            onPressed: controller.disarmDrone,
            child: Text(
              "Arm",
              style: AppText.buttonSecondary.copyWith(
                color: armed
                    ?
                  AppColors.textSecondary: AppColors.textOnDark,
              ),
            ),
          ),
        ),

        SizedBox(width: 12.w),

        // ================= DISARM BUTTON =================
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: armed
                  ?  AppColors.primaryAccent
                  : Colors.transparent,
              side: BorderSide(
                color: armed ?Colors.transparent : AppColors.border,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
              padding: EdgeInsets.symmetric(vertical: 14.h),
            ),
            onPressed: controller.armDrone,
            child: Text(
              "Disarm",
              style: AppText.buttonSecondary.copyWith(
                color: armed
                    ? AppColors.textOnDark
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  });
}


  // ================= CONNECTION CARD =================
  Widget _connectionCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Obx(() => Icon(
                controller.isConnected.value
                    ? Icons.wifi
                    : Icons.wifi_off,
                color: controller.isConnected.value
                    ? AppColors.success
                    : AppColors.error,
              )),
          SizedBox(width: 12.w),

          Obx(() => Text(
                controller.isConnected.value
                    ? "Connected"
                    : "Not Connected",
                style: AppText.body,
              )),

          const Spacer(),

          Icon(Icons.arrow_forward_ios,
              size: 16.sp, color: AppColors.icon),
        ],
      ),
    );
  }

  // ================= COMMON CARD DECORATION =================
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}
