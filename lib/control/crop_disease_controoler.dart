import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drone_app/control/firebaseController.dart';
import 'package:drone_app/model/crop_model.dart';
import 'package:drone_app/model/gemini_ai_service.dart';
import 'package:drone_app/view/crop_ai.dart';
import 'package:drone_app/view/cropdisease_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class CropDiseaseController extends GetxController {
  // ================= IMAGE CAPTURE =================
  
  final ImagePicker _picker = ImagePicker();
  final Rxn<Uint8List> capturedImageBytes = Rxn<Uint8List>();
  final RxBool hasImage = false.obs;
  final GeminiService _geminiService = GeminiService();
  final FirebaseController _firebaseController = Get.put(FirebaseController());

  // ================= AI ANALYSIS STORAGE =================
  
  /// Currently selected analysis for detail view
  final Rxn<CropDiseaseAnalysis> selectedAnalysis = Rxn<CropDiseaseAnalysis>();
  
  /// Loading state for AI analysis
  final RxBool isAnalyzing = false.obs;

  // ================= USER ID =================
  
  /// Current user ID (replace with actual auth user ID)
  final String userId = 'user123'; // TODO: Get from authentication

  // ================= ENVIRONMENT DATA =================

  final RxString temperature = "26°C".obs;
  final RxString humidity = "90%".obs;
  final RxString cropHealth = "86%".obs;

  // ================= OVERALL DETECTION =================

  /// Alert message
  final RxString alertMessage = 'No diseases detected yet.'.obs;

  // ================= FIREBASE STREAM WITH IMAGE LOADING =================
  
  /// Expose Firebase stream for StreamBuilder with image loading
  Stream<List<CropDiseaseAnalysis>> get analysesStream {
    return _firebaseController.streamUserAnalyses(userId: userId).asyncMap((firebaseData) async {
      // Process each analysis and load images
      List<CropDiseaseAnalysis> analyses = [];
      
      for (var data in firebaseData) {
        // Download image bytes from URL
        Uint8List? imageBytes;
        final imageUrl = data['imageUrl'] ?? '';
        
        if (imageUrl.isNotEmpty) {
          imageBytes = await _downloadImage(imageUrl);
        }
        
        analyses.add(CropDiseaseAnalysis(
          id: data['id'] ?? '',
          analysisDate: data['analysisDate'] != null 
              ? (data['analysisDate'] as Timestamp).toDate()
              : DateTime.now(),
          cropName: data['cropName'] ?? 'Unknown Crop',
          diseaseName: data['diseaseName'] ?? 'Unknown Disease',
          symptoms: data['symptoms'] ?? '',
          causes: data['causes'] ?? '',
          treatment: data['treatment'] ?? '',
          prevention: data['prevention'] ?? '',
          confidence: (data['confidence'] ?? 0.0).toDouble(),
          imageUrl: imageUrl,
          imageBytes: imageBytes, // ✅ Now populated with downloaded image
          temperature: data['temperature'] ?? '26°C',
          humidity: data['humidity'] ?? '90%',
          cropHealth: data['cropHealth'] ?? '86%',
        ));
      }
      
      return analyses;
    });
  }

  // ================= DOWNLOAD IMAGE FROM URL =================
  
  /// Download image from Firebase Storage URL and convert to Uint8List
  Future<Uint8List?> _downloadImage(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (e) {
      print('Error downloading image: $e');
      return null;
    }
  }

  // ================= CAMERA ACTIONS =================

  /// Capture image from camera and analyze with AI
  Future<void> captureFromCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (photo != null) {
        final bytes = await photo.readAsBytes();
        capturedImageBytes.value = bytes;
        hasImage.value = true;
        
        // Automatically analyze the captured image
        await analyzeImageWithAI(bytes);
        
        Get.snackbar(
          'Success',
          'Image captured and analyzed successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to capture image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Pick image from gallery and analyze with AI
  Future<void> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        capturedImageBytes.value = bytes;
        hasImage.value = true;
        
        // Automatically analyze the picked image
        await analyzeImageWithAI(bytes);
        
        Get.snackbar(
          'Success',
          'Image selected and analyzed successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Show image source selection dialog
  Future<void> selectImageSource() async {
    await Get.dialog(
      AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Get.back();
                captureFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Get.back();
                pickFromGallery();
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= AI ANALYSIS METHODS =================

  /// Analyze image with AI and save to Firebase
  Future<void> analyzeImageWithAI(Uint8List imageBytes) async {
    try {
      isAnalyzing.value = true;
      
      // Call Gemini AI for analysis
      final aiResponse = await _geminiService.analyzeCropImage(
        imageBytes: imageBytes,
      );
      
      // Parse AI response and create analysis object with environmental data
      final analysis = CropDiseaseAnalysis.fromAIResponse(
        aiResponse: aiResponse,
        imageBytes: imageBytes,
        confidence: 0.92, // You can calculate this based on AI response
        temperature: temperature.value,
        humidity: humidity.value,
        cropHealth: cropHealth.value,
      );
      
      // Save directly to Firebase (stream will auto-update the UI)
      await _saveToFirebase(analysis);
      
      // Update selected analysis
      selectedAnalysis.value = analysis;
      alertMessage.value = 'Disease detected: ${analysis.diseaseName}';
      
      isAnalyzing.value = false;
      
      Get.snackbar(
        'Analysis Complete',
        'Disease detection completed successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );
      
    } catch (e) {
      isAnalyzing.value = false;
      Get.snackbar(
        'Analysis Error',
        'Failed to analyze image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Save analysis to Firebase
  Future<void> _saveToFirebase(CropDiseaseAnalysis analysis) async {
    try {
      final firebaseId = await _firebaseController.saveCropAnalysis(
        cropName: analysis.cropName,
        diseaseName: analysis.diseaseName,
        symptoms: analysis.symptoms,
        causes: analysis.causes,
        treatment: analysis.treatment,
        prevention: analysis.prevention,
        confidence: analysis.confidence,
        temperature: analysis.temperature,
        humidity: analysis.humidity,
        cropHealth: analysis.cropHealth,
        imageBytes: analysis.imageBytes,
        userId: userId,
      );

      if (firebaseId != null) {
        print('Analysis saved to Firebase with ID: $firebaseId');
      }
    } catch (e) {
      print('Error saving to Firebase: $e');
      Get.snackbar(
        'Save Error',
        'Failed to save analysis to cloud',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Select an analysis for detail view
  void selectAnalysis(CropDiseaseAnalysis analysis) {
    selectedAnalysis.value = analysis;
    alertMessage.value = 'Disease detected: ${analysis.diseaseName}';
    
    // Navigate to detail screen
    Get.to(() => const CropDiseaseScreen());
  }

  /// Navigate to detail view with selected analysis
  void viewAnalysisDetails(CropDiseaseAnalysis analysis) {
    selectedAnalysis.value = analysis;
    alertMessage.value = 'Disease detected: ${analysis.diseaseName}';
    Get.to(() => const CropDiseaseScreen());
  }

  // ================= OTHER ACTIONS =================

  /// Generate report and pass image to AI screen
  void generateReport() {
    if (hasImage.value && capturedImageBytes.value != null) {
      // Navigate to AI chat screen with the captured image
      Get.to(() => CropDetectionChatScreen(
        cropImageBytes: capturedImageBytes.value,
      ));
    } else {
      // Navigate without image if no image captured
      Get.to(() => const CropDetectionChatScreen());
      Get.snackbar(
        'Info',
        'No image captured. You can still chat with AI.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Clear all analyses
  Future<void> clearAnalyses(List<String> analysisIds) async {
    try {
      // Delete all from Firebase
      await _firebaseController.deleteMultipleAnalyses(analysisIds);
      
      selectedAnalysis.value = null;
      alertMessage.value = 'No diseases detected yet.';
      
    } catch (e) {
      print('Error clearing analyses: $e');
      Get.snackbar(
        'Error',
        'Failed to clear analyses',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Delete specific analysis
  Future<void> deleteAnalysis(String analysisId) async {
    try {
      // Delete from Firebase - stream will auto-update UI
      await _firebaseController.deleteAnalysis(analysisId);
      
      // If the deleted analysis was selected, clear it
      if (selectedAnalysis.value?.id == analysisId) {
        selectedAnalysis.value = null;
        alertMessage.value = 'No diseases detected yet.';
      }
      
    } catch (e) {
      print('Error deleting analysis: $e');
      Get.snackbar(
        'Error',
        'Failed to delete analysis',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    // Clean up resources
    super.onClose();
  }
}