import 'package:bkd_flutter/routes/app_pages.dart';
import 'package:bkd_flutter/routes/app_routes.dart';
import 'package:bkd_flutter/service/notification_permision.dart';
import 'package:bkd_flutter/service/notification_service.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveBoolean(String key, bool value) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool(key, value);
}

Future<bool?> getBoolean(String key) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getBool(key);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await saveBoolean(key, false);
  //
/*  const String key = MyStrings.isShowedPopup;
  await saveBoolean(key, false);

  // Retrieve the boolean value
  bool? isLoggedIn = await getBoolean(key);

  print("Is Logged In: $isLoggedIn");
  // Save a boolean value*/
  NotificationService().initNotification();
  // FlutterAppBadgeControl.updateBadgeCount(5);
  requestNotificationPermission();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: MyStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColor.appPrimary),
        fontFamily: 'Montserrat',
        useMaterial3: true,
      ),
      getPages: AppPages.pages,
      initialRoute: AppRoutes.splashScreen,
    );
  }
}
