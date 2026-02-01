// ================= fire_detection_controller.dart (DEBUG VERSION) =================
import 'dart:async';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class FireDetectionController extends GetxController {
  // ESP32 Configuration
  final espIP = "192.168.4.1".obs; // Default ESP32 AP IP
  
  // Fire Detection State
  final fireDetected = false.obs;
  final isConnected = false.obs;
  final autoExtinguisherActive = true.obs;
  final isLoading = false.obs;
  final lastError = "".obs;
  
  // Temperature simulation
  final temperature1 = 25.0.obs;
  final temperature2 = 28.0.obs;
  
  // Timer for polling
  Timer? _pollTimer;
  
  // Computed values
  String get fireStatus => fireDetected.value ? "FIRE DETECTED!" : "Safe";
  
  @override
  void onInit() {
    super.onInit();
    print("🚀 FireDetectionController initialized");
    print("📡 ESP32 IP: ${espIP.value}");
    
    // Delay initial connection check
    Future.delayed(const Duration(milliseconds: 500), () {
      checkConnection();
      startPolling();
    });
  }
  
  // ================= CHECK ESP32 CONNECTION =================
  Future<void> checkConnection() async {
    print("\n🔍 Checking ESP32 connection...");
    print("📍 Connecting to: http://${espIP.value}/");
    
    isLoading.value = true;
    
    try {
      final response = await http
          .get(Uri.parse('http://${espIP.value}/'))
          .timeout(const Duration(seconds: 5));
      
      print("📥 Response Status Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");
      
      isConnected.value = response.statusCode == 200;
      
      if (isConnected.value) {
        print("✅ Connected to ESP32 successfully!");
        lastError.value = "";
        
        Get.snackbar(
          "✅ Connected",
          "ESP32 connected at ${espIP.value}",
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      } else {
        print("⚠️ ESP32 responded with status: ${response.statusCode}");
        lastError.value = "HTTP ${response.statusCode}";
      }
    } catch (e) {
      isConnected.value = false;
      lastError.value = e.toString();
      print("❌ ESP32 Connection failed: $e");
      
      Get.snackbar(
        "❌ Connection Failed",
        "Cannot connect to ESP32 at ${espIP.value}",
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  // ================= START POLLING FIRE STATUS =================
  void startPolling() {
    print("⏰ Starting fire status polling (every 1 second)");
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      checkFireStatus();
    });
  }
  
  // ================= STOP POLLING =================
  void stopPolling() {
    print("⏹️ Stopping fire status polling");
    _pollTimer?.cancel();
  }
  
  // ================= CHECK FIRE STATUS FROM ESP32 =================
  Future<void> checkFireStatus() async {
    // Skip if not connected
    if (!isConnected.value) {
      print("⚠️ Skipping fire check - not connected");
      return;
    }
    
    try {
      print("🔥 Checking fire status at: http://${espIP.value}/fire_status");
      
      final response = await http
          .get(Uri.parse('http://${espIP.value}/fire_status'))
          .timeout(const Duration(seconds: 3));
      
      print("📥 Fire Status Code: ${response.statusCode}");
      print("📥 Fire Status Body: '${response.body}'");
      
      if (response.statusCode == 200) {
        final status = response.body.trim();
        bool newFireDetected = status == "1";
        
        print("📡 Fire Status Response: '$status' (Fire: $newFireDetected)");
        
        // Update fire status
        if (newFireDetected != fireDetected.value) {
          fireDetected.value = newFireDetected;
          
          // Simulate temperature increase when fire detected
          if (fireDetected.value) {
            temperature1.value = 92.7;
            temperature2.value = 540.0;
            print("🔥 FIRE DETECTED! Temperatures increased");
            
            // Show snackbar alert
            Get.snackbar(
              "🔥 FIRE ALERT",
              "Fire has been detected!",
              snackPosition: SnackPosition.TOP,
              backgroundColor: Get.theme.colorScheme.error,
              colorText: Get.theme.colorScheme.onError,
              duration: const Duration(seconds: 3),
            );
          } else {
            temperature1.value = 25.0;
            temperature2.value = 28.0;
            print("✅ Status: Safe - Temperatures normal");
          }
        } else {
          print("ℹ️ Fire status unchanged: ${fireDetected.value ? 'FIRE' : 'SAFE'}");
        }
      } else {
        print("⚠️ Unexpected status code: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Fire status check failed: $e");
      isConnected.value = false;
      lastError.value = e.toString();
    }
  }
  
  // ================= FORCE FIRE CHECK =================
  Future<void> forceFireCheck() async {
    print("\n🔄 Force fire check initiated");
    
    try {
      final response = await http
          .get(Uri.parse('http://${espIP.value}/fire_check'))
          .timeout(const Duration(seconds: 3));
      
      print("📥 Force Check Status Code: ${response.statusCode}");
      print("📥 Force Check Body: '${response.body}'");
      
      if (response.statusCode == 200) {
        final status = response.body.trim();
        fireDetected.value = status == "FIRE";
        
        if (fireDetected.value) {
          temperature1.value = 92.7;
          temperature2.value = 540.0;
          print("🔥 Force check: FIRE DETECTED");
        } else {
          temperature1.value = 25.0;
          temperature2.value = 28.0;
          print("✅ Force check: SAFE");
        }
        
        Get.snackbar(
          "Manual Check",
          status == "FIRE" ? "🔥 Fire Detected" : "✅ Safe",
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      print("❌ Force fire check failed: $e");
      
      Get.snackbar(
        "Check Failed",
        "Could not check fire status",
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }
  
  // ================= TOGGLE AUTO EXTINGUISHER =================
  void toggleAutoExtinguisher() {
    autoExtinguisherActive.value = !autoExtinguisherActive.value;
    
    print("🔄 Auto Extinguisher: ${autoExtinguisherActive.value ? 'ON' : 'OFF'}");
    
    Get.snackbar(
      "Auto Extinguisher",
      autoExtinguisherActive.value ? "Activated" : "Deactivated",
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }
  
  // ================= UPDATE ESP32 IP =================
  void updateESP32IP(String ip) {
    print("\n🔧 Updating ESP32 IP from ${espIP.value} to $ip");
    espIP.value = ip;
    isConnected.value = false;
    stopPolling();
    
    Future.delayed(const Duration(milliseconds: 500), () {
      checkConnection();
      startPolling();
    });
  }
  
  // ================= TEST CONNECTION BUTTON =================
  Future<void> testConnection() async {
    print("\n🧪 TEST CONNECTION INITIATED");
    await checkConnection();
    if (isConnected.value) {
      await forceFireCheck();
    }
  }
  
  // ================= CLEANUP =================
  @override
  void onClose() {
    print("🛑 FireDetectionController disposing");
    _pollTimer?.cancel();
    super.onClose();
  }
}


// ================= UPDATED SCREEN WITH DEBUG INFO =================
// Add this to your FireDetectionScreen to see connection status

/*
// Add this debug info card in your build method after the temperature card:

Widget _debugInfoCard() {
  return Obx(() => Container(
    margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
    padding: EdgeInsets.all(16.w),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(
        color: controller.isConnected.value ? Colors.green : Colors.red,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              controller.isConnected.value ? Icons.check_circle : Icons.error,
              color: controller.isConnected.value ? Colors.green : Colors.red,
            ),
            SizedBox(width: 8.w),
            Text(
              "Debug Info",
              style: AppText.heading2,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _debugRow("ESP32 IP", controller.espIP.value),
        _debugRow("Connected", controller.isConnected.value ? "Yes" : "No"),
        _debugRow("Loading", controller.isLoading.value ? "Yes" : "No"),
        if (controller.lastError.value.isNotEmpty)
          _debugRow("Last Error", controller.lastError.value),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => controller.testConnection(),
                child: Text("Test Connection"),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: ElevatedButton(
                onPressed: () => controller.forceFireCheck(),
                child: Text("Force Check"),
              ),
            ),
          ],
        ),
      ],
    ),
  ));
}

Widget _debugRow(String label, String value) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 4.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.body),
        Text(value, style: AppText.body.copyWith(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}
*/