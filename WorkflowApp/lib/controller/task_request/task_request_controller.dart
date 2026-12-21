import 'package:get/get.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/model/response/task_detail/task_model.dart';
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class TaskRequestController extends GetxController {
  // Observable variables
  var isLoading = false.obs;
  var taskRequestList = <Map<String, dynamic>>[].obs;
  var currentTaskDetail = Rxn<Map<String, dynamic>>();

  // Task list response using existing model
  Rxn<TaskListModel> taskRequestListResponse = Rxn<TaskListModel>();
  int page = 1;
  int pageSize = 1000;
  bool loadTaskRequestList = false;

  // API Methods

  /// Get list of tasks awaiting review
  Future<void> getTaskRequestList({String? approveStatus}) async {
    try {
      print('');
      print('████████████████████████████████████████████');
      print('█ CALLING getTaskRequestList');
      print('█ Page: $page');
      print('█ PageSize: $pageSize');
      print('█ Approve Status: $approveStatus');

      taskRequestListResponse = Rxn();
      update();
      loadTaskRequestList = true;

      // Use the same endpoint as task list but with review=true parameter
      var url =
          "${EndPoints.taskList}?page=$page&pageSize=$pageSize&review=true";

      // Add approve_status filter if provided
      if (approveStatus != null && approveStatus != 'ALL') {
        url += "&approve_status=$approveStatus";
      }

      // Ensure we have a valid date - use today if Globals.date is empty
      String selectedDate = Globals.date.isNotEmpty
          ? Globals.date
          : DateFormat('yyyy-MM-dd').format(DateTime.now());
      print('█ Selected Date: $selectedDate');

      var newUrl =
          addStoreIdWithApi(url, isAmpersand: true, date: selectedDate);
      print('█ API URL: $newUrl');
      print('█ Headers: ${Globals.headers}');
      print('████████████████████████████████████████████');

      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);

      print('█ Response Status: ${response.statusCode}');
      print('█ Response Body Length: ${response.body.length}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        taskRequestListResponse.value = TaskListModel.fromJson(data);

        // Update the old taskRequestList for backward compatibility
        List<Map<String, dynamic>> allTasks = [];

        // Add regular tasks
        if (taskRequestListResponse.value?.data?.regularTasksList != null) {
          for (var task
              in taskRequestListResponse.value!.data!.regularTasksList!) {
            allTasks.add(task.toJson());
          }
        }

        // Add irregular tasks
        if (taskRequestListResponse.value?.data?.irregularTasksList != null) {
          for (var task
              in taskRequestListResponse.value!.data!.irregularTasksList!) {
            allTasks.add(task.toJson());
          }
        }

        taskRequestList.value = allTasks;

        print(
            '█ Regular Tasks: ${taskRequestListResponse.value?.data?.regularTasksList?.length ?? 0}');
        print(
            '█ Irregular Tasks: ${taskRequestListResponse.value?.data?.irregularTasksList?.length ?? 0}');
        print(
            '🟢 TaskRequestController: Successfully loaded ${taskRequestList.length} task requests');

        update();
      } else {
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in getTaskRequestList ====== ');
          print('API: $newUrl');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headers}');
          Validator.logoutUser();
        }
        ExceptionHandling().handleApiError(response, newUrl);
      }

      loadTaskRequestList = false;
    } catch (e) {
      loadTaskRequestList = false;
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log('TaskRequestController Error: ${e.toString()}');

      // Simple fallback - empty list
      print('🔴 TaskRequestController: API failed, setting empty list');
      taskRequestList.value = [];
      taskRequestListResponse.value = null;
      update();
    }
  }

  /// Get detailed information for a specific task request
  Future<void> getTaskRequestDetail(
      String taskScheduleId, int assignedUserId) async {
    try {
      isLoading.value = true;
      print('');
      print('████████████████████████████████████████████');
      print('█ CALLING getTaskRequestDetail');
      print('█ Task Schedule ID: $taskScheduleId');
      print('█ Assigned User ID: $assignedUserId');

      // Use the correct task detail review endpoint with proper user_id
      var url =
          "${EndPoints.baseUrl}task/detailreview/$taskScheduleId?user_id=$assignedUserId";
      var newUrl = addStoreIdWithApi(url, isAmpersand: true);
      print('█ API URL: $newUrl');
      print('█ Headers: ${Globals.headers}');
      print('████████████████████████████████████████████');

      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);

      print('█ Response Status: ${response.statusCode}');
      print('█ Response Body Length: ${response.body.length}');

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          currentTaskDetail.value = responseData['data'];
          print('🟢 TaskRequestController: Successfully loaded task detail');
        } else {
          print(
              '🔴 TaskRequestController: API Error - ${responseData['message']}');
          currentTaskDetail.value = null;
        }
      } else {
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in getTaskRequestDetail ====== ');
          print('API: $newUrl');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headers}');
          Validator.logoutUser();
        }
        ExceptionHandling().handleApiError(response, newUrl);
        currentTaskDetail.value = null;
      }
    } catch (e) {
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log('TaskRequestDetail Error: ${e.toString()}');
      currentTaskDetail.value = null;

      // Mock data for development
      print('🟡 TaskRequestController: Loading simple fallback data...');
      currentTaskDetail.value = {
        'task_schedule_id': taskScheduleId,
        'task_id': 'demo-task',
        'task_type': 'regular',
        'task_date': '2026-02-13',
        'task': {
          'task_name': 'Demo Task',
          'task_description': 'Demo task for testing'
        }
      };
    } finally {
      isLoading.value = false;
    }
  }

  /// Create review comment for validation items
  Future<bool> createReviewComment({
    required String taskScheduleId,
    required String taskId,
    required String commentTitle,
    required List<Map<String, dynamic>> validationData,
    required String parentCommentId,
  }) async {
    try {
      print('');
      print('████████████████████████████████████████████');
      print('█ CALLING createReviewComment');
      print('█ Task Schedule ID: $taskScheduleId');
      print('█ Task ID: $taskId');

      var url = EndPoints.commentCreate;
      var newUrl = url;

      final requestBody = {
        "uuid": const Uuid().v1(),
        'user_id': Globals.userId,
        'task_id': taskId,
        'task_schedule_id': taskScheduleId,
        'user_type': 'admin',
        'comment_title': commentTitle,
        'comment_description': jsonEncode(validationData),
        'is_validation': true,
        'parent_id': parentCommentId,
        'dateTime': DateTime.now().millisecondsSinceEpoch,
      };

      print('█ API URL: $newUrl');
      print('█ Headers: ${Globals.headers}');
      print('█ Request Body: $requestBody');
      print('████████████████████████████████████████████');

      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson, body: jsonEncode([requestBody]));

      print('█ Response Status: ${response.statusCode}');
      print('█ Response Body: ${response.body}');
      print('████████████████████████████████████████████');

      if (response.statusCode == 200) {
        print(response.body);
        return true;
      } else {
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in createReviewComment ====== ');
          Validator.logoutUser();
        }
        ExceptionHandling().handleApiError(response, newUrl);
        return false;
      }
    } catch (e) {
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log('CreateReviewComment Error: ${e.toString()}');
      print('█ Response Status:${e.toString()}');
      return false;
    }
  }

  /// Update task status after review
  Future<bool> updateTaskStatus({
    required String taskScheduleId,
    required String taskId,
    required String userId,
    required String status,
    required String subStatus,
  }) async {
    try {
      print('');
      print('████████████████████████████████████████████');
      print('█ CALLING updateTaskStatus');
      print('█ Task Schedule ID: $taskScheduleId');
      print('█ Task ID: $taskId');
      print('█ User ID (task_assign.user_id): $userId');
      print('█ Status: $status');
      print('█ Sub Status: $subStatus');

      var url = "${EndPoints.baseUrl}task/task-status-change";
      var newUrl = url;

      final requestBody = {
        'task_id': taskId,
        'task_schedule_id': taskScheduleId,
        'user_id': userId,
        'status': status,
        'approve_status': subStatus,
      };

      print('█ API URL: $newUrl');
      print('█ Headers: ${Globals.headersJson}');
      print('█ Request Body: $requestBody');
      print('████████████████████████████████████████████');

      var response = await http.post(
        Uri.parse(newUrl),
        headers: Globals.headersJson,
        body: json.encode(requestBody),
      );

      print('█ Response Status: ${response.statusCode}');
      print('█ Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        bool success = responseData['success'] == true;
        print(success
            ? '🟢 Task status updated successfully'
            : '🔴 Failed to update task status');
        return success;
      } else {
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in updateTaskStatus ====== ');
          Validator.logoutUser();
        }
        ExceptionHandling().handleApiError(response, newUrl);
        return false;
      }
    } catch (e) {
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log('UpdateTaskStatus Error: ${e.toString()}');
      return false;
    }
  }

  // Helper methods

  String _generateUUID() {
    // Simple UUID generation - replace with proper UUID package if available
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (DateTime.now().microsecond * 1000).toString();
  }

  @override
  void onClose() {
    // Clean up resources
    super.onClose();
  }
}
