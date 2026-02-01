import 'package:get/get.dart';

class NavigationController extends GetxController {
  /// Selected index for bottom navigation
  final RxInt selectedIndexOfBottomNavigationBar = 0.obs;

   final RxInt selectedIndex = 0.obs;

  void updateSelectedIndex(int index) {
    selectedIndex.value = index;
    update();
  }

  /// Change bottom navigation index
  void pressOnBottomNavigation(int index) {
    selectedIndexOfBottomNavigationBar.value = index;
    update(); // Refresh GetBuilder UI
  }
}
