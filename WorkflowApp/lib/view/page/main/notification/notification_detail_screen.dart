import 'dart:convert';

import 'package:opsifi_flutter/controller/main/event/event_controller.dart';
import 'package:opsifi_flutter/controller/main/issues/issues_controller.dart';
import 'package:opsifi_flutter/controller/main/main_controller.dart';
import 'package:opsifi_flutter/controller/notification/notification_controller.dart';
import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class NotificationDetailScreen extends StatefulWidget {
  NotificationDetailScreen({super.key});

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  MainScreenController mainScreenController =
      Get.isRegistered<MainScreenController>()
          ? Get.find<MainScreenController>()
          : Get.put(MainScreenController());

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
  NotificationController notificationController =
      Get.isRegistered<NotificationController>()
          ? Get.find<NotificationController>()
          : Get.put(NotificationController());

  Map<String, dynamic> message = {};
  int? id;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    message = jsonDecode(Get.arguments['message']);
    id = jsonDecode(Get.arguments['id'].toString());
    notificationController.getNotificationReadAPi(id.toString());
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) async {
        message = jsonDecode(Get.arguments['message']);
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: const Text(
            MyStrings.detail,
            style: MyStyles.semiBold18,
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat('dd MMM, yyyy').format(Get.arguments['date']),
                    style:
                        MyStyles.semiBold14.copyWith(color: AppColor.greyText)),
                Container(
                  margin: const EdgeInsets.only(bottom: 5, top: 5),
                  width: Get.width * 0.8,
                  child: Text(
                    message["title"].toString().capitalize!,
                    maxLines: 2,
                    style: MyStyles.semiBold18
                        .copyWith(color: AppColor.titleText, height: 1.5),
                  ),
                ),
                RichText(
                    text: TextSpan(children: [
                  TextSpan(
                      text: message["user_type"].toString(),
                      style: MyStyles.semiBold14
                          .copyWith(color: AppColor.greyLightText))
                ])),
                const SizedBox(
                  height: 20,
                ),
                // HtmlWidget(
                //   message["message"],
                //   textStyle:
                //       MyStyles.medium16.copyWith(color: AppColor.titleText),
                // )
                Html(
                  data: message["message"],
                  extensions: [
                    TagExtension(
                      tagsToExtend: {"flutter"},
                      child: const FlutterLogo(),
                    ),
                  ],
                  style: {
                    "p.fancy": Style(
                      textAlign: TextAlign.center,
                      backgroundColor: Colors.grey,
                      margin: Margins(
                          left: Margin(50, Unit.px), right: Margin.auto()),
                      width: Width(300, Unit.px),
                      fontWeight: FontWeight.bold,
                    ),
                  },
                )
              ],
            ),
          ),
        ),
        // floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        // floatingActionButton: message["notification_type"] ==
        //         NotificationType.notification.name
        //     ? const SizedBox()
        //     : Container(
        //         margin: const EdgeInsets.symmetric(vertical: 10),
        //         height: 40,
        //         width: 150,
        //         child: Obx(() {
        //           if (mainScreenController.selectedIndex.value == null) {
        //             return const SizedBox();
        //           }
        //           return SizedBox(
        //             width: double.infinity,
        //             height: 50,
        //             child: CustomElevatedButton(
        //               loading:
        //                   taskDetailController.isLoadingNotificationApi.value,
        //               text: message["notification_type"] ==
        //                       NotificationType.notification.name
        //                   ? MyStrings.save
        //                   : message["notification_type"] ==
        //                           NotificationType.event.name
        //                       ? MyStrings.goToEvent
        //                       : message["notification_type"] ==
        //                               NotificationType.issue.name
        //                           ? MyStrings.goToIssue
        //                           : message["notification_type"] ==
        //                                   NotificationType.task.name
        //                               ? MyStrings.goToTask
        //                               : MyStrings.save,
        //               onPressed: () {
        //                 print(message);
        //                 if (message["notification_type"] ==
        //                     NotificationType.event.name) {
        //                   eventScreenController.updateAutherotyList(
        //                       message["action_id"].toString());
        //                   eventScreenController
        //                       .getEventDetails(message["action_id"].toString());
        //                   Get.toNamed(AppRoutes.eventDetailScreen,
        //                           arguments: message["action_id"])
        //                       ?.then((onValue) {
        //                     eventScreenController.getEventList();
        //                   });
        //                 } else if (message["notification_type"] ==
        //                     NotificationType.issue.name) {
        //                   issuesController
        //                       .getIssuesDetail(message["action_id"].toString());
        //                   Get.toNamed(AppRoutes.issueDetailScreen,
        //                           arguments: message["action_id"])
        //                       ?.then((onValue) {
        //                     issuesController.getIssuesList();
        //                   });
        //                 } else if (message["notification_type"] ==
        //                     NotificationType.task.name) {
        //                   taskDetailController.getTaskDetailForNotification(
        //                       message["action_id"]);
        //                 }
        //               },
        //             ),
        //           );
        //         }),
        //       ),
      ),
    );
  }
}
