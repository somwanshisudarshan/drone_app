
import 'package:drone_app/view/crop.dart';
import 'package:drone_app/view/dashboard_screen.dart';
import 'package:drone_app/view/defence_screen.dart';
import 'package:drone_app/view/firedetection_screen.dart';
import 'package:drone_app/view/flight_control_screen.dart';
import 'package:drone_app/view/sprayer_screen.dart';

import 'package:drone_app/view/text.dart';
import 'package:get/get.dart';


class AppPage {
  List<GetPage> routes = [
    GetPage(name: navBar, page: () =>SprayingSpreaderScreen()),
    GetPage(name: home, page: () => DashboardScreen()),
    GetPage(name: crop, page: () => CropDiseaseDetectionScreen()),
    GetPage(name: flight, page: () => FlightControlScreen()),
    GetPage(name: fire, page: () => FireDetectionScreen()),
    GetPage(name: car, page: () => CarControlScreen()),
     GetPage(name:defence, page: () => DefenseScreen())
  
  ];
  static String navBar = '/';
  static String home = '/home';
  static String crop = '/crop';
  static String flight = '/flight';
  static String fire = '/fire';
  static String car = '/car';
  static String defence='/defence';
  
  static getNavBar() => navBar;
  static getHome() => home;
  static getcrop() => crop;
  static getflight() => flight;
  static getfire() => fire;
  static getcar() => car;
  static getdefence()=> defence;
 
}
