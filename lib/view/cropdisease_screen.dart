import 'package:drone_app/control/crop_disease_controoler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

import 'package:drone_app/theme/colors.dart';
import 'package:drone_app/theme/text_style.dart';

class CropDiseaseScreen extends StatefulWidget {
  const CropDiseaseScreen({super.key});

  @override
  State<CropDiseaseScreen> createState() => _CropDiseaseScreenState();
}

class _CropDiseaseScreenState extends State<CropDiseaseScreen> {
  late final CropDiseaseController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CropDiseaseController>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: GestureDetector(
            onTap: () => Get.back(),
            child: const Icon(Icons.arrow_back, color: AppColors.icon)),
        title: Text("Crop Disease Details", style: AppText.appTitle),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.share, color: AppColors.icon),
            onPressed: () {
              // Share functionality
              Get.snackbar(
                'Share',
                'Sharing analysis report...',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          )
        ],
      ),

      // ================= BODY =================
      body: Obx(() {
        final analysis = controller.selectedAnalysis.value;

        if (analysis == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 64.sp,
                  color: AppColors.textSecondary.withOpacity(0.5),
                ),
                16.verticalSpace,
                Text(
                  'No analysis data available',
                  style: AppText.heading2,
                ),
                8.verticalSpace,
                Text(
                  'Capture an image to analyze',
                  style: AppText.bodySecondary,
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              // ---------- HEADER IMAGE ----------
              Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.r),
                      child: analysis.imageBytes != null
                          ? Image.memory(
                              analysis.imageBytes!,
                              height: 200.h,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              height: 200.h,
                              width: double.infinity,
                              color: AppColors.surface1,
                              child: Icon(
                                Icons.image_not_supported,
                                size: 48.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                    ),
                  ),
                  // Detection info overlay
                  Positioned(
                    right: 16.w,
                    top: 16.h,
                    child: Container(
                      width: 160.w,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(20.r),
                          bottomRight: Radius.circular(20.r),
                        ),
                        color: Colors.black.withOpacity(0.60),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${(analysis.confidence * 100).toInt()}%',
                            style:
                                AppText.appTitle.copyWith(color: Colors.white),
                          ),
                          Text(
                            'Confidence',
                            style: AppText.heading2
                                .copyWith(color: Colors.white),
                          ),
                          4.verticalSpace,
                          Text(
                            'Analysis completed',
                            style: AppText.bodySecondary.copyWith(
                              color: AppColors.textOnDark,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // ---------- MAIN CARD ----------
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===== CROP & DISEASE INFO =====
                    Row(
                      children: [
                        CircularPercentIndicator(
                          radius: 48.r,
                          lineWidth: 8.w,
                          percent: analysis.confidence,
                          center: Text(
                            "${(analysis.confidence * 100).toInt()}%",
                            style: AppText.heading1,
                          ),
                          backgroundColor: Colors.teal.shade100,
                          linearGradient: LinearGradient(
                            colors: [Colors.teal, AppColors.cameraGlow],
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                analysis.cropName,
                                style: AppText.heading1,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                analysis.diseaseName,
                                style: AppText.heading2.copyWith(
                                  color: AppColors.emergency,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Analyzed: ${_formatDate(analysis.analysisDate)}',
                                style: AppText.bodySecondary.copyWith(
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),

                    SizedBox(height: 20.h),

                    // ===== SYMPTOMS SECTION =====
                    _buildInfoSection(
                      icon: Icons.error_outline,
                      title: 'Symptoms',
                      content: analysis.symptoms,
                      iconColor: AppColors.warning,
                    ),

                    SizedBox(height: 16.h),

                    // ===== CAUSES SECTION =====
                    _buildInfoSection(
                      icon: Icons.info_outline,
                      title: 'Causes',
                      content: analysis.causes,
                      iconColor: AppColors.secondaryAccent,
                    ),

                    SizedBox(height: 16.h),

                    // ===== TREATMENT SECTION =====
                    _buildInfoSection(
                      icon: Icons.medical_services_outlined,
                      title: 'Treatment',
                      content: analysis.treatment,
                      iconColor: AppColors.success,
                    ),

                    SizedBox(height: 16.h),

                    // ===== PREVENTION SECTION =====
                    _buildInfoSection(
                      icon: Icons.shield_outlined,
                      title: 'Prevention',
                      content: analysis.prevention,
                      iconColor: AppColors.primaryAccent,
                    ),

                    SizedBox(height: 24.h),

                    // ===== ENVIRONMENTAL CONDITIONS HEADER =====
                    Row(
                      children: [
                        Icon(Icons.wb_sunny,
                            color: AppColors.warning, size: 22.sp),
                        8.horizontalSpace,
                        Text('Environmental Conditions',
                            style: AppText.heading2),
                        Spacer(),
                        // Live indicator
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6.w,
                                height: 6.h,
                                decoration: BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              4.horizontalSpace,
                              Text(
                                'Live',
                                style: AppText.bodySecondary.copyWith(
                                  fontSize: 10.sp,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16.h),

                    // ===== REAL-TIME ENVIRONMENTAL DATA =====
                    _buildEnvironmentalDataGrid(),

                    SizedBox(height: 16.h),

                    // Environmental insight
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: AppColors.warning.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lightbulb_outline,
                              color: AppColors.warning, size: 20.sp),
                          12.horizontalSpace,
                          Expanded(
                            child: Text(
                              _getEnvironmentalInsight(),
                              style: AppText.bodySecondary.copyWith(
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // ===== ACTION BUTTONS =====
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50.h,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15.r),
                                ),
                              ),
                              onPressed: controller.generateReport,
                              icon: Icon(Icons.chat, size: 20.sp),
                              label: Text(
                                "Ask AI",
                                style: AppText.buttonPrimary,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: SizedBox(
                            height: 50.h,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                    color: AppColors.primaryAccent, width: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15.r),
                                ),
                              ),
                              onPressed: () {
                                // Share or export report
                                Get.snackbar(
                                  'Export',
                                  'Exporting analysis report...',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                              },
                              icon: Icon(Icons.download,
                                  size: 20.sp, color: AppColors.primaryAccent),
                              label: Text(
                                "Export",
                                style: AppText.heading2.copyWith(
                                  color: AppColors.primaryAccent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20.h),
            ],
          ),
        );
      }),
    );
  }

  // ================= ENVIRONMENTAL DATA GRID (REAL-TIME) =================
  Widget _buildEnvironmentalDataGrid() {
    return Obx(() {
      final analysis = controller.selectedAnalysis.value;
      return Column(
        children: [
          // Temperature with detailed progress
          _buildEnvironmentRow(
            icon: Icons.thermostat,
            label: 'Temperature',
            value: analysis?.temperature ?? controller.temperature.value,
            description: _getTemperatureStatus(
                analysis?.temperature ?? controller.temperature.value),
            progress: _parsePercentage(
                analysis?.temperature ?? controller.temperature.value),
            color: AppColors.emergency,
          ),
          12.verticalSpace,

          // Humidity with detailed progress
          _buildEnvironmentRow(
            icon: Icons.water_drop,
            label: 'Humidity Level',
            value: analysis?.humidity ?? controller.humidity.value,
            description: _getHumidityStatus(
                analysis?.humidity ?? controller.humidity.value),
            progress: _parsePercentage(
                analysis?.humidity ?? controller.humidity.value),
            color: AppColors.cameraGlow,
          ),
          12.verticalSpace,

          // Health with detailed progress
          _buildEnvironmentRow(
            icon: Icons.eco,
            label: 'Crop Health',
            value: analysis?.cropHealth ?? controller.cropHealth.value,
            description: _getHealthStatus(
                analysis?.cropHealth ?? controller.cropHealth.value),
            progress: _parsePercentage(
                analysis?.cropHealth ?? controller.cropHealth.value),
            color: Colors.teal,
          ),
        ],
      );
    });
  }

  // ================= ENVIRONMENT ROW WITH PROGRESS =================
  Widget _buildEnvironmentRow({
    required IconData icon,
    required String label,
    required String value,
    required String description,
    required double progress,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(label, style: AppText.heading2),
                      Text(
                        value,
                        style: AppText.heading1.copyWith(
                          fontSize: 18.sp,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  4.verticalSpace,
                  Text(
                    description,
                    style: AppText.bodySecondary.copyWith(fontSize: 11.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
        10.verticalSpace,
        LinearPercentIndicator(
          lineHeight: 10.h,
          percent: progress,
          barRadius: Radius.circular(10.r),
          linearGradient: LinearGradient(
            colors: [color.withOpacity(0.4), color],
          ),
          backgroundColor: color.withOpacity(0.1),
        ),
      ],
    );
  }

  // ================= INFO SECTION WIDGET =================
  Widget _buildInfoSection({
    required IconData icon,
    required String title,
    required String content,
    required Color iconColor,
  }) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 22.sp),
              SizedBox(width: 8.w),
              Text(
                title,
                style: AppText.heading2,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            content,
            style: AppText.bodySecondary,
          ),
        ],
      ),
    );
  }

  // ================= HELPER METHODS =================

  /// Parse percentage from string like "90%" or "26°C"
  double _parsePercentage(String value) {
    try {
      final numStr = value.replaceAll(RegExp(r'[^0-9.]'), '');
      final num = double.parse(numStr);

      // For temperature (assume range 0-50°C)
      if (value.contains('°')) {
        return (num / 50).clamp(0.0, 1.0);
      }
      // For percentage
      else {
        return (num / 100).clamp(0.0, 1.0);
      }
    } catch (e) {
      return 0.5; // Default middle value
    }
  }

  /// Get temperature status description
  String _getTemperatureStatus(String temp) {
    final value = _parsePercentage(temp) * 50; // Convert back to °C
    if (value < 15) return 'Too cold for optimal growth';
    if (value < 20) return 'Below optimal range';
    if (value <= 30) return 'Optimal temperature range';
    if (value <= 35) return 'Above optimal, monitor closely';
    return 'Too hot, risk of heat stress';
  }

  /// Get humidity status description
  String _getHumidityStatus(String humidity) {
    final value = _parsePercentage(humidity) * 100;
    if (value < 40) return 'Low humidity, increase watering';
    if (value < 60) return 'Optimal humidity level';
    if (value <= 80) return 'High humidity detected';
    return 'Very high, fungal risk';
  }

  /// Get health status description
  String _getHealthStatus(String health) {
    final value = _parsePercentage(health) * 100;
    if (value < 50) return 'Critical - immediate action needed';
    if (value < 70) return 'Poor health - needs treatment';
    if (value < 85) return 'Fair health - monitor closely';
    return 'Good health condition';
  }

  /// Get overall environmental insight
  String _getEnvironmentalInsight() {
    final analysis = controller.selectedAnalysis.value;
    final humidity =
        _parsePercentage(analysis?.humidity ?? controller.humidity.value) *
            100;
    final temp =
        _parsePercentage(analysis?.temperature ?? controller.temperature.value) *
            50;

    if (humidity > 80 && temp > 25) {
      return 'High humidity and temperature may promote fungal growth. Consider applying targeted fungicides.';
    } else if (humidity > 80) {
      return 'High humidity detected. Ensure proper ventilation to prevent fungal diseases.';
    } else if (temp > 30) {
      return 'High temperature may cause heat stress. Ensure adequate irrigation.';
    } else if (temp < 15) {
      return 'Low temperature may slow growth. Consider protective measures.';
    } else {
      return 'Environmental conditions are within acceptable range. Continue monitoring.';
    }
  }

  // ================= DATE FORMATTER =================
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}