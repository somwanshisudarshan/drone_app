import 'package:drone_app/control/navigation_controller.dart';
import 'package:drone_app/view/crop.dart';
import 'package:drone_app/view/crop_ai.dart';
import 'package:drone_app/view/cropdisease_screen.dart';
import 'package:drone_app/view/dashboard_screen.dart';
import 'package:drone_app/view/defence_screen.dart';
import 'package:drone_app/view/firedetection_screen.dart';
import 'package:drone_app/view/flight_control_screen.dart';
import 'package:drone_app/view/navigationbar.dart';
import 'package:drone_app/view/sprayer_screen.dart';
import 'package:drone_app/view/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final NavigationController controller =
      Get.put(NavigationController());

  final List<int> navigatorIds = [1, 2, 3, 4, 5];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        final currentIndex = controller.selectedIndex.value;

        final canPopInner =
            await Get.nestedKey(
                  navigatorIds[currentIndex],
                )?.currentState?.maybePop() ??
                false;

        if (!canPopInner) {
          if (currentIndex != 0) {
            controller.updateSelectedIndex(0);
            return;
          }
          Navigator.of(context).maybePop();
        }
      },
      child: GetBuilder<NavigationController>(
        builder: (navController) {
          return Scaffold(
            body: IndexedStack(
              index: navController.selectedIndex.value,
              children: [
                _buildTabNavigator(1, SprayingSpreaderScreen()),
                _buildTabNavigator(2, CropDiseaseDetectionScreen()),
                _buildTabNavigator(3, DefenseScreen()),
                _buildTabNavigator(4, FireDetectionScreen()),
                _buildTabNavigator(5, CarControlScreen()),
              ],
            ),
            bottomNavigationBar:
                CommonNavigationBar().bottomNavigationBar(),
          );
        },
      ),
    );
  }

  /// Independent navigation stack per tab
  Widget _buildTabNavigator(int id, Widget page) {
    return Navigator(
      key: Get.nestedKey(id),
      onGenerateRoute: (settings) {
        return GetPageRoute(
          settings: settings,
          page: () => page,
        );
      },
    );
  }
}
