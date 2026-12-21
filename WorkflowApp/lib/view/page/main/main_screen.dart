import 'package:opsifi_flutter/controller/login/login_controller.dart';
import 'package:opsifi_flutter/controller/main/main_controller.dart';
import 'package:opsifi_flutter/controller/notification/notification_controller.dart';
import 'package:opsifi_flutter/service/background_service.dart';
import 'package:opsifi_flutter/service/background_service_opsifi.dart';
import 'package:opsifi_flutter/service/firebase_messaging_service.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/svg.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_svg/svg.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  MainScreenController mainScreenController =
      Get.isRegistered<MainScreenController>()
          ? Get.find<MainScreenController>()
          : Get.put(MainScreenController());

  @override
  void initState() {
    super.initState();

    // Initialize Firebase Messaging Service
    _initializeFirebaseMessaging();

    // WebSocketService().streamListener();
    // SchedulerBinding.instance
    //     .addPostFrameCallback((_) => WebSocketService().streamListener());

    // Only call platform-specific features on mobile platforms
    if (!kIsWeb) {
      requestBatteryOptimization();
      initializeService();
    } else {
      print(
          '🌐 Web platform - Skipping battery optimization and foreground service');
    }

    print('data====2 userid> ${Globals.userId.toString()}');
    notificationController.getNotificationUnReadCount();
    notificationController.getNotificationBroadcastListAPI();
  }

  Future<void> _initializeFirebaseMessaging() async {
    try {
      // Ensure Firebase messaging is properly initialized
      await FirebaseMessagingService().initialize();

      // Note: Topic subscription is already handled in LoginVerifyController
      // No need to subscribe again here to avoid duplicates
      print('🔥 Firebase messaging service initialized in main screen');
    } catch (e) {
      print('❌ Error initializing Firebase messaging in main screen: $e');
    }
  }

  Future<void> _startForegroundTask() async {
    // Skip foreground task on web
    if (kIsWeb) {
      print('🌐 Web platform - Skipping foreground task');
      return;
    }

    requestBatteryOptimization();
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'foreground_service_channel_opsifi',
        channelName: 'Foreground Service',
        channelDescription: 'This channel is used for the foreground service.',
        channelImportance: NotificationChannelImportance.HIGH,
        priority: NotificationPriority.HIGH,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: const ForegroundTaskOptions(
        interval: 5000,
        isOnceEvent: false,
        autoRunOnBoot: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );

    print('onStart(starter =================');
    await FlutterForegroundTask.startService(
      notificationTitle: 'Foreground Service is running',
      notificationText: 'Tap to return to the app',
      callback: startCallback,
    );
    //     .then((value) {
    //   if (value) {
    //     print("Foreground service started successfully ${value}");
    //   } else {
    //     print("Failed to start foreground service ${value}");
    //   }
    // }).catchError((error) {
    //   print("Error starting foreground service: $error");
    // });
  }

  @pragma('vm:entry-point')
  void startCallback() {
    print("startCallback invoked");
    FlutterForegroundTask.setTaskHandler(MyTaskHandler());
  }

  Future<void> requestBatteryOptimization() async {
    // Skip battery optimization on web
    if (kIsWeb) {
      print('🌐 Web platform - Skipping battery optimization');
      return;
    }

    final isExempted =
        await FlutterForegroundTask.isIgnoringBatteryOptimizations;
    if (!isExempted) {
      await FlutterForegroundTask.requestIgnoreBatteryOptimization();
      await FlutterForegroundTask.requestNotificationPermission();
    }
  }

  Future<bool> _onWillPop() async {
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(MyStrings.areYouSure),
            content: const Text(MyStrings.doYouWantToExitFromThisApp),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () {
                  SystemNavigator.pop();
                },
                child: const Text('Yes'),
              ),
            ],
          ),
        )) ??
        false;
  }

  NotificationController notificationController =
      Get.isRegistered<NotificationController>()
          ? Get.find<NotificationController>()
          : Get.put(NotificationController());

  LoginScreenController loginScreenController =
      Get.isRegistered<LoginScreenController>()
          ? Get.find<LoginScreenController>()
          : Get.put(LoginScreenController());

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: GetBuilder<LoginScreenController>(builder: (loginController) {
          return FocusDetector(
            onFocusGained: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              bool? isLoggedIn = prefs.getBool(MyStrings.isShowedPopup);
              if (isLoggedIn == false || isLoggedIn == null) {
                loginController.getManageNotificationPopup(context);
              }
            },
            child: Obx(() {
              return mainScreenController
                  .pages[mainScreenController.selectedIndex.value];
            }),
          );
        }),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        // floatingActionButton: SizedBox(
        //   height: Globals.userType != UserType.event_pi_user.name ? 120 : 65,
        //   width: 55,
        //   child: Column(
        //     children: [
        //       Obx(() {
        //         return Stack(
        //           children: [
        //             Container(
        //               height: 55,
        //               width: 55,
        //               decoration: BoxDecoration(
        //                 gradient: const LinearGradient(
        //                   begin: Alignment(0.707, -0.707), // 135deg
        //                   end: Alignment(-0.707, 0.707),
        //                   colors: [
        //                     Color(0xFFD946EF), // hsl(280, 87%, 65%)
        //                     Color(0xFFEC4899), // hsl(340, 75%, 55%)
        //                   ],
        //                 ),
        //                 borderRadius: BorderRadius.circular(35),
        //                 boxShadow: [
        //                   BoxShadow(
        //                     color: const Color(0xFFD946EF).withOpacity(0.3),
        //                     blurRadius: 12,
        //                     offset: const Offset(0, 4),
        //                   ),
        //                 ],
        //               ),
        //               child: Material(
        //                 color: Colors.transparent,
        //                 child: InkWell(
        //                   borderRadius: BorderRadius.circular(35),
        //                   onTap: () {
        //                     Get.toNamed(AppRoutes.notificationScreen);
        //                   },
        //                   child: const Center(
        //                     child: Icon(
        //                       Icons.notifications,
        //                       color: Colors.white,
        //                       size: 24,
        //                     ),
        //                   ),
        //                 ),
        //               ),
        //             ),
        //             if (notificationController.unReadCount.value > 0)
        //               Positioned(
        //                   right: 0,
        //                   child: Container(
        //                     width: 15,
        //                     height: 15,
        //                     decoration: BoxDecoration(
        //                       borderRadius: BorderRadius.circular(50),
        //                       color: AppColor.red,
        //                     ),
        //                     child: Center(
        //                       child: Text(
        //                         notificationController.unReadCount.value
        //                             .toString(),
        //                         style: MyStyles.medium10
        //                             .copyWith(color: AppColor.white),
        //                       ),
        //                     ),
        //                   ))
        //           ],
        //         );
        //       }),
        //       Globals.userType != UserType.event_pi_user.name
        //           ? const SizedBox(
        //               height: 10,
        //             )
        //           : Container(),
        //       Globals.userType != UserType.event_pi_user.name
        //           ? Container(
        //               height: 55,
        //               width: 55,
        //               decoration: BoxDecoration(
        //                 gradient: const LinearGradient(
        //                   begin: Alignment(0.707, -0.707), // 135deg
        //                   end: Alignment(-0.707, 0.707),
        //                   colors: [
        //                     Color(0xFFD946EF), // hsl(280, 87%, 65%)
        //                     Color(0xFFEC4899), // hsl(340, 75%, 55%)
        //                   ],
        //                 ),
        //                 borderRadius: BorderRadius.circular(35),
        //                 boxShadow: [
        //                   BoxShadow(
        //                     color: const Color(0xFFD946EF).withOpacity(0.3),
        //                     blurRadius: 12,
        //                     offset: const Offset(0, 4),
        //                   ),
        //                 ],
        //               ),
        //               child: Material(
        //                 color: Colors.transparent,
        //                 child: InkWell(
        //                   borderRadius: BorderRadius.circular(35),
        //                   onTap: () {
        //                     Get.toNamed(AppRoutes.formsScreen);
        //                   },
        //                   child: const Center(
        //                     child: Icon(
        //                       Icons.file_open_rounded,
        //                       color: Colors.white,
        //                       size: 24,
        //                     ),
        //                   ),
        //                 ),
        //               ),
        //             )
        //           : Container()
        //     ],
        //   ),
        // ),
        bottomNavigationBar: Obx(() {
          return Container(
            height: 100, // Increased height to accommodate padding
            width: double.infinity,
            decoration: BoxDecoration(color: AppColor.white, boxShadow: [
              BoxShadow(
                  color: AppColor.grey.withOpacity(0.2),
                  blurRadius: 10.0,
                  spreadRadius: 5.0)
            ]),
            alignment: Alignment.center,
            padding: const EdgeInsets.only(bottom: 20), // Added bottom padding
            child: BottomNavigationBar(
              key: ValueKey(mainScreenController.selectedIndex.value),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              currentIndex: mainScreenController.selectedIndex.value,
              selectedLabelStyle: MyStyles.semiBold12.copyWith(height: 2),
              unselectedLabelStyle: MyStyles.semiBold12.copyWith(height: 2),
              selectedItemColor: AppColor.titleText,
              unselectedItemColor: AppColor.grey,
              items: <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                    icon: Container(
                      height: 22,
                      alignment: Alignment.bottomCenter,
                      child: SvgPicture.asset(
                        MySvg.home,
                        color: (mainScreenController.selectedIndex.value == 0)
                            ? AppColor.titleText
                            : AppColor.subText,
                      ),
                    ),
                    label: MyStrings.home),
                BottomNavigationBarItem(
                    icon: Container(
                      height: 22,
                      alignment: Alignment.bottomCenter,
                      child: SvgPicture.asset(
                        MySvg.issue,
                        color: (mainScreenController.selectedIndex.value == 1)
                            ? AppColor.titleText
                            : AppColor.subText,
                      ),
                    ),
                    label: MyStrings.issues),
                if (Globals.userType != UserType.event_pi_user.name)
                  BottomNavigationBarItem(
                      icon: Container(
                        height: 22,
                        alignment: Alignment.bottomCenter,
                        child: SvgPicture.asset(
                          MySvg.task,
                          color: (mainScreenController.selectedIndex.value == 2)
                              ? AppColor.titleText
                              : AppColor.subText,
                        ),
                      ),
                      label: MyStrings.tasks),
                BottomNavigationBarItem(
                    icon: Container(
                      height: 22,
                      alignment: Alignment.bottomCenter,
                      child: SvgPicture.asset(
                        MySvg.map,
                        color: (mainScreenController.selectedIndex.value == 3)
                            ? AppColor.titleText
                            : AppColor.subText,
                      ),
                    ),
                    label: MyStrings.event),
              ],
              onTap: (index) {
                mainScreenController.selectedIndex.value = index;
                print("mainScreenController.selectedIndex.value===========");
                print(mainScreenController.selectedIndex.value);
                if (Globals.userType == UserType.event_pi_user.name) {}
                onTabTapped(mainScreenController.selectedIndex.value);
              },
            ),
          );
        }),
      ),
    );
  }

  void onTabTapped(
    int index,
  ) {
    mainScreenController.selectedIndex.value = index;

    if (mainScreenController.selectedIndex.value == 0) {
      mainScreenController.selectedScreen('HomeScreen');
    }
    if (mainScreenController.selectedIndex.value == 1) {
      mainScreenController.selectedScreen('IssuesListScreen');
    }
    if (mainScreenController.selectedIndex.value == 2) {
      mainScreenController.selectedScreen('ViewAllTask');
    }
    if (mainScreenController.selectedIndex.value == 3) {
      mainScreenController.selectedScreen('EventListScreen');
    }
  }
}
