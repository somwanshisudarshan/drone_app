import 'package:get/get.dart';

class DashboardController extends GetxController {
  // ================= SYSTEM STATES =================

  /// GPS enable / disable
  final RxBool gpsEnabled = true.obs;

  /// Battery percentage (0.0 – 1.0)
  final RxDouble batteryLevel = 0.82.obs;

  /// GPS signal strength (0.0 – 1.0)
  final RxDouble gpsStrength = 0.70.obs;

  /// Number of satellites
  final RxInt satelliteCount = 6.obs;

  /// Payload weight in KG
  final RxDouble payloadWeight = 3.5.obs;

  /// Drone connection status
  final RxBool isConnected = false.obs;

  /// Arm state
  final RxBool isArmed = false.obs;

  // ================= ACTIONS =================

  void toggleGps(bool value) {
    gpsEnabled.value = value;
  }

  void updateBattery(double value) {
    batteryLevel.value = value.clamp(0.0, 1.0);
  }

  void updatePayload(double value) {
    payloadWeight.value = value;
  }

  void armDrone() {
    isArmed.value = true;
  }

  void disarmDrone() {
    isArmed.value = false;
  }

  void setConnection(bool status) {
    isConnected.value = status;
  }

  void updateGpsData({
    required int satellites,
    required double strength,
  }) {
    satelliteCount.value = satellites;
    gpsStrength.value = strength.clamp(0.0, 1.0);
  }
}
