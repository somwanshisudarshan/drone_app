import 'package:drone_app/control/drone_connction_controller.dart';
import 'package:drone_app/view/defence_screen.dart';
import 'package:drone_app/view/splash_screen.dart';
import 'package:drone_app/view/text.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
 await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyAR7HvGLu884TVhAvSwFpOQnAVUJ0TvbdY",
      appId: "1:222848881107:android:6273901db848973bf5df26",
      messagingSenderId: "222848881107",
      projectId: "aeronexus-f43b0",
    ),
  );
  Get.put(DroneConnectionController());
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(360, 690),
      minTextAdapt: true,
      
      splitScreenMode: true,
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        home:SplashScreen()
      ),
    );
  }
}
