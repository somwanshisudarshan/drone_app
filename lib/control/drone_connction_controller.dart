import 'package:drone_app/theme/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DroneConnectionController extends GetxController {
  /// Text controllers (UI only)
  final TextEditingController ipController = TextEditingController();
  final TextEditingController portController = TextEditingController();

  /// Global connection state
  RxString ipAddress = "".obs;
  RxInt port = 0.obs;
  RxBool isConnected = false.obs;

  /// UI text
  RxString connectionStatusText = "Not Connected".obs;

  /// Computed base URL
  String get baseUrl => "http://${ipAddress.value}:${port.value}";

  /// Validation
  bool validateInputs() {
    if (ipController.text.trim().isEmpty ||
        portController.text.trim().isEmpty) {
      AppSnackBar.error("IP address and Port are required");
      return false;
    }

    final parsedPort = int.tryParse(portController.text.trim());
    if (parsedPort == null || parsedPort <= 0) {
      AppSnackBar.error("Port must be a valid number");
      return false;
    }

    return true;
  }

  /// Connect action
  void connectToDrone() {
    if (!validateInputs()) return;

    ipAddress.value = ipController.text.trim();
    port.value = int.parse(portController.text.trim());

    isConnected.value = true;
    connectionStatusText.value = "Connected";

    AppSnackBar.success("Drone connected successfully");
  }

  /// Disconnect
  void disconnectDrone() {
    isConnected.value = false;
    connectionStatusText.value = "Not Connected";

    AppSnackBar.info("Drone disconnected");
  }

  @override
  void onClose() {
    ipController.dispose();
    portController.dispose();
    super.onClose();
  }
}