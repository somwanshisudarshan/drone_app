import 'package:drone_app/control/crop_disease_controoler.dart';
import 'package:drone_app/model/crop_model.dart';
import 'package:drone_app/theme/text_style.dart';
import 'package:drone_app/view/cropdisease_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:drone_app/theme/colors.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:get/get.dart';

class CropDiseaseDetectionScreen extends StatefulWidget {
  const CropDiseaseDetectionScreen({super.key});

  @override
  State<CropDiseaseDetectionScreen> createState() =>
      _CropDiseaseDetectionScreenState();
}

class _CropDiseaseDetectionScreenState
    extends State<CropDiseaseDetectionScreen> {
  final CropDiseaseController controller = Get.put(CropDiseaseController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetectionCard(),
            16.verticalSpace,
            
            // Show analyzing indicator only when analyzing
            Obx(() => controller.isAnalyzing.value
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primaryAccent,
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                        Text(
                          'Analyzing with AI...',
                          style: AppText.bodySecondary.copyWith(
                            color: AppColors.primaryAccent,
                          ),
                        ),
                      ],
                    ),
                  )
                : SizedBox.shrink()),
            
            // ================= STREAM BUILDER FOR REAL-TIME DATA =================
            StreamBuilder<List<CropDiseaseAnalysis>>(
              stream: controller.analysesStream,
              builder: (context, snapshot) {
                // Loading state
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.h),
                      child: CircularProgressIndicator(
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  );
                }
                
                // Error state
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.h),
                      child: Column(
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64.sp,
                            color: AppColors.emergency,
                          ),
                          16.verticalSpace,
                          Text(
                            'Error loading data',
                            style: AppText.heading2,
                          ),
                          8.verticalSpace,
                          Text(
                            snapshot.error.toString(),
                            style: AppText.bodySecondary,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                final analyses = snapshot.data ?? [];
                
                // Empty state
                if (analyses.isEmpty && !controller.isAnalyzing.value) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 60.h),
                      child: Column(
                        children: [
                          Icon(
                            Icons.image_search,
                            size: 64.sp,
                            color: AppColors.textSecondary.withOpacity(0.5),
                          ),
                          16.verticalSpace,
                          Text(
                            'No crops analyzed yet',
                            style: AppText.heading2,
                          ),
                          8.verticalSpace,
                          Text(
                            'Tap above to capture and analyze',
                            style: AppText.bodySecondary.copyWith(
                              fontSize: 12.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Data state
                if (analyses.isEmpty) {
                  return SizedBox.shrink();
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Alert message
                    Obx(() => Row(
                      children: [
                        Text('Alert:', style: AppText.error),
                        6.horizontalSpace,
                        Expanded(
                          child: Text(
                            controller.alertMessage.value,
                            style: AppText.bodySecondary,
                          ),
                        ),
                      ],
                    )),
                    20.verticalSpace,
                    
                    // Recent Analyses header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Analyses',
                          style: AppText.heading2,
                        ),
                        TextButton(
                          onPressed: () => _showAllAnalyses(analyses),
                          child: Text(
                            'View All (${analyses.length})',
                            style: AppText.bodySecondary.copyWith(
                              color: AppColors.primaryAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    14.verticalSpace,
                    
                    // Analyses list (show only first 3)
                    ...analyses
                        .take(3)
                        .map((analysis) => Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _buildAnalysisCard(analysis: analysis),
                            ))
                        .toList(),
                    
                    16.verticalSpace,
                    
                    // Recommendation section
                    _buildRecommendation(analyses.first),
                    
                    20.verticalSpace,
                    
                    // Generate report button
                    _buildGenerateReportButton(),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= APP BAR =================
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        color: AppColors.icon,
        onPressed: () => Get.back(),
      ),
      title: Column(
        children: [
          Text('Crop Disease', style: AppText.heading1),
        ],
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.history),
          color: AppColors.icon,
          onPressed: () {
            // Will show all analyses via stream
          },
        ),
      ],
    );
  }

  // ================= DETECTION CARD WITH CAMERA =================
  Widget _buildDetectionCard() {
    return Obx(() => GestureDetector(
          onTap: controller.selectImageSource,
          child: Container(
            height: 180.h,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Stack(
              children: [
                // Show captured image or placeholder
                ClipRRect(
                  borderRadius: BorderRadius.circular(20.r),
                  child: controller.hasImage.value &&
                          controller.capturedImageBytes.value != null
                      ? Image.memory(
                          controller.capturedImageBytes.value!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        )
                      : Container(
                          width: double.infinity,
                          height: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primaryAccent.withOpacity(0.3),
                                AppColors.secondaryAccent.withOpacity(0.3),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.camera_alt,
                                  size: 48.sp,
                                  color: AppColors.icon.withOpacity(0.6),
                                ),
                                8.verticalSpace,
                                Text(
                                  'Tap to capture crop image',
                                  style: AppText.bodySecondary.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),

                // Camera button overlay (top left)
                if (controller.hasImage.value)
                  Positioned(
                    top: 12.h,
                    left: 12.w,
                    child: GestureDetector(
                      onTap: controller.selectImageSource,
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ));
  }

  // ================= ANALYSIS CARD (FROM FIREBASE STREAM) =================
  Widget _buildAnalysisCard({required CropDiseaseAnalysis analysis}) {
    return GestureDetector(
      onTap: () {
        controller.viewAnalysisDetails(analysis);
      },
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Image thumbnail or icon
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: analysis.imageBytes != null
                  ? Image.memory(
                      analysis.imageBytes!,
                      width: 52.w,
                      height: 52.h,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 52.w,
                      height: 52.h,
                      decoration: BoxDecoration(
                        color: AppColors.surface1,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.eco,
                        color: AppColors.success,
                        size: 24.sp,
                      ),
                    ),
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(analysis.cropName, style: AppText.heading2),
                  4.verticalSpace,
                  Text(
                    analysis.diseaseName,
                    style: AppText.bodySecondary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  8.verticalSpace,
                  LinearPercentIndicator(
                    lineHeight: 10.w,
                    percent: analysis.confidence,
                    barRadius: Radius.circular(20.r),
                    linearGradient: LinearGradient(
                      colors: [Colors.teal, AppColors.cameraGlow],
                    ),
                    backgroundColor: Colors.teal.shade100,
                  ),
                ],
              ),
            ),
            12.horizontalSpace,
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(analysis.confidence * 100).toInt()}%',
                  style: AppText.heading1,
                ),
                4.verticalSpace,
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16.sp,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= RECOMMENDATION =================
  Widget _buildRecommendation(CropDiseaseAnalysis? latestAnalysis) {
    if (latestAnalysis == null) {
      return SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline,
                  color: AppColors.warning, size: 22.sp),
              8.horizontalSpace,
              Text('Quick Recommendation', style: AppText.heading2),
            ],
          ),
          8.verticalSpace,
          Text(
            latestAnalysis.treatment,
            style: AppText.bodySecondary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          8.verticalSpace,
          TextButton(
            onPressed: () {
              controller.selectAnalysis(latestAnalysis);
            },
            child: Text(
              'View Full Details →',
              style: AppText.bodySecondary.copyWith(
                color: AppColors.primaryAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= BUTTON =================
  Widget _buildGenerateReportButton() {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: ElevatedButton.icon(
        onPressed: controller.generateReport,
        icon: const Icon(Icons.chat),
        label: Text('Chat with AI Expert', style: AppText.buttonPrimary),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondaryAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
      ),
    );
  }

  // ================= SHOW ALL ANALYSES WITH STREAM =================
  void _showAllAnalyses(List<CropDiseaseAnalysis> currentAnalyses) {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.7,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('All Analyses', style: AppText.heading1),
                  TextButton(
                    onPressed: () async {
                      final confirmed = await Get.defaultDialog<bool>(
                        title: 'Clear All Analyses?',
                        middleText: 'This will permanently delete all your crop analyses.',
                        textConfirm: 'Clear All',
                        textCancel: 'Cancel',
                        confirmTextColor: Colors.white,
                        buttonColor: AppColors.emergency,
                        onConfirm: () => Get.back(result: true),
                        onCancel: () => Get.back(result: false),
                      );
                      
                      if (confirmed == true) {
                        final analysisIds = currentAnalyses.map((a) => a.id).toList();
                        Get.back(); // Close bottom sheet
                        await controller.clearAnalyses(analysisIds);
                        Get.snackbar(
                          'Success',
                          'All analyses cleared',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      }
                    },
                    child: Text(
                      'Clear All',
                      style: AppText.bodySecondary.copyWith(
                        color: AppColors.emergency,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: AppColors.border),
            Expanded(
              child: StreamBuilder<List<CropDiseaseAnalysis>>(
                stream: controller.analysesStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryAccent,
                      ),
                    );
                  }
                  
                  final analyses = snapshot.data ?? [];
                  
                  if (analyses.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history,
                            size: 64.sp,
                            color: AppColors.textSecondary.withOpacity(0.5),
                          ),
                          16.verticalSpace,
                          Text(
                            'No analysis history',
                            style: AppText.bodySecondary,
                          ),
                        ],
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    itemCount: analyses.length,
                    itemBuilder: (context, index) {
                      final analysis = analyses[index];
                      return Dismissible(
                        key: Key(analysis.id),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) async {
                          return await Get.defaultDialog<bool>(
                            title: 'Delete Analysis?',
                            middleText: 'Are you sure you want to delete this analysis?',
                            textConfirm: 'Delete',
                            textCancel: 'Cancel',
                            confirmTextColor: Colors.white,
                            buttonColor: AppColors.emergency,
                            onConfirm: () => Get.back(result: true),
                            onCancel: () => Get.back(result: false),
                          ) ?? false;
                        },
                        onDismissed: (_) async {
                          await controller.deleteAnalysis(analysis.id);
                          Get.snackbar(
                            'Deleted',
                            'Analysis removed from cloud',
                            snackPosition: SnackPosition.BOTTOM,
                            duration: Duration(seconds: 2),
                          );
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: 20.w),
                          decoration: BoxDecoration(
                            color: AppColors.emergency,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Icon(Icons.delete, color: Colors.white),
                        ),
                        child: GestureDetector(
                          onTap: () {
                            Get.back();
                            controller.selectAnalysis(analysis);
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: analysis.imageBytes != null
                                      ? Image.memory(
                                          analysis.imageBytes!,
                                          width: 60.w,
                                          height: 60.h,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          width: 60.w,
                                          height: 60.h,
                                          color: AppColors.surface1,
                                          child: Icon(Icons.image),
                                        ),
                                ),
                                12.horizontalSpace,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        analysis.cropName,
                                        style: AppText.heading2,
                                      ),
                                      4.verticalSpace,
                                      Text(
                                        analysis.diseaseName,
                                        style: AppText.bodySecondary,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      4.verticalSpace,
                                      Text(
                                        _formatDate(analysis.analysisDate),
                                        style: AppText.bodySecondary.copyWith(
                                          fontSize: 11.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    Text(
                                      '${(analysis.confidence * 100).toInt()}%',
                                      style: AppText.heading1,
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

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