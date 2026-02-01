import 'dart:io';
import 'dart:typed_data';
import 'package:drone_app/model/gemini_ai_service.dart';
import 'package:get/get.dart';

class CropDetectionController extends GetxController {
  final GeminiService _geminiService = GeminiService();

  // ================= IMAGE =================
  Rx<File?> capturedImage = Rx<File?>(null);
  Rx<Uint8List?> imageBytes = Rx<Uint8List?>(null);

  // ================= CHAT MESSAGES =================
  RxList<Map<String, dynamic>> messages = <Map<String, dynamic>>[].obs;

  // ================= LOADING =================
  RxBool isLoading = false.obs;

  // ================= METHODS =================

  /// Set captured image and automatically read bytes
  Future<void> setCapturedImage(File image) async {
    capturedImage.value = image;
    imageBytes.value = await image.readAsBytes();

    // Add initial analysis message
    messages.add({'isUser': false, 'message': 'Analyzing crop image...'});

    await analyzeImage();
  }

  /// Analyze the image with Gemini AI
  Future<void> analyzeImage() async {
    if (imageBytes.value == null) return;

    try {
      isLoading.value = true;
      final result = await _geminiService.analyzeCropImage(
        imageBytes: imageBytes.value!,
      );
      messages.add({'isUser': false, 'message': result});
    } catch (e) {
      messages.add({'isUser': false, 'message': 'Error analyzing image: $e'});
    } finally {
      isLoading.value = false;
    }
  }

  /// Send text message to Gemini AI
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    messages.add({'isUser': true, 'message': text});
    isLoading.value = true;

    try {
      final response = await _geminiService.chat(message: text);
      messages.add({'isUser': false, 'message': response});
    } catch (e) {
      messages.add({'isUser': false, 'message': 'Error: $e'});
    } finally {
      isLoading.value = false;
    }
  }
}
