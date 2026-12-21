import 'dart:convert';
import 'dart:developer';

import 'package:opsifi_flutter/model/response/broadcast/broeadcastList_model.dart';
import 'package:opsifi_flutter/model/response/notification/notification_list_response.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../utils/colors.dart';

class NotificationController extends GetxController implements GetxService {
  Rxn<NotificationListResponse> notificationListResponse = Rxn();
  bool loadNotificationList = false;
  int page = 1;
  int pageSize = 20;

  RxInt unReadCount = 0.obs;
  RxInt broadCastUnReadCount = 0.obs;

  DateTime? selectedDate;
  String? selectedDateString;

  pickDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColor.appPrimary, // Change header background color
            hintColor: AppColor.appPrimary, // Change button color
            colorScheme: ColorScheme.light(
              primary: AppColor.appPrimary,
            ),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && pickedDate != selectedDate) {
      selectedDate = pickedDate;
      update();
    }

    // var temp  = TextEditingController(text:DateFormat('yyyy-MM-dd').format(_selectedDate!) );

    selectedDateString = DateFormat('yyyy-MM-dd').format(selectedDate!);
    update();

    update();
  }

  Rx<String>? searchNotificationText = "".obs;

  Future<void> getNotificationListData(
      {String? time = 'new', String? date}) async {
    print('test-------------------------------1');
    try {
      loadNotificationList = true;
      update();
      var url =
          "${EndPoints.notificationList}?page=$page&pageSize=$pageSize${searchNotificationText?.value != "" ? '&search=${searchNotificationText?.value}' : ""}"
          "${time != "" ? '&time=${time ?? "new"}' : ""}";
      var newUrl =
          addStoreIdWithApi(url, isAmpersand: true, date: date ?? Globals.date);

      print('====== API REQUEST: getNotificationListData ======');
      print('URL: $newUrl');
      print('Headers: ${Globals.headers}');
      print('Page: $page, Time: $time, Date: ${date ?? Globals.date}');
      print('==================================================');

      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print('statuscode------------- ${response.statusCode}');
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        var tempLog = NotificationListResponse.fromJson(data["data"]);
        if (page == 1) {
          notificationListResponse.value =
              NotificationListResponse.fromJson(data["data"]);
        } else {
          notificationListResponse.value!.data = [
            ...?notificationListResponse.value!.data,
            ...?tempLog.data
          ];
          notificationListResponse.refresh(); // Trigger UI update
        }
        print(
            'length ----------- ${notificationListResponse.value!.data?.length}');
      } else {
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in getNotificationList ====== ');
          print('API: $newUrl');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headers}');
          // TODO: Uncomment when authentication is ready
          Validator.logoutUser();
        }
        var errorMessage = 'Request failed';
        if (response.body.isNotEmpty) {
          try {
            errorMessage =
                json.decode(response.body)['message'] ?? errorMessage;
          } catch (e) {
            errorMessage = response.body;
          }
        }
        // ExceptionHandling().handleError(response.statusCode, errorMessage);
      }
      loadNotificationList = false;
      update();
    } catch (e) {
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      loadNotificationList = false;
      update();
      rethrow;
    }
  }

  Rxn<BroadcastListModelResponse> broadCastListResponse = Rxn();
  bool loadBroadNotificationList = false;
  int broadNotificationPage = 1;
  int broadNotificationPageSize = 20;
  Rx<String>? searchText = "".obs;

  Future<void> getNotificationBroadcastListAPI(
      {String? time, String? date}) async {
    try {
      loadBroadNotificationList = true;
      update();
      var url =
          "${EndPoints.notificationBroadcastList}?page=$broadNotificationPage&pageSize=$broadNotificationPageSize${searchText?.value != "" ? '&search=${searchText?.value}' : ""}"
          "${time != "" ? '&time=$time' : ""}";
      var newUrl =
          addStoreIdWithApi(url, isAmpersand: true, date: date ?? Globals.date);

      print('====== API REQUEST: getNotificationBroadcastListAPI ======');
      print('URL: $newUrl');
      print('Headers: ${Globals.headers}');
      print(
          'Page: $broadNotificationPage, Time: $time, Date: ${date ?? Globals.date}');
      print('======================================================');

      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print(
          '==========================response.body============================');
      print(response.body);
      print(
          '===================================================================');
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        var tempLog = BroadcastListModelResponse.fromJson(data);
        if (broadNotificationPage == 1) {
          broadCastListResponse.value =
              BroadcastListModelResponse.fromJson(data);
        } else {
          print(
              'newUrl==broadCastListResponse============== ${broadCastListResponse.value!.data?.brodcasts?.length}');
          var valueTemp = [
            ...?broadCastListResponse.value!.data?.brodcasts,
            ...?tempLog.data?.brodcasts
          ];
          broadCastListResponse.value?.data?.brodcasts = valueTemp;
          broadCastListResponse.refresh(); // Trigger UI update
          print(
              'newUrl===broadCastListResponse============= ${broadCastListResponse.value!.data?.brodcasts?.length}');
        }
        broadCastUnReadCount.value =
            broadCastListResponse.value!.data!.unreadCount!;
      } else {
        print('====== API ERROR in getNotificationBroadcastListAPI ======');
        print('API: $newUrl');
        print('Status Code: ${response.statusCode}');
        print('Response: ${response.body}');
        print('Headers: ${Globals.headers}');

        // Check for database errors
        if (response.body.contains('does not exist') ||
            response.body.contains('column')) {
          print('⚠️ DATABASE SCHEMA ERROR DETECTED');
          print('This is a BACKEND issue - database column/table missing');
          print('Contact backend team to fix database schema');
        }

        if (response.statusCode == 401 || response.statusCode == 403) {
          print('🔒 AUTHENTICATION ERROR - Token may be invalid/expired');
          // TODO: Uncomment when authentication is ready
          // Validator.logoutUser();
        }
        print('=========================================================');

        // ExceptionHandling().handleApiError(response, newUrl);
      }
      loadBroadNotificationList = false;
      update();
    } catch (e) {
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      loadBroadNotificationList = false;
      update();
      rethrow;
    }
  }

  Future<void> getNotificationReadAPi(String taskID) async {
    var newUrl = addStoreIdWithApi(EndPoints.notificationRead + taskID);
    print('====== API REQUEST: getNotificationReadAPi ======');
    print('URL: $newUrl');
    print('Headers: ${Globals.headersJson}');
    print('=====================================================');
    try {
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headersJson);
      if (response.statusCode == 200) {
        getNotificationUnReadCount();
      } else {
        // TODO: Uncomment when authentication is ready
        // if (response.statusCode == 401 || response.statusCode == 403) {
        //   Validator.logoutUser();
        // }
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in getNotificationReadAPi ====== ');
          print('API: $newUrl');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headersJson}');
        }
        // ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> getNotificationUnReadCount() async {
    var newUrl = addStoreIdWithApi(EndPoints.notificationUnreadCount);
    try {
      print('====== API REQUEST: getNotificationUnReadCount ======');
      print('URL: $newUrl');
      print('Headers: ${Globals.headersJson}');
      print('=====================================================');

      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headersJson);
      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        print('Unread count response: $data');
        if (data["data"] != null && data["data"]['unreadCount'] != null) {
          unReadCount.value = data["data"]['unreadCount'];
          print('✅ Notification unread count: ${unReadCount.value}');
        }
      } else {
        // TODO: Uncomment when authentication is ready
        // if (response.statusCode == 401 || response.statusCode == 403) {
        //   Validator.logoutUser();
        // }
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in getNotificationUnReadCount ====== ');
          print('API: $newUrl');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headersJson}');
        }
        // ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }
}
