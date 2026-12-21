import 'package:opsifi_flutter/firebase_options.dart';
import 'package:opsifi_flutter/routes/app_pages.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/service/firebase_messaging_service.dart';
import 'package:opsifi_flutter/service/notification_permision.dart';
import 'package:opsifi_flutter/service/notification_service.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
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

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set background message handler before any Firebase operations
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize notification services
  NotificationService().initNotification();

  // Initialize Firebase Messaging Service
  await FirebaseMessagingService().initialize();

  // Request notification permissions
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
