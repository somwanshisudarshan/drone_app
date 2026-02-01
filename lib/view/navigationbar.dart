import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:drone_app/control/navigation_controller.dart';
import 'package:drone_app/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CommonNavigationBar {
  final NavigationController controller =
      Get.find<NavigationController>();

  Widget bottomNavigationBar() {
    return GetBuilder<NavigationController>(
      builder: (controller) {
        final int selectedIndex = controller.selectedIndex.value;

        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppColors.border.withOpacity(0.6),
                blurRadius: 20.r,
                offset: Offset(0, -4.h),
              ),
            ],
          ),
          child: CurvedNavigationBar(
            index: selectedIndex,
            height: 62.h,
            backgroundColor: Colors.transparent,
            color: AppColors.surface,
            buttonBackgroundColor: Colors.transparent,
            animationCurve: Curves.easeOutCubic,
            animationDuration: const Duration(milliseconds: 450),

            items: List.generate(
              _navigationItems.length,
              (index) => _buildAnimatedIcon(
                _navigationItems[index],
                index,
                selectedIndex,
              ),
            ),

            onTap: controller.updateSelectedIndex,
          ),
        );
      },
    );
  }

  /// App-level navigation icons
  static const List<IconData> _navigationItems = [
    Icons.home_rounded,
    Icons.grass,                 // Crop Detection
    Icons.security,                // Flight Control
    
    Icons.local_fire_department, // Fire Detection
    Icons.directions_car,        // Car Control
               
  ];

  /// Animated icon using AppColors only
  Widget _buildAnimatedIcon(
    IconData icon,
    int index,
    int selectedIndex,
  ) {
    final bool isSelected = index == selectedIndex;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.all(isSelected ? 12.w : 10.w),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isSelected
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryAccent,
                  AppColors.secondaryAccent,
                ],
              )
            : null,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primaryAccent.withOpacity(0.35),
                  blurRadius: 12.r,
                  offset: Offset(0, 4.h),
                ),
              ]
            : [],
      ),
      child: Icon(
        icon,
        size: isSelected ? 28.sp : 26.sp,
        color: isSelected
            ? AppColors.textOnDark
            : AppColors.icon,
      ),
    );
  }
}
