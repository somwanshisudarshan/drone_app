import 'package:drone_app/control/shared_preference.dart';
import 'package:drone_app/theme/colors.dart';
import 'package:drone_app/view/dashboard_screen.dart';
import 'package:drone_app/view/drone_connection.dart';
import 'package:drone_app/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState(){
    super.initState();
    navigateToScreen();
  }
  void navigateToScreen() async {
  await Future.delayed(const Duration(seconds: 2));

  final sharedPref = SharedPreferanceController();
  await sharedPref.getSharedPreferenceData();

  if (sharedPref.isUserLoggedIn) {
    Get.off(
      () => DroneConnectionScreen(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 800),
    );
  } else {
    Get.off(
      () => LoginScreen(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 800),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:AppColors.primary ,
      body:Image.asset("assets/splashScreen.png",height: double.infinity,
      fit: BoxFit.fill)
    );
  }
}