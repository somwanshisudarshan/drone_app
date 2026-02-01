import 'dart:typed_data';

class CropDiseaseAnalysis {
  final String id;
  final DateTime analysisDate;
  final String cropName;
  final String diseaseName;
  final String symptoms;
  final String causes;
  final String treatment;
  final String prevention;
  final double confidence;
  final String imageUrl;
  final Uint8List? imageBytes;
  final String temperature;
  final String humidity;
  final String cropHealth;

  CropDiseaseAnalysis({
    required this.id,
    required this.analysisDate,
    required this.cropName,
    required this.diseaseName,
    required this.symptoms,
    required this.causes,
    required this.treatment,
    required this.prevention,
    this.confidence = 0.0,
    this.imageUrl = '',
    this.imageBytes,
    this.temperature = '26°C',
    this.humidity = '90%',
    this.cropHealth = '86%',
  });

  factory CropDiseaseAnalysis.fromAIResponse({
    required String aiResponse,
    Uint8List? imageBytes,
    double confidence = 0.0,
    String temperature = '26°C',
    String humidity = '90%',
    String cropHealth = '86%',
  }) {
    final lines = aiResponse.split('\n').where((line) => line.trim().isNotEmpty).toList();
    
    String cropName = '';
    String diseaseName = '';
    String symptoms = '';
    String causes = '';
    String treatment = '';
    String prevention = '';
    
    String currentSection = '';
    
    for (var line in lines) {
      final trimmed = line.trim();
      
      if (trimmed.startsWith('Crop Name:')) {
        currentSection = 'crop';
        cropName = trimmed.replaceFirst('Crop Name:', '').trim();
      } else if (trimmed.startsWith('Disease Name:')) {
        currentSection = 'disease';
        diseaseName = trimmed.replaceFirst('Disease Name:', '').trim();
      } else if (trimmed.startsWith('Symptoms:')) {
        currentSection = 'symptoms';
        symptoms = trimmed.replaceFirst('Symptoms:', '').trim();
      } else if (trimmed.startsWith('Causes:')) {
        currentSection = 'causes';
        causes = trimmed.replaceFirst('Causes:', '').trim();
      } else if (trimmed.startsWith('Treatment:')) {
        currentSection = 'treatment';
        treatment = trimmed.replaceFirst('Treatment:', '').trim();
      } else if (trimmed.startsWith('Prevention:')) {
        currentSection = 'prevention';
        prevention = trimmed.replaceFirst('Prevention:', '').trim();
      } else {
        // Append to current section
        switch (currentSection) {
          case 'crop':
            cropName += ' $trimmed';
            break;
          case 'disease':
            diseaseName += ' $trimmed';
            break;
          case 'symptoms':
            symptoms += ' $trimmed';
            break;
          case 'causes':
            causes += ' $trimmed';
            break;
          case 'treatment':
            treatment += ' $trimmed';
            break;
          case 'prevention':
            prevention += ' $trimmed';
            break;
        }
      }
    }
    
    return CropDiseaseAnalysis(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      analysisDate: DateTime.now(),
      cropName: cropName.isNotEmpty ? cropName : 'Unknown Crop',
      diseaseName: diseaseName.isNotEmpty ? diseaseName : 'Unknown Disease',
      symptoms: symptoms.isNotEmpty ? symptoms : 'No symptoms detected',
      causes: causes.isNotEmpty ? causes : 'No causes identified',
      treatment: treatment.isNotEmpty ? treatment : 'No treatment recommended',
      prevention: prevention.isNotEmpty ? prevention : 'No prevention measures',
      confidence: confidence,
      imageBytes: imageBytes,
      temperature: temperature,
      humidity: humidity,
      cropHealth: cropHealth,
    );
  }

  CropDiseaseAnalysis copyWith({
    String? id,
    DateTime? analysisDate,
    String? cropName,
    String? diseaseName,
    String? symptoms,
    String? causes,
    String? treatment,
    String? prevention,
    double? confidence,
    String? imageUrl,
    Uint8List? imageBytes,
    String? temperature,
    String? humidity,
    String? cropHealth,
  }) {
    return CropDiseaseAnalysis(
      id: id ?? this.id,
      analysisDate: analysisDate ?? this.analysisDate,
      cropName: cropName ?? this.cropName,
      diseaseName: diseaseName ?? this.diseaseName,
      symptoms: symptoms ?? this.symptoms,
      causes: causes ?? this.causes,
      treatment: treatment ?? this.treatment,
      prevention: prevention ?? this.prevention,
      confidence: confidence ?? this.confidence,
      imageUrl: imageUrl ?? this.imageUrl,
      imageBytes: imageBytes ?? this.imageBytes,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      cropHealth: cropHealth ?? this.cropHealth,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'analysisDate': analysisDate.toIso8601String(),
      'cropName': cropName,
      'diseaseName': diseaseName,
      'symptoms': symptoms,
      'causes': causes,
      'treatment': treatment,
      'prevention': prevention,
      'confidence': confidence,
      'imageUrl': imageUrl,
      'temperature': temperature,
      'humidity': humidity,
      'cropHealth': cropHealth,
    };
  }

  factory CropDiseaseAnalysis.fromJson(Map<String, dynamic> json) {
    return CropDiseaseAnalysis(
      id: json['id'] ?? '',
      analysisDate: DateTime.parse(json['analysisDate']),
      cropName: json['cropName'] ?? '',
      diseaseName: json['diseaseName'] ?? '',
      symptoms: json['symptoms'] ?? '',
      causes: json['causes'] ?? '',
      treatment: json['treatment'] ?? '',
      prevention: json['prevention'] ?? '',
      confidence: json['confidence']?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] ?? '',
      temperature: json['temperature'] ?? '26°C',
      humidity: json['humidity'] ?? '90%',
      cropHealth: json['cropHealth'] ?? '86%',
    );
  }
}