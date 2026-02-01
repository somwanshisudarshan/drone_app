import 'dart:ui';
import 'package:drone_app/control/car_controller.dart';
import 'package:drone_app/theme/text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:drone_app/theme/colors.dart';

class CarControlScreen extends StatelessWidget {
  CarControlScreen({super.key});

  final CarControlController controller = Get.put(CarControlController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              const SizedBox(height: 16),
              _buildStatusCard(),
              const SizedBox(height: 20),
              _buildControlPad(),
              const SizedBox(height: 16),
              _buildSpeedControl(), // <-- SPEED SLIDER
              const SizedBox(height: 16),
              _buildGrassMotorButton(),
              const SizedBox(height: 16),
              Text(
                "Hold to move • Release to stop",
                style: AppText.bodySecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- APP BAR ----------------
  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.arrow_back, color: AppColors.icon),
          Expanded(
            child: Center(
              child: Text("Car Control", style: AppText.heading1),
            ),
          ),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  // ---------------- STATUS CARD ----------------
  Widget _buildStatusCard() {
    return Obx(() {
      return _glassContainer(
        height: 110,
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.wifi, color: AppColors.icon),
                const SizedBox(width: 8),
                Text("Status", style: AppText.body),
                const Spacer(),
                Icon(
                  controller.isConnected.value
                      ? Icons.check_circle
                      : Icons.error,
                  color: controller.isConnected.value
                      ? AppColors.success
                      : AppColors.error,
                ),
                const SizedBox(width: 4),
                Text(
                  controller.isConnected.value ? "Connected" : "Disconnected",
                  style: controller.isConnected.value
                      ? AppText.status
                      : AppText.error,
                ),
              ],
            ),
            const Divider(color: AppColors.border),
            Row(
              children: [
                const Icon(Icons.sync, color: AppColors.icon),
                const SizedBox(width: 8),
                Text(
                  controller.movementStatus.value,
                  style: AppText.bodySecondary,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ---------------- CONTROL PAD ----------------
  Widget _buildControlPad() {
    return _glassContainer(
      height: 340,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 20,
            child: _directionButton(Icons.keyboard_arrow_up, "Forward"),
          ),
          Positioned(
            bottom: 20,
            child: _directionButton(Icons.keyboard_arrow_down, "Backward"),
          ),
          Positioned(
            left: 10,
            child: _directionButton(Icons.keyboard_arrow_left, "Left"),
          ),
          Positioned(
            right: 10,
            child: _directionButton(Icons.keyboard_arrow_right, "Right"),
          ),
          _stopButton(),
        ],
      ),
    );
  }

  // ---------------- DIRECTION BUTTON ----------------
  Widget _directionButton(IconData icon, String direction) {
    return GestureDetector(
      onTapDown: (_) => controller.onPress(direction),
      onTapUp: (_) => controller.onRelease(),
      onTapCancel: controller.onRelease,
      child: Container(
        height: 70,
        width: 70,
        decoration: BoxDecoration(
          color: AppColors.secondaryAccent,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Icon(icon, size: 36, color: Colors.white),
      ),
    );
  }

  // ---------------- STOP BUTTON ----------------
  Widget _stopButton() {
    return GestureDetector(
      onTapDown: (_) => controller.onPress("Stopped"),
      onTapUp: (_) => controller.onRelease(),
      child: Container(
        height: 90,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.emergency,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.emergency.withOpacity(0.6),
              blurRadius: 24,
              spreadRadius: 2,
            )
          ],
        ),
        child: const Icon(Icons.stop, color: Colors.white, size: 40),
      ),
    );
  }

  // ---------------- SPEED SLIDER ----------------
  Widget _buildSpeedControl() {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              "Speed: ${controller.motorSpeed.value}",
              style: AppText.body,
            ),
          ),
          Slider(
            value: controller.motorSpeed.value.toDouble(),
            min: controller.minSpeed.toDouble(),
            max: controller.maxSpeed.toDouble(),
            divisions: (controller.maxSpeed - controller.minSpeed),
            activeColor: AppColors.primaryAccent,
            inactiveColor: AppColors.disabled,
            label: "${controller.motorSpeed.value}",
            onChanged: (double value) {
              controller.motorSpeed.value = value.toInt(); // UI update
            },
            onChangeEnd: (double value) {
              controller.setSpeed(value.toInt()); // Send to ESP32
            },
          ),
        ],
      );
    });
  }

  // ---------------- GRASS MOTOR BUTTON ----------------
  Widget _buildGrassMotorButton() {
    return Obx(() {
      return GestureDetector(
        onTap: () async {
          await controller.toggleGrassMotor();
        },
        child: Container(
          height: 56,
          margin: const EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            color: controller.grassMotorOn.value
                ? AppColors.success
                : AppColors.disabled,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Center(
            child: Text(
              controller.grassMotorOn.value
                  ? "Grass Cutter ON"
                  : "Grass Cutter OFF",
              style: AppText.buttonPrimary,
            ),
          ),
        ),
      );
    });
  }

  // ---------------- GLASS CONTAINER ----------------
  Widget _glassContainer({required double height, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: height,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface1.withOpacity(0.65),
              borderRadius: BorderRadius.circular(28),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}