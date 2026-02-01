import 'dart:async';
import 'package:drone_app/control/drone_connction_controller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class CarControlController extends GetxController {
  final DroneConnectionController droneController = Get.find<DroneConnectionController>();
  // ================= ESP32 AP CONFIG =================
  String get espIP => droneController.ipAddress.value; 
  // ================= ESP32 CONFIG =================
  //final String espIP = "192.168.4.1";

  // ================= STATUS =================
  final RxString movementStatus = "Stopped".obs;
  final RxBool grassMotorOn = false.obs;

  // ================= SPEED =================
  final RxInt motorSpeed = 200.obs; // 100–255
  final int minSpeed = 100;
  final int maxSpeed = 255;

  // ================= CONNECTION =================
  final RxBool isConnected = false.obs;
  final RxBool isLoading = false.obs;
  final RxString lastError = "".obs;

  Timer? _connectionTimer;

  @override
  void onInit() {
    super.onInit();
    checkConnection();
    startConnectionMonitoring();
  }

  // ================= CORE HTTP =================
  Future<bool> sendCommand(String cmd) async {
    if (isLoading.value) return false; // flood protection

    try {
      isLoading.value = true;
      lastError.value = "";

      final uri = Uri.parse("http://$espIP/?cmd=$cmd");
      final response =
          await http.get(uri).timeout(const Duration(seconds: 2));

      if (response.statusCode == 200) {
        isConnected.value = true;
        return true;
      } else {
        lastError.value = "ESP error ${response.statusCode}";
        return false;
      }
    } catch (_) {
      isConnected.value = false;
      lastError.value = "ESP32 not reachable";
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ================= MOVEMENT =================
  void onPress(String direction) {
    if (movementStatus.value == direction) return; // debounce
    movementStatus.value = direction;
    sendCommand(direction);
  }

  void onRelease() {
    if (movementStatus.value == "Stopped") return;
    movementStatus.value = "Stopped";
    sendCommand("Stop");
  }

  // ================= GRASS CUTTER =================
  Future<void> toggleGrassMotor() async {
    final bool targetState = !grassMotorOn.value;
    final cmd = targetState ? "GrassOn" : "GrassOff";

    final success = await sendCommand(cmd);
    if (success) grassMotorOn.value = targetState;
  }

  // ================= SPEED =================
  Future<void> setSpeed(int speed) async {
    if (speed < minSpeed || speed > maxSpeed) {
      lastError.value = "Speed must be $minSpeed–$maxSpeed";
      return;
    }

    final success = await sendCommand("Speed$speed");
    if (success) motorSpeed.value = speed;
  }

  // ================= EMERGENCY STOP =================
  Future<void> emergencyStop() async {
    movementStatus.value = "Stopped";
    grassMotorOn.value = false;

    await sendCommand("Stop");
    await sendCommand("GrassOff");
  }

  // ================= CONNECTION CHECK =================
  Future<void> checkConnection() async {
    if (isLoading.value) return;

    try {
      final response = await http
          .get(Uri.parse("http://$espIP/"))
          .timeout(const Duration(seconds: 2));

      isConnected.value = response.statusCode == 200;
      if (isConnected.value) lastError.value = "";
    } catch (_) {
      isConnected.value = false;
    }
  }

  // ================= AUTO MONITOR =================
  void startConnectionMonitoring({int intervalSeconds = 8}) {
    _connectionTimer?.cancel();
    _connectionTimer = Timer.periodic(
      Duration(seconds: intervalSeconds),
      (_) => checkConnection(),
    );

    ever(isConnected, (bool connected) {
      if (!connected) {
        print("ESP32 disconnected");
      } else {
        print("ESP32 connected");
      }
    });
  }

  @override
  void onClose() {
    _connectionTimer?.cancel();
    unawaited(emergencyStop());
    super.onClose();
  }
}