import 'dart:async';
import 'dart:io';

import 'package:opsifi_flutter/controller/create_task/create_task_controller.dart';
import 'package:opsifi_flutter/controller/main/event/event_controller.dart';
import 'package:opsifi_flutter/controller/main/home/home_controller.dart';
import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/db_handler/logs_helper.dart';
import 'package:opsifi_flutter/db_handler/face_embedding_db.dart';
import 'package:opsifi_flutter/model/local_db/logs/logs_db.dart';
import 'package:opsifi_flutter/model/response/task_detail/task_detail_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:dio/dio.dart';
import 'package:opsifi_flutter/service/firebase_messaging_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Validator {
  static String? validateNull(field, value) {
    if (value == null || value == '') {
      return '$field is required';
    }
    return null;
  }

  static validatePassword(String? password) {
    if (password == null || password == '') {
      return 'Password is required';
    }
    if (password.length < 8) {
      return 'Password should be at least 8 characters';
    }

    // Check for at least one uppercase letter
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    // Check for at least one number
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    // Check for at least one special character
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Password must contain at least one special character';
    }

    return null;
  }

  String formatTime(String timeString) {
    try {
      DateTime parsedTime;
      // First, try to parse as hh:mm:ss format (12-hour without AM/PM)
      try {
        parsedTime = DateFormat("HH:mm:ss").parse(timeString);
        // If it works, it's in HH:mm:ss (24-hour) format
      } catch (e) {
        // If that fails, try hh:mm a format (12-hour with AM/PM)
        try {
          parsedTime = DateFormat("hh:mm a").parse(timeString);
        } catch (e) {
          // if this fail
          try {
            parsedTime = DateFormat("hh:mm").parse(timeString);
          } catch (e) {
            // if this also fail
            return "Invalid Time";
          }
        }
      }

      // Format the parsed time into the desired format (hh:mm a)
      final formattedTime = DateFormat("hh:mm a").format(parsedTime);

      return formattedTime;
    } catch (e) {
      print("Error parsing or formatting time: $e");
      return "Invalid Time";
    }
  }

  static String getDuration(String toTime, String formTime) {
    var format = DateFormat("HH:mm:ss");
    var end = format.parse(formTime);
    var start = format.parse(toTime);
    if (end.isAfter(start) || end == start) {
      format = DateFormat("dd-MM-yyyy HH:mm:ss");
      end = format.parse("01-01-2024 $formTime");
      start = format.parse("02-01-2024 $toTime");
    }
    var difference = start.difference(end).inHours.toString();
    final int hours = start.difference(end).inHours;
    final int minutes = start.difference(end).inMinutes % 60;
    return "${hours}h ${minutes}m";
    if (difference == "0") {
      difference = "${start.difference(end).inMinutes} Minutes";
    } else {
      difference = "${start.difference(end).inHours} Hours";
    }
    return difference;
  }

  static String getDurationDate(
      String toTime, String formTime, String startDate, String endDate) {
    DateTime startDateTime =
        DateFormat("dd-MM-yyyy HH:mm:ss").parse("$startDate $formTime");
    DateTime endDateTime =
        DateFormat("dd-MM-yyyy HH:mm:ss").parse("$endDate $toTime");

// Calculate difference from start to end (not end to start)
    var difference = endDateTime.difference(startDateTime);
    final int totalHours = difference.inHours;
    final int days = totalHours ~/ 24; // Get complete days
    final int hours = totalHours % 24; // Remaining hours after full days
    final int minutes = difference.inMinutes % 60;
    return "${days}d ${hours}h ${minutes}m";
    // if (difference == "0") {
    //   difference = "${start.difference(end).inMinutes} Minutes";
    // } else {
    //   difference = "${start.difference(end).inHours} Hours";
    // }
    // return difference;
  }

  static void logoutUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // Unsubscribe from Firebase Cloud Messaging topics
    _unsubscribeFromFCMTopics();

    // Clear face embeddings database
    try {
      final faceDb = FaceEmbeddingDb();
      await faceDb.deleteAllEmbeddings();
      print('✅ Cleared all face embeddings from local database');
    } catch (e) {
      print('❌ Error clearing face embeddings: $e');
    }

    // Destroy controllers so new login starts fresh
    try {
      if (Get.isRegistered<CreateTaskController>()) {
        Get.delete<CreateTaskController>(force: true);
      }
    } catch (e) {
      print('Error deleting CreateTaskController: $e');
    }

    try {
      if (Get.isRegistered<TaskDetailController>()) {
        Get.delete<TaskDetailController>(force: true);
      }
    } catch (e) {
      print('Error deleting TaskDetailController: $e');
    }

    try {
      if (Get.isRegistered<HomeScreenController>()) {
        Get.delete<HomeScreenController>(force: true);
      }
    } catch (e) {
      print('Error deleting HomeScreenController: $e');
    }

    // Remove all authentication data
    await prefs.remove("loginData");
    await prefs.remove("token");
    await prefs.remove("db_name");
    await prefs.remove("tenant_id");
    await prefs.remove("username");

    // Clear global variables
    Globals.token = "";
    Globals.dbName = "";
    Globals.tenantId = "";
    Globals.userName = "";
    Globals.name = "";
    Globals.imageLink = "";
    Globals.userType = "";
    Globals.userId = "";
    Globals.email = "";
    Globals.mobile = "";
    Globals.storeName = "";
    Globals.storeId = 0;
    Globals.isPrimary = false;
    Globals.storeList = [];
    Globals.headers = {};
    Globals.headersJson = {};
    LogsDBHelper logsDBHelper = LogsDBHelper();
    List<LogsDB> list = await logsDBHelper.get(0);
    List<Map<String, dynamic>> data = [
      for (int i = 0; i < list.length; i++) ...[
        {
          "uuid": list[i].uuid,
          "product_name": list[i].productName,
          "product_barcode_id": list[i].productBarcodeId,
          "mrp": list[i].mrp,
          "sale_price": list[i].salePrice,
          "current_count": list[i].currentCount,
          "count": list[i].count,
          "round": list[i].round,
          "store_id": int.parse(list[i].storeId!),
          "event_id": int.parse(list[i].eventId!),
          "date_time": list[i].dateTime
        }
      ]
    ];
    Future<void> onSuccess() async {
      for (int i = 0; i < list.length; i++) {
        try {
          await logsDBHelper.update(
              LogsDB(
                  uuid: list[i].uuid,
                  productName: list[i].productName,
                  productBarcodeId: list[i].productBarcodeId,
                  mrp: list[i].mrp,
                  salePrice: list[i].salePrice,
                  currentCount: list[i].currentCount,
                  count: list[i].count,
                  round: list[i].round,
                  storeId: list[i].storeId,
                  eventId: list[i].eventId,
                  dateTime: list[i].dateTime,
                  flag: 1),
              list[i].uuid!);
        } catch (e) {
          print('error=> $e');
        }

        if (i >= data.length) {
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.remove("loginData");
          Get.offAndToNamed(AppRoutes.loginScreen);
        }
      }
    }

    if (data.isNotEmpty) {
      await Get.find<EventScreenController>().createLogs(data, onSuccess);
    } else {
      print("asdhgjhasdghsad data alogout");
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove("loginData");
      Get.offAndToNamed(AppRoutes.loginScreen);
    }
  }

  String checkTaskDetailStatus(
      TaskAssign? taskAssign, List<TaskAssignUser> taskAssignUser) {
    if (Globals.userType == UserType.manager.name.toString() || true) {
      if (taskAssign == null) {
        return "";
      }
      return taskAssign.status!;
    } else {
      if (taskAssignUser.isNotEmpty) {
        var taskAssignUserItem = taskAssignUser
            .where((userItem) =>
                userItem.userId.toString() == Globals.userId.toString())
            .toList();
        if (taskAssignUserItem.isNotEmpty) {
          return taskAssignUserItem[0].status;
        }
        return "";
      } else {
        return "";
      }
    }
  }

  int calculateGlobalDate(DateTime date) {
    DateTime now = DateTime.now();
    return DateTime(date.year, date.month, date.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
  }

  String checkTaskDetailSubStatus(
      TaskAssign? taskAssign, List<TaskAssignUser> taskAssignUser) {
    if (Globals.userType == UserType.manager.name.toString() || true) {
      if (taskAssign == null) {
        return "";
      }
      return taskAssign.sub_status != null ? taskAssign.sub_status! : "";
    } else {
      if (taskAssignUser.isNotEmpty) {
        var taskAssignUserItem = taskAssignUser
            .where((userItem) =>
                userItem.userId.toString() == Globals.userId.toString())
            .toList();
        if (taskAssignUserItem.isNotEmpty) {
          return taskAssignUserItem[0].sub_status != null
              ? taskAssignUserItem[0].sub_status!
              : "";
        }
        return "";
      } else {
        return "";
      }
    }
  }

  static Future<void> shareFileFromUrl(String fileUrl) async {
    try {
      // Get the temporary directory
      final Directory tempDir = await getTemporaryDirectory();

      // Define the file path
      final String filePath = '${tempDir.path}/${fileUrl.split('/').last}';

      // Download the file
      final Dio dio = Dio();
      dio.download(fileUrl, filePath);

      // Share the file
      Share.shareXFiles([XFile(filePath)]);
    } catch (e) {
      print("Error sharing file: $e");
    }
  }

  String dateTimeFormatter(String dateTime, {String? format}) {
    var dateValue =
        new DateFormat("yyyy-MM-ddTHH:mm:ssZ").parseUTC(dateTime).toLocal();

    return DateFormat("hh:mm a").format(dateValue);
  }

  static Future<void> _unsubscribeFromFCMTopics() async {
    try {
      // Skip unsubscription on web
      if (kIsWeb) {
        print('🌐 Running on Web - Skipping FCM topic unsubscription');
        return;
      }

      // Use the new Firebase messaging service
      if (Globals.tenantId.isNotEmpty && Globals.userId.isNotEmpty) {
        await FirebaseMessagingService().unsubscribeFromTopics(
          tenantId: Globals.tenantId,
          userId: Globals.userId,
        );
      }
    } catch (e) {
      print('❌ Error unsubscribing from FCM topics: $e');
    }
  }

  static bool isGlobalUserInAssigneesList(
      List<Map<String, dynamic>> taskAssigneesList,
      List<dynamic>? workflowSteps,
      bool checkWorkflowSteps) {
    try {
      // Check in taskAssigneesList
      if (checkWorkflowSteps) {
        // Check in workflowSteps if provided
        if (workflowSteps != null && workflowSteps.isNotEmpty) {
          for (var step in workflowSteps) {
            // print("step=> $step");
            // Check if step has assignedUser with userId
            if (step.assignedUser != null &&
                step.assignedUser!.userId != null) {
              String stepUserId = step.assignedUser!.userId.toString();
              String globalUserId = Globals.userId.toString();
              // Check if user matches AND status is NOT completed
              if (stepUserId == globalUserId) {
                String status = (step.assignedUser!.assignmentStatus ?? '')
                    .toString()
                    .toUpperCase();
                // print("stepUserId=> $stepUserId");
                // print("globalUserId=> $globalUserId");
                // print(
                //     "stepStatus=> ${(step.assignedUser!.assignmentStatus ?? '').toString().toUpperCase()}");
                // Return true only if status is NOT COMPLETED
                if (status != 'COMPLETED' && status != '') {
                  return true;
                }
              }
            }
          }
        }
      } else {
        if (taskAssigneesList.isNotEmpty) {
          for (var assignee in taskAssigneesList) {
            if (assignee['user_id'] != null) {
              String assigneeUserId = assignee['user_id'].toString();
              String globalUserId = Globals.userId.toString();

              // Check if user matches AND status is NOT completed
              if (assigneeUserId == globalUserId) {
                String status =
                    (assignee['status'] ?? '').toString().toUpperCase();
                // Return true only if status is NOT COMPLETED
                if (status != 'COMPLETED') {
                  return true;
                }
              }
            }
          }
        }
      }

      return false;
    } catch (e) {
      print('Error checking user in assignees list: $e');
      return false;
    }
  }
}
