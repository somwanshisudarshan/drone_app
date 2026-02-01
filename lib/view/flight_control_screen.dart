import 'package:drone_app/theme/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/colors.dart';


class FlightControlScreen extends StatelessWidget {
  const FlightControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ---------------- APP BAR ----------------
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: AppColors.icon),
        centerTitle: true,
        title: Text("Flight Control", style: AppText.heading1),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.settings, color: AppColors.icon),
          )
        ],
      ),

      // ---------------- BODY ----------------
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            _controlCard(

              title: "Throttle",
              percentage: "55%",
              sliderColor: AppColors.primaryAccent,
              statusText: "25% Tank Level",
            ),
            SizedBox(height: 16.h),
            _controlCard(
              title: "Pitch Roll",
              percentage: "50%",
              sliderColor: AppColors.warning,
              statusText: "10% Storage Level",
            ),
            const Spacer(),
            _emergencyButton(),
          ],
        ),
      ),
    );
  }

  // ================= CONTROL CARD =================
  Widget _controlCard({
    required String title,
    required String percentage,
    required Color sliderColor,
    required String statusText,
  }) {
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
          // ---------- TITLE + SWITCH ----------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppText.heading2),
              Switch(
                value: true,
                activeColor: AppColors.primaryAccent,
                onChanged: (v) {},
              )
            ],
          ),

        

          // ---------- FLOW RATE ----------
          

          Row(
            children: [
               Text("Flow Rate", style: AppText.caption),
              Expanded(
                

                child: Slider(
                  value: 0.6,
                  onChanged: (v) {},
                  activeColor: sliderColor,
                  inactiveColor: AppColors.border,
                ),
              ),
              SizedBox(width: 8.w),
              Text(percentage, style: AppText.heading2),
            ],
          ),

          SizedBox(height: 10.h),

         
          // ---------- FOOTER ----------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle,
                      color: AppColors.primaryAccent, size: 18),
                  SizedBox(width: 6.w),
                  Text(statusText, style: AppText.caption),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.circle,
                      color: AppColors.border, size: 10),
                  SizedBox(width: 6.w),
                  Text("Tank", style: AppText.caption),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

  // ================= EMERGENCY BUTTON =================
  Widget _emergencyButton() {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFF97316),
            Color(0xFFFB7185),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber, color: Colors.white),
            SizedBox(width: 10.w),
            Text("EMERGENCY STOP", style: AppText.buttonPrimary),
          ],
        ),
      ),
    );
  }
}
