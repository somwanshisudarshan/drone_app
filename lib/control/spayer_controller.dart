import 'package:get/get.dart';

class SprayingSpreaderController extends GetxController {
  final RxBool isArmed = false.obs;

  final RxDouble flowRate = 0.23.obs;
  int get flowRatePercent => (flowRate.value * 100).round();

  final RxDouble tankLevel = 0.23.obs;
  int get tankLevelPercent => (tankLevel.value * 100).round();

  void updateFlowRate(double value) {
    flowRate.value = value;
  }

  void armSystem() => isArmed.value = true;

  void disarmSystem() => isArmed.value = false;
}
