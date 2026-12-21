import 'dart:convert';
import 'dart:developer';

import 'package:opsifi_flutter/db_handler/logs_helper.dart';
import 'package:opsifi_flutter/model/local_db/logs/logs_db.dart';
import 'package:opsifi_flutter/model/response/event/event_detail_model.dart';
import 'package:opsifi_flutter/model/response/event/event_list_model.dart';
import 'package:opsifi_flutter/model/response/event/logs_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

class EventScreenController extends GetxController {
  RxString searchProductBarcodeId = "".obs;

  Rxn<EventListModel> eventListData = Rxn();

  Future<void> getEventList() async {
    try {
      var newUrl = addStoreIdWithApi(EndPoints.eventList);
      print("event list ${newUrl} ${Globals.headers}");

      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print("event list ${response.body}");
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        eventListData.value = EventListModel.fromJson(data);
        update();
      } else {
        // TODO: Uncomment when authentication is ready
        // if (response.statusCode == 401 || response.statusCode == 403) {
        //   Validator.logoutUser();
        // }
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in getEventList ====== ');
          print('API: $newUrl');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headers}');
        }
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      print("event list error ${e}");
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Rxn<EventDetailModel> eventDetails = Rxn();

  Future<void> getEventDetails(String eventId) async {
    var newUrl = addStoreIdWithApi(EndPoints.eventDetails + eventId);
    try {
      eventDetails = Rxn();
      update();
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        eventDetails.value = EventDetailModel.fromJson(data);
        changeStatusButtons(eventDetails.value!.data!.status.toString());
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
        update();
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  List<String> StatusOptions = [
    EventStatus.STARTED.name,
    EventStatus.PAUSED.name,
    EventStatus.COMPLETED.name,
    EventStatus.CANCEL.name
  ];
  List<String> StatusOptionsName = ["Start", "Pause", "Complete", "Cancel"];

  Future<void> changeStatusButtons(String status) async {
    switch (status) {
      case "STARTED":
        StatusOptions = [
          EventStatus.PAUSED.name,
          EventStatus.COMPLETED.name,
          EventStatus.CANCEL.name
        ];
        StatusOptionsName = ["Pause", "Complete", "Cancel"];
        break;
      case "PAUSED":
        StatusOptions = [EventStatus.STARTED.name, EventStatus.CANCEL.name];
        StatusOptionsName = ["Start", "Cancel"];
        break;
      case "NOT_STARTED":
        StatusOptions = [EventStatus.STARTED.name, EventStatus.CANCEL.name];
        StatusOptionsName = ["Start", "Cancel"];
        break;
      case "COMPLETED":
        StatusOptions = [];
        break;
      case "CANCEL":
        StatusOptions = [];
      case "ANALYTICS_DONE":
        StatusOptions = [];
        break;
      default:
        update();
    }
  }

  int page = 1;
  int pageSize = 10;
  String productBarcodeId = "";
  String username = "";
  bool loadLogsList = false;

  clearLogsCache() {
    page = 1;
    searchProductBarcodeId.value = "";
    username = "";
    productBarcodeId = "";
    logsDetails.value = null;
  }

  Rxn<LogsModel> logsDetails = Rxn();

  Future<void> getLogs(String eventId) async {
    try {
      loadLogsList = true;
      var url =
          "${EndPoints.eventProductLogList}${eventId}?page=${page}&pageSize=${pageSize}";
      var newUrl = addStoreIdWithApi(url, isAmpersand: true);
      url = newUrl;

      if (productBarcodeId != "") {
        url = "$url&productBarcodeId=$productBarcodeId";
      }
      if (username != "") {
        url = "$url&username=$username";
      }
      var response = await http.get(Uri.parse(url), headers: Globals.headers);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        var tempLog = LogsModel.fromJson(data);
        if (page == 1) {
          logsDetails.value = LogsModel.fromJson(data);
        } else {
          logsDetails.value!.data = [
            ...?logsDetails.value!.data,
            ...?tempLog.data
          ];
        }

        update();
        updateDataLogsInLocal(tempLog.data!);
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
      loadLogsList = false;
    } catch (e) {
      loadLogsList = false;
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      update();
      rethrow;
    }
  }

  Future<void> createLogs(
      List<Map<String, dynamic>> list, Function onSuccess) async {
    var newUrl = addStoreIdWithApi(EndPoints.eventProductLogCreate);
    try {
      var headers = Globals.headersJson;
      var request = http.Request('POST', Uri.parse(newUrl));
      request.body = json.encode(list);
      request.headers.addAll(headers);
      http.StreamedResponse streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        onSuccess.call();
        // CustomToast.instance.showMsg("C Successfully");
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> editLogs(
      String uuid,
      String productName,
      String productBarcodeId,
      String mrp,
      String salePrice,
      String round,
      String currentCount,
      String count,
      String storeId,
      String eventId,
      DateTime dateTime,
      String user_id,
      Function onSuccess) async {
    try {
      var headers = Globals.headersJson;

      var newUrl = addStoreIdWithApi(EndPoints.eventProductLogEdit);

      var request = http.Request('POST', Uri.parse(newUrl));

      request.body = json.encode({
        "uuid": uuid,
        "product_name": productName,
        "product_barcode_id": productBarcodeId,
        "mrp": num.parse(mrp),
        "sale_price": num.parse(salePrice),
        "round": round,
        "current_count": int.parse(currentCount),
        "count": int.parse(count),
        "store_id": int.parse(storeId),
        "event_id": int.parse(eventId),
        "user_id": user_id,
        "date_time": dateTime.toString()
      });

      request.headers.addAll(headers);

      http.StreamedResponse streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        onSuccess.call();
        CustomToast.instance.showMsg(MyStrings.editSuccessfully);
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> statusUpdate(int eventId, String status) async {
    try {
      var newUrl = addStoreIdWithApi(EndPoints.eventStatusUpate);

      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson,
          body:
              json.encode({"event_id": eventId.toString(), "status": status}));
      changeStatusButtons(status);
      Get.back();
      if (response.statusCode == 200) {
        eventDetails.value!.data!.status = status;
        changeStatusButtons(status);
        CustomToast.instance.showMsg("Status Updated Successfully");
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  LogsDBHelper logsDBHelper = LogsDBHelper();

  updateDataLogsInLocal(List<LogsItem> logsData) async {
    for (var i = 0; i < logsData.length; i++) {
      var item = logsData[i];
      List<LogsDB> tempLogs = await logsDBHelper.getByUuid(item!.uuid!);
      if (tempLogs.isNotEmpty) {
        logsDBHelper
            .update(
                LogsDB(
                    uuid: item.uuid,
                    productName: item.productName,
                    productBarcodeId: item.productBarcodeId,
                    mrp: num.parse(item.mrp!),
                    salePrice: num.parse(item.salePrice!),
                    round: item.round,
                    currentCount: item.currentCount,
                    username: item.user!.username,
                    user_id: item.user!.user_id.toString(),
                    count: int.parse(item!.count.toString()),
                    storeId: item.storeId.toString(),
                    eventId: item.eventId.toString(),
                    dateTime: item.dateTime.toString(),
                    flag: 1),
                item!.uuid!)
            .then((value) {
          log(value.toString());
        }, onError: (error) {
          log(error.toString());
        });
      } else {
        logsDBHelper!
            .insert(LogsDB(
                uuid: item.uuid,
                productName: item.productName,
                productBarcodeId: item.productBarcodeId,
                mrp: num.parse(item.mrp!),
                round: item.round,
                salePrice: num.parse(item.salePrice!),
                currentCount: item.currentCount,
                username: item.user!.username,
                user_id: item.user!.user_id.toString(),
                count: int.parse(item!.count.toString()),
                storeId: item.storeId.toString(),
                eventId: item.eventId.toString(),
                dateTime: item.dateTime.toString(),
                flag: 1))
            .then((value) {
          log(value.toString());
        }, onError: (error) {
          log(error.toString());
        });
      }
    }
  }

  Future<void> updateAutherotyList(String eventId) async {
    var newUrl = addStoreIdWithApi(EndPoints.authorityUpdateList + eventId);

    try {
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        List<dynamic> tempLogsListJson = data["data"];
        List<LogsItem> tempLogsList = [];
        for (var i = 0; i < tempLogsListJson.length; i++) {
          tempLogsList.add(
              LogsItem.fromJson(tempLogsListJson[i] as Map<String, dynamic>));
        }
        updateDataLogsInLocal(tempLogsList);
      } else {
        print(response.body);
        // ExceptionHandling().handleError(
        //     response.statusCode, json.decode(response.body)['message']);
        update();
      }
    } catch (e) {
      print(e);
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  List qrInData = [BarcodeFormat.dataMatrix, BarcodeFormat.qrCode];

  bool checkBarcode(BarcodeFormat formate) {
    return qrInData.contains(formate);
  }
}
