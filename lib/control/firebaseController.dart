import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class FirebaseController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Loading state
  final RxBool isUploading = false.obs;
  final RxBool isLoading = false.obs;

  // Collection reference
  final String _collectionName = 'crop_analyses';

  // ================= SAVE ANALYSIS TO FIREBASE =================
  
  /// Save complete crop disease analysis to Firestore
  Future<String?> saveCropAnalysis({
    required String cropName,
    required String diseaseName,
    required String symptoms,
    required String causes,
    required String treatment,
    required String prevention,
    required double confidence,
    required String temperature,
    required String humidity,
    required String cropHealth,
    Uint8List? imageBytes,
    String? userId,
  }) async {
    try {
      isUploading.value = true;

      String? imageUrl;
      
      // Upload image to Firebase Storage if available
      if (imageBytes != null) {
        imageUrl = await _uploadImage(imageBytes);
      }

      // Create document data
      final data = {
        'cropName': cropName,
        'diseaseName': diseaseName,
        'symptoms': symptoms,
        'causes': causes,
        'treatment': treatment,
        'prevention': prevention,
        'confidence': confidence,
        'temperature': temperature,
        'humidity': humidity,
        'cropHealth': cropHealth,
        'imageUrl': imageUrl ?? '',
        'userId': userId ?? 'anonymous',
        'analysisDate': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Save to Firestore
      final docRef = await _firestore.collection(_collectionName).add(data);

      isUploading.value = false;

      Get.snackbar(
        'Success',
        'Analysis saved to cloud successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );

      return docRef.id;
    } catch (e) {
      isUploading.value = false;
      
      Get.snackbar(
        'Error',
        'Failed to save analysis: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      
      print('Error saving to Firebase: $e');
      return null;
    }
  }

  // ================= UPLOAD IMAGE TO STORAGE =================
  
  /// Upload image to Firebase Storage and return download URL
  Future<String?> _uploadImage(Uint8List imageBytes) async {
    try {
      // Create unique filename
      final String fileName = 'crop_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String path = 'crop_images/$fileName';

      // Upload to Firebase Storage
      final Reference storageRef = _storage.ref().child(path);
      final UploadTask uploadTask = storageRef.putData(
        imageBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      // Wait for upload to complete
      final TaskSnapshot snapshot = await uploadTask;
      
      // Get download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  // ================= RETRIEVE ANALYSES FROM FIREBASE =================
  
  /// Get all analyses for a specific user
  Future<List<Map<String, dynamic>>> getUserAnalyses({String? userId}) async {
    try {
      isLoading.value = true;

      Query query = _firestore.collection(_collectionName);
      
      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }
      
      query = query.orderBy('createdAt', descending: true);

      final QuerySnapshot snapshot = await query.get();

      final List<Map<String, dynamic>> analyses = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      isLoading.value = false;
      return analyses;
    } catch (e) {
      isLoading.value = false;
      print('Error fetching analyses: $e');
      return [];
    }
  }

  // ================= GET SINGLE ANALYSIS =================
  
  /// Get a specific analysis by ID
  Future<Map<String, dynamic>?> getAnalysisById(String analysisId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection(_collectionName)
          .doc(analysisId)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      print('Error fetching analysis: $e');
      return null;
    }
  }

  // ================= UPDATE ANALYSIS =================
  
  /// Update existing analysis
  Future<bool> updateAnalysis({
    required String analysisId,
    Map<String, dynamic>? updates,
  }) async {
    try {
      if (updates == null || updates.isEmpty) return false;

      await _firestore
          .collection(_collectionName)
          .doc(analysisId)
          .update(updates);

      Get.snackbar(
        'Success',
        'Analysis updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update analysis: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      
      print('Error updating analysis: $e');
      return false;
    }
  }

  // ================= DELETE ANALYSIS =================
  
  /// Delete analysis from Firestore
  Future<bool> deleteAnalysis(String analysisId) async {
    try {
      // Get the document to check for image URL
      final doc = await _firestore
          .collection(_collectionName)
          .doc(analysisId)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final String? imageUrl = data['imageUrl'];

        // Delete image from Storage if exists
        if (imageUrl != null && imageUrl.isNotEmpty) {
          await _deleteImageFromStorage(imageUrl);
        }

        // Delete document
        await _firestore.collection(_collectionName).doc(analysisId).delete();

        Get.snackbar(
          'Success',
          'Analysis deleted successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );

        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete analysis: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      
      print('Error deleting analysis: $e');
      return false;
    }
  }

  // ================= DELETE IMAGE FROM STORAGE =================
  
  /// Delete image from Firebase Storage
  Future<void> _deleteImageFromStorage(String imageUrl) async {
    try {
      final Reference imageRef = _storage.refFromURL(imageUrl);
      await imageRef.delete();
    } catch (e) {
      print('Error deleting image: $e');
    }
  }

  // ================= STREAM ANALYSES (REAL-TIME) =================
  
  /// Get real-time stream of analyses
  Stream<List<Map<String, dynamic>>> streamUserAnalyses({String? userId}) {
    Query query = _firestore.collection(_collectionName);
    
    if (userId != null) {
      query = query.where('userId', isEqualTo: userId);
    }
    
    query = query.orderBy('createdAt', descending: true);

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // ================= GET STATISTICS =================
  
  /// Get analysis statistics for user
  Future<Map<String, dynamic>> getAnalysisStats({String? userId}) async {
    try {
      Query query = _firestore.collection(_collectionName);
      
      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }

      final QuerySnapshot snapshot = await query.get();

      int totalAnalyses = snapshot.docs.length;
      double avgConfidence = 0.0;
      Map<String, int> cropCounts = {};
      Map<String, int> diseaseCounts = {};

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        // Calculate average confidence
        avgConfidence += (data['confidence'] ?? 0.0);
        
        // Count crops
        final crop = data['cropName'] ?? 'Unknown';
        cropCounts[crop] = (cropCounts[crop] ?? 0) + 1;
        
        // Count diseases
        final disease = data['diseaseName'] ?? 'Unknown';
        diseaseCounts[disease] = (diseaseCounts[disease] ?? 0) + 1;
      }

      if (totalAnalyses > 0) {
        avgConfidence /= totalAnalyses;
      }

      return {
        'totalAnalyses': totalAnalyses,
        'averageConfidence': avgConfidence,
        'cropCounts': cropCounts,
        'diseaseCounts': diseaseCounts,
      };
    } catch (e) {
      print('Error getting stats: $e');
      return {
        'totalAnalyses': 0,
        'averageConfidence': 0.0,
        'cropCounts': {},
        'diseaseCounts': {},
      };
    }
  }

  // ================= BATCH OPERATIONS =================
  
  /// Delete multiple analyses
  Future<bool> deleteMultipleAnalyses(List<String> analysisIds) async {
    try {
      final WriteBatch batch = _firestore.batch();

      for (String id in analysisIds) {
        final docRef = _firestore.collection(_collectionName).doc(id);
        batch.delete(docRef);
      }

      await batch.commit();

      Get.snackbar(
        'Success',
        '${analysisIds.length} analyses deleted!',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete analyses: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      
      print('Error batch deleting: $e');
      return false;
    }
  }

  // ================= SEARCH ANALYSES =================
  
  /// Search analyses by crop or disease name
  Future<List<Map<String, dynamic>>> searchAnalyses({
    required String searchTerm,
    String? userId,
  }) async {
    try {
      Query query = _firestore.collection(_collectionName);
      
      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }

      final QuerySnapshot snapshot = await query.get();

      // Filter results locally (Firestore doesn't support contains)
      final searchLower = searchTerm.toLowerCase();
      final List<Map<String, dynamic>> results = snapshot.docs
          .map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            data['id'] = doc.id;
            return data;
          })
          .where((data) {
            final cropName = (data['cropName'] ?? '').toString().toLowerCase();
            final diseaseName = (data['diseaseName'] ?? '').toString().toLowerCase();
            return cropName.contains(searchLower) || diseaseName.contains(searchLower);
          })
          .toList();

      return results;
    } catch (e) {
      print('Error searching analyses: $e');
      return [];
    }
  }
}