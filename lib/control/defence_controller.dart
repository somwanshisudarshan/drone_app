import 'dart:async';
import 'dart:developer';
import 'package:drone_app/control/drone_connction_controller.dart';
import 'package:drone_app/theme/snackbar.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class DefenseController extends GetxController {

final DroneConnectionController droneController = Get.find<DroneConnectionController>();
  // ================= ESP32 AP CONFIG =================
  String get esp32IP => droneController.ipAddress.value; // ESP32 AP default IP
  // =================================================
  // 🔴 CHANGE THIS TO YOUR ESP32 IP

 // final String esp32IP = "192.168.4.1";

  // =================================================
  // STATE
  // =================================================
  RxBool detectionEnabled = false.obs;
  RxBool enemyDetected = false.obs;

  RxInt detectionRadius = 250.obs; // Updated to match DETECTION_DISTANCE in servo_laser.py
  RxInt distance = 999.obs; // Updated default to match ESP32

  // =================================================
  // UI TEXTS
  // =================================================
  RxString statusText = "Inactive".obs;
  RxString detectionRadiusText = "250cm".obs;
  RxString distanceText = "999cm".obs;

  RxString sensorText = "Ultrasonic + Servo".obs;
  RxString threatLevelText = "Low".obs;
  RxString directionText = "--".obs;

  Timer? _timer;

  bool _alertShown = false;

  // =================================================
  // INIT
  // =================================================
  @override
  void onInit() {
    super.onInit();

    ever(distance, (value) {
      distanceText.value = "${value}cm";
    });

    ever(detectionRadius, (value) {
      detectionRadiusText.value = "${value}cm";
    });

    ever(enemyDetected, (detected) {
      threatLevelText.value = detected ? "HIGH" : "Low";

      // 🔥 alert only once
      if (detected && !_alertShown) {
        _alertShown = true;

        // Using custom AppSnackBar instead of Get.snackbar
        AppSnackBar.warning("Target at ${distance.value} cm",
            title: "⚠ ENEMY DETECTED");
      }
      if (!detected) {
        _alertShown = false;
      }
    });
  }

  // =================================================
  // SWITCH (Button or Switch both call this)
  // =================================================
  void toggleDetection(bool value) {
    log("$esp32IP");
    value ? startDetection() : stopDetection();
  }

  // =================================================
  // START
  // =================================================
  Future<void> startDetection() async {
    try {
      detectionEnabled.value = true;
      statusText.value = "Active";

      // 🔥 tell ESP32 to start scanning
      await http
          .get(Uri.parse("http://$esp32IP/start"))
          .timeout(const Duration(seconds: 2));

      _timer?.cancel();

      _timer = Timer.periodic(
        const Duration(milliseconds: 300),
        (_) => fetchSensorData(),
      );
    } catch (_) {
      statusText.value = "Offline";
    }
  }

  // =================================================
  // STOP
  // =================================================
  Future<void> stopDetection() async {
    detectionEnabled.value = false;
    statusText.value = "Inactive";
    enemyDetected.value = false;

    _timer?.cancel();
    _timer = null;

    try {
      // 🔥 tell ESP32 to stop scanning
      await http
          .get(Uri.parse("http://$esp32IP/stop"))
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  // =================================================
  // FETCH SENSOR DATA FROM ESP32
  // =================================================
  Future<void> fetchSensorData() async {
    try {
      // Fetch current distance
      final responseDistance = await http
          .get(Uri.parse("http://$esp32IP/distance"))
          .timeout(const Duration(seconds: 2));
      if (responseDistance.statusCode == 200) {
        distance.value = int.tryParse(responseDistance.body) ?? 999;
      }

      // Fetch detection flag
      final responseDetected = await http
          .get(Uri.parse("http://$esp32IP/detected"))
          .timeout(const Duration(seconds: 2));
      if (responseDetected.statusCode == 200) {
        enemyDetected.value = responseDetected.body == "1";
      }

      // Fetch current servo angle (optional - for direction display)
      final responseAngle = await http
          .get(Uri.parse("http://$esp32IP/angle"))
          .timeout(const Duration(seconds: 2));
      if (responseAngle.statusCode == 200) {
        int angle = int.tryParse(responseAngle.body) ?? 90;
        directionText.value = _getDirection(angle);
      }

    } catch (_) {
      statusText.value = "Offline";
      enemyDetected.value = false;
    }
  }

  // =================================================
  // HELPER: Convert angle to direction text
  // =================================================
  String _getDirection(int angle) {
    if (angle < 60) {
      return "Left";
    } else if (angle > 120) {
      return "Right";
    } else {
      return "Center";
    }
  }

  // =================================================
  // ACTIONS
  // =================================================
  void engageEnemy() async {
    try {
      // Fire laser
      await http.get(Uri.parse("http://$esp32IP/laser_on"));
      AppSnackBar.success("Laser Fired 🔫", title: "Defense");
      
      // Auto turn off after 1 second
      Future.delayed(const Duration(seconds: 1), () async {
        try {
          await http.get(Uri.parse("http://$esp32IP/laser_off"));
        } catch (_) {}
      });
    } catch (_) {
      AppSnackBar.error("Failed to engage", title: "Error");
    }
  }

  void ignoreEnemy() {
    enemyDetected.value = false;
    _alertShown = false;
  }

  // =================================================
  // MANUAL CONTROLS (OPTIONAL)
  // =================================================
  Future<void> setServoAngle(int angle) async {
    try {
      if (angle >= 0 && angle <= 180) {
        await http.get(Uri.parse("http://$esp32IP/servo?angle=$angle"));
      }
    } catch (_) {}
  }

  Future<void> laserOn() async {
    try {
      await http.get(Uri.parse("http://$esp32IP/laser_on"));
    } catch (_) {}
  }

  Future<void> laserOff() async {
    try {
      await http.get(Uri.parse("http://$esp32IP/laser_off"));
    } catch (_) {}
  }

  // =================================================
  // CLEANUP
  // =================================================
  @override
  void onClose() {
    _timer?.cancel();
    stopDetection();
    super.onClose();
  }
}