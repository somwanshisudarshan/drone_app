import 'package:drone_app/control/shared_preference.dart';
import 'package:drone_app/theme/colors.dart';
import 'package:drone_app/theme/snackbar.dart';
import 'package:drone_app/theme/text_style.dart';
import 'package:drone_app/view/drone_connection.dart';
import 'package:drone_app/view/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController userName = TextEditingController();
  TextEditingController password = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20.w),

          child: Column(
            //crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30.h),
              Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Image.asset("assets/drone.png", width: double.infinity),
                  Text("AREONEXUS", style: AppText.appTitle),
                ],
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 70),
                child: Text(
                  "MULTI-PURPOSE DRONE SYSTEM",
                  style: AppText.buttonSecondary,
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 25.h),
              TextField(
                controller: userName,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.person),
                  iconColor: AppColors.icon,
                  hintText: "Username",
                  hintStyle: AppText.bodySecondary,
                  fillColor: AppColors.surface,
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              TextField(
                controller: password,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.lock),
                  iconColor: AppColors.icon,
                  hintText: "Password",
                  hintStyle: AppText.bodySecondary,
                  fillColor: AppColors.surface,
                  filled: true,
                  suffixIcon: IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.remove_red_eye_rounded),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                  ),
                  onPressed: () async {
                    String userNameText = userName.text.trim();
                    String passwordText = password.text.trim();

                    if (userNameText.isEmpty || passwordText.isEmpty) {
                      AppSnackBar.error("Please fill all fields");
                      return;
                    }

                    if (userNameText == "sudarshan" && passwordText == "1234") {
                      await SharedPreferanceController()
                          .setSharedpreferenceData(
                            username: userNameText,
                            password: passwordText,
                            isUserLoggedIn: true,
                          );

                      AppSnackBar.success("Login successful");
                      Get.off(() => DroneConnectionScreen());
                    } else {
                      AppSnackBar.error("Invalid username or password");
                    }
                  },
                  child: Text("Login", style: AppText.buttonPrimary),
                ),
              ),
              //Spacer(),
              Image.asset("assets/drone_sketch.png"),
            ],
          ),
        ),
      ),
    );
  }
}
