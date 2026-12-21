import 'dart:convert';

import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:opsifi_flutter/controller/main/event/event_controller.dart';
import 'package:opsifi_flutter/controller/main/issues/issues_controller.dart';
import 'package:opsifi_flutter/controller/main/main_controller.dart';
import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

EventScreenController eventScreenController =
    Get.isRegistered<EventScreenController>()
        ? Get.find<EventScreenController>()
        : Get.put(EventScreenController());

IssuesController issuesController = Get.isRegistered<IssuesController>()
    ? Get.find<IssuesController>()
    : Get.put(IssuesController());

TaskDetailController taskDetailController =
    Get.isRegistered<TaskDetailController>()
        ? Get.find<TaskDetailController>()
        : Get.put(TaskDetailController());
MainScreenController mainScreenController =
    Get.isRegistered<MainScreenController>()
        ? Get.find<MainScreenController>()
        : Get.put(MainScreenController());

class NotificationService {
  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotification() async {
    AndroidInitializationSettings initializationSettingsAndroid =
        const AndroidInitializationSettings('opsifi_logo');

    var initializationSettingsIOS = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
        onDidReceiveLocalNotification:
            (int id, String? title, String? body, String? payload) async {});

    var initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid, iOS: initializationSettingsIOS);
    notificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse: onDidReceiveNotificationResponse);
  }

  void onDidReceiveNotificationResponse(
      NotificationResponse notificationResponse) async {
    final String? payload = notificationResponse.payload;

    if (notificationResponse.payload != null) {
      debugPrint('notification payload: $payload');
      onClickEvent(
          jsonDecode(payload!)['type'], jsonDecode(payload)['action_id']);
    }
  }

  onClickEvent(String type, action_id) {
    // switch (type) {
    //   case "event":
    //     eventScreenController.updateAutherotyList(action_id.toString());
    //     eventScreenController.getEventDetails(action_id!);
    //     Get.toNamed(AppRoutes.eventDetailScreen, arguments: action_id)
    //         ?.then((onValue) {
    //       eventScreenController.getEventList();
    //     });
    //     break;
    //   case "issue":
    //     issuesController.getIssuesDetail(action_id!);
    //     Get.toNamed(AppRoutes.issueDetailScreen, arguments: action_id)
    //         ?.then((onValue) {
    //       issuesController.getIssuesList();
    //     });
    //     break;
    //   case "task":
    //     taskDetailController.getTaskDetailForNotification(action_id);
    //     break;
    //   case "notification":
    //     Get.toNamed(AppRoutes.broadcastListScreenScreen);
    //     break;
    //   default:
    // }
  }

  notificationDetails() {
    return const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel', // ID of the notification channel
          'High Importance Notifications', // Name of the channel
          channelDescription:
              'This channel is used for important notifications.',
          importance: Importance.high, // Makes it a heads-up notification
          priority: Priority.high, // Display priority
          playSound: true,
          setAsGroupSummary: true,
          ticker: 'ticker',
        ),
        iOS: DarwinNotificationDetails());
  }

  Future showNotification(
      {int id = 0,
      String? title,
      String? body,
      String? payLoad,
      String? type,
      String? action_id}) async {
    // Update the badge count
    AppBadgePlus.updateBadge(2);
    return notificationsPlugin.show(
        id, title, body, await notificationDetails(),
        payload: jsonEncode({'type': type, "action_id": action_id}));
  }
}
