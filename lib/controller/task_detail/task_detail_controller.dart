import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:bkd_flutter/model/response/login/user_list_model.dart';
import 'package:bkd_flutter/model/response/task_detail/comment_update_model.dart';
import 'package:bkd_flutter/model/response/task_detail/task_model.dart';
import 'package:bkd_flutter/model/response/task_detail/workflow_task_detail_model.dart';
import 'package:bkd_flutter/model/response/user/business_user_category_model.dart';
import 'package:bkd_flutter/model/response/user/dynamic_user_list_model.dart';
import 'package:bkd_flutter/routes/app_routes.dart';
import 'package:bkd_flutter/service/endpoints.dart';
import 'package:bkd_flutter/utils/commonfunction.dart';
import 'package:bkd_flutter/utils/enums.dart';
import 'package:bkd_flutter/utils/exception.dart';
import 'package:bkd_flutter/utils/global.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/validator.dart';
import 'package:bkd_flutter/view/widget/custom_toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../model/response/task_detail/task_detail_model.dart';
import '../../utils/colors.dart';

class TaskDetailController extends GetxController {
  RxList<File> imageFileList = <File>[].obs;
  Rxn<TaskListModel> taskListResponse = Rxn();
  Rxn<TaskListModel> newTaskListResponse = Rxn();
  RxString taskDetailStatus = ''.obs;
  RxBool reAssignToTask = false.obs;

  var taskDetailResponse = TaskDetailModel().obs;
  int page = 1;
  int pageSize = 200;
  bool loadTaskList = true;

  String get taskScheduleId => _taskScheduleId;
  String _taskScheduleId = '';

  bool loadAssignRemoveApi = false;

  RxBool loadComment = false.obs;
  int removeIndex = -1;
  var userList = UserListModel().obs;
  var totalNewTask = 0.obs;
  var commentUpdateResponse = CommentUpdateModel();

  // Task assignees list (loaded in background)
  RxList<Map<String, dynamic>> taskAssigneesList = <Map<String, dynamic>>[].obs;
  RxBool isLoadingAssignees = false.obs;

  // Workflow task details
  Rxn<WorkflowTaskDetailModel> workflowTaskDetail = Rxn();
  RxBool isLoadingWorkflow = false.obs;

  // Dynamic user category and list
  Rxn<BusinessUserCategoryModel> businessUserCategoryList = Rxn();
  RxMap<String, DynamicUserListModel> dynamicUserListByCategory =
      <String, DynamicUserListModel>{}.obs;
  RxInt selectedCategoryIndex = 0.obs;
  RxBool loadingCategories = false.obs;
  RxBool loadingUsers = false.obs;

  DateTime? selectedDate;
  String? selectedDateString;

  // Store last used filter parameters
  String? lastAlfabetical;
  String? lastTime = "new";
  String? lastCreatedBy;

  // Created by me filter
  RxBool isCreatedByMe = false.obs;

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

    selectedDateString = DateFormat('yyyy-MM-dd').format(selectedDate!);
    update();

    update();
  }

  Future<void> emptyImageList() async {
    imageFileList = <File>[].obs;
    update();
  }

  Future<void> selectImages() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      List<File> files = result.paths.map((path) => File(path!)).toList();
      if (files.isNotEmpty) {
        imageFileList.addAll(files);
      }
    } else {}
    update();
  }

  Future<void> pickCamera() async {
    final ImagePicker imagePicker = ImagePicker();
    final XFile? selectedImages =
        (await imagePicker.pickImage(source: ImageSource.camera));
    if (selectedImages != null) {
      imageFileList.add(File(selectedImages.path));
    } else {}
    update();
  }

  setTaskDetails(String? newData) {
    _taskScheduleId = newData!;
    update();
  }

  List<TasksItem> filterFutureEvents(List<TasksItem> events) {
    DateTime now = DateTime.now(); // Current date & time
    DateTime today =
        DateTime(now.year, now.month, now.day); // Today's date at 00:00:00

    return events.where((event) {
      List<String> timeParts =
          event.task!.fromTime!.split(':'); // Split HH:mm:ss
      DateTime fromTime = DateTime(
        now.year, now.month, now.day, // Keep today's date
        int.parse(timeParts[0]), // Hours
        int.parse(timeParts[1]), // Minutes
        int.parse(timeParts[2]), // Seconds
      );

      return fromTime.isAfter(now); // Compare time
    }).toList();
  }

  Future<void> getNewTaskData(String status) async {
    try {
      print('');
      print('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓');
      print('▓ CALLING getNewTaskData');
      print('▓ Status: $status');
      print('▓ Page: $page');
      newTaskListResponse = Rxn();
      update();
      loadTaskList = true;
      var statusType = "";
      if (status == HomeOptions.OVERDUE.name ||
          status == HomeOptions.DELAYED.name) {
        statusType = "&sub_status=${status}";
      } else {
        statusType = "&status=${status}";
      }
      var url =
          "${EndPoints.taskList}?page=$page&pageSize=$pageSize$statusType";
      var newUrl = addStoreIdWithApi(url, isAmpersand: true);
      print('▓ API URL: $newUrl');
      print('▓ Headers: ${Globals.headers}');
      print('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓');
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print('▓ Response Status: ${response.statusCode}');
      print('▓ Response Body Length: ${response.body.length}');
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (page == 1) {
          newTaskListResponse.value = TaskListModel.fromJson(data);
        } else {
          var tempLog = TaskListModel.fromJson(data);
          newTaskListResponse.value!.data!.irregularTasksList = [
            ...?newTaskListResponse.value!.data!.irregularTasksList,
            ...?tempLog.data!.irregularTasksList
          ];
          newTaskListResponse.value!.data!.regularTasksList = [
            ...?newTaskListResponse.value!.data!.regularTasksList,
            ...?tempLog.data!.regularTasksList
          ];
        }

        if (newTaskListResponse.value!.data!.totalIrregularTasks != null ||
            newTaskListResponse.value!.data!.totalRegularTasks != null) {
          totalNewTask.value =
              newTaskListResponse.value!.data!.totalIrregularTasks! +
                  newTaskListResponse.value!.data!.totalRegularTasks!;
        }
      } else {
        // TODO: Uncomment when authentication is ready
        // if (response.statusCode == 401 || response.statusCode == 403) {
        //   Validator.logoutUser();
        // }
        if (response.statusCode == 401 || response.statusCode == 403) {
          Validator.logoutUser();
          print('====== 401/403 ERROR in getNewTaskData ====== ');
          print('API: $newUrl');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headers}');
          Validator.logoutUser();
        }
        ExceptionHandling().handleApiError(response, newUrl);
      }
      loadTaskList = false;
    } catch (e) {
      loadTaskList = false;
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  RxInt regularTaskLength = 0.obs;
  RxInt irRegularTaskLength = 0.obs;

  // Custom status order map
  Map<String, int> statusOrder = {
    'ONGOING': 1,
    'NOT_STARTED': 2,
    'COMPLETED': 3,
    'CLOSED': 4,
  };

  List<TasksItem> filterUpcomingTasks(List<TasksItem>? tasks) {
    DateTime now = DateTime.now();

    if (Globals.date.isNotEmpty &&
        Globals.date != DateFormat('yyyy-MM-dd').format(DateTime.now())) {
      return tasks!;
    }

    var taskist = tasks?.where((task) {
          if (task.task!.fromTime == null) {
            return true;
          }
          List<String> timeParts =
              task.task!.fromTime!.split(':'); // Split HH:mm:ss
          DateTime fromTime = DateTime(
            now.year, now.month, now.day, // Keep today's date
            int.parse(timeParts[0]), // Hours
            int.parse(timeParts[1]), // Minu
            int.parse(timeParts[2]), // Seconds
          );

          return fromTime.isBefore(now) || fromTime.isAtSameMomentAs(now);
        }).toList() ??
        [];

    // taskist.sort((a, b) => (statusOrder[Validator()
    //             .checkTaskDetailStatus(a.task_assign, a.taskAssignUser!)] ??
    //         5)
    //     .compareTo(statusOrder[Validator()
    //             .checkTaskDetailStatus(b.task_assign, b.taskAssignUser!)] ??
    //         5));

    // taskist.sort((a, b) => (statusOrder[Validator()
    //             .checkTaskDetailSubStatus(a.task_assign, a.taskAssignUser!)] ??
    //         5)
    //     .compareTo(statusOrder[Validator()
    //             .checkTaskDetailSubStatus(b.task_assign, b.taskAssignUser!)] ??
    //         5));
    return taskist;
  }

  Future<void> getTaskData({
    String? alfabetical,
    String? time = "new",
    String? createdBy,
    bool isRefresh = false,
  }) async {
    try {
      // Store filter parameters for later use
      lastAlfabetical = alfabetical;
      lastTime = time;
      lastCreatedBy = createdBy;

      print('');
      print('░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░');
      print('░ CALLING getTaskData');
      print('░ Alfabetical: $alfabetical');
      print('░ Time: $time');
      print('░ Created By: $createdBy');
      print('░ Page: $page');
      print('░ Selected Date: $selectedDateString');
      if (isRefresh) {
        taskListResponse = Rxn();
        update();
      }
      loadTaskList = true;
      var url =
          "${EndPoints.taskList}?page=$page&pageSize=${pageSize}${alfabetical != null ? '&alfa=${alfabetical}' : ""}${time != "" ? '&time=${time}' : ""}${createdBy != null ? '&createdBy=${createdBy}' : ""}";
      var newUrl =
          addStoreIdWithApi(url, isAmpersand: true, date: selectedDateString);
      print('░ API URL: $newUrl');
      print('░ Headers: ${Globals.headers}');
      print('░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░');
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print('░ Response Status: ${response.statusCode}');
      print('░ Response Body Length: ${response.body.length}');
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (page == 1) {
          taskListResponse.value = TaskListModel.fromJson(data);
        } else {
          var tempLog = TaskListModel.fromJson(data);
          taskListResponse.value!.data!.irregularTasksList = [
            ...?taskListResponse.value!.data!.irregularTasksList,
            ...?tempLog.data!.irregularTasksList
          ];
          taskListResponse.value!.data!.regularTasksList = [
            ...?taskListResponse.value!.data!.regularTasksList,
            ...?tempLog.data!.regularTasksList
          ];
        }
        print(
            'regular task -------------- ${taskListResponse.value!.data!.regularTasksList?.length}');
        // print(taskListResponse.value!.data!.irregularTasksList![0].task_assign!
        //     .toJson());
        print(
            'irregular task -------------- ${taskListResponse.value!.data!.irregularTasksList?.length}');
        update();
      } else {
        // TODO: Uncomment when authentication is ready
        // if (response.statusCode == 401 || response.statusCode == 403) {
        //   Validator.logoutUser();
        // }
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in getTaskData ====== ');
          print('API: $newUrl');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headers}');
        }
        ExceptionHandling().handleApiError(response, newUrl);
      }
      loadTaskList = false;
    } catch (e) {
      loadTaskList = false;
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  bool isStrictlyPastDate(String dateString, {String format = 'yyyy-MM-dd'}) {
    try {
      // Parse the input date string
      DateTime inputDate = DateTime.parse(dateString);
      DateTime currentDate = DateTime.now();

      // Remove time part for accurate date comparison
      DateTime inputDateOnly =
          DateTime(inputDate.year, inputDate.month, inputDate.day);
      DateTime currentDateOnly =
          DateTime(currentDate.year, currentDate.month, currentDate.day);
      // Check if input date is strictly before the current date
      return inputDateOnly != currentDateOnly;
    } catch (e) {
      print('Invalid date format: $e');
      return false;
    }
  }

  Future<void> getTaskDetailsDataSetnew(String taskId,
      {bool? isBlack = false}) async {
    print('');
    print('█████████████████████████████████████████████████');
    print('█ CALLING getTaskDetailsData');
    print('█ Task ID: $taskId');
    print('█ isBlack: $isBlack');
    print('█████████████████████████████████████████████████');

    // taskDetailResponse = TaskDetailModel().obs;
    // update();
    // try {
    var newUrl = addStoreIdWithApi(EndPoints.taskDetail + taskId);
    if (isCreatedByMe.value) {
      newUrl = newUrl + "&createdBy=${Globals.userId}";
    }
    print('█ API URL: $newUrl');
    print('█ Headers: ${Globals.headers}');
    print('█████████████████████████████████████████████████');

    var response = await http.get(Uri.parse(newUrl), headers: Globals.headers);
    print("█ Response Status: ${response.statusCode}");
    print("█ Response Body Length: ${response.body.length}");
    print(response.body);

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['data'] == null) {
        await CustomToast.instance.showMsg(MyStrings.taskNotFound);
        return;
      }
      taskDetailResponse.value = TaskDetailModel.fromJson(data);
      taskDetailStatus.value = Validator().checkTaskDetailStatus(
          taskDetailResponse.value.data!.task_assign!,
          taskDetailResponse.value.data!.taskAssignUser!);
      isStrictlyPastDate(taskDetailResponse.value.data?.taskDate ?? "");

      // Load assignees in background (no loader, silent call)
      getTaskAssignees(
          taskDetailResponse.value.data!.task_schedule_id.toString());

      if (taskDetailStatus.value.isNotEmpty) {
        if (Globals.userType == UserType.manager.name &&
            taskDetailStatus.value == TaskStatus.COMPLETED.name &&
            Validator().calculateGlobalDate(
                    taskDetailResponse.value.data!.task!.endDate!) >=
                0) {
          reAssignToTask = true.obs;
        } else {
          reAssignToTask = false.obs;
        }
        if (!isStrictlyPastDate(
            taskDetailResponse.value.data!.taskDate ?? "")) {
          if (taskDetailStatus.value == TaskStatus.NOT_STARTED.name ||
              taskDetailStatus.value == TaskStatus.PENDING.name) {
            statusUpdate(
                int.parse(
                  taskDetailResponse.value.data!.task_id!,
                ),
                taskDetailResponse.value.data!.task_schedule_id!,
                status: TaskStatus.ONGOING.name.toString());
          }
        }
      }
      update();
      return;
    } else {
      ExceptionHandling().handleApiError(response, newUrl);
    }
    // } catch (e) {
    //   CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
    //   log(e.toString());
    //   rethrow;
    // }
  }

  Future<void> getTaskDetailsData(String taskId,
      {bool? isBlack = false}) async {
    print('');
    print('█████████████████████████████████████████████████');
    print('█ CALLING getTaskDetailsData');
    print('█ Task ID: $taskId');
    print('█ isBlack: $isBlack');
    print('█████████████████████████████████████████████████');

    taskDetailResponse = TaskDetailModel().obs;
    update();
    try {
      var newUrl = addStoreIdWithApi(EndPoints.taskDetail + taskId);
      print('█ API URL: $newUrl');
      print('█ Headers: ${Globals.headers}');
      print('█████████████████████████████████████████████████');
      if (isCreatedByMe.value) {
        newUrl = newUrl + "&createdBy=${Globals.userId}";
      }
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print("█ Response Status: ${response.statusCode}");
      print("█ Response Body Length: ${response.body.length}");
      print(response.body);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['data'] == null) {
          await CustomToast.instance.showMsg(MyStrings.taskNotFound);
          return;
        }
        taskDetailResponse.value = TaskDetailModel.fromJson(data);
        taskDetailStatus.value = Validator().checkTaskDetailStatus(
            taskDetailResponse.value.data!.task_assign!,
            taskDetailResponse.value.data!.taskAssignUser!);
        isStrictlyPastDate(taskDetailResponse.value.data?.taskDate ?? "");

        // Load assignees in background (no loader, silent call)
        getTaskAssignees(
            taskDetailResponse.value.data!.task_schedule_id.toString());

        if (taskDetailStatus.value.isNotEmpty) {
          if (taskDetailStatus.value == TaskStatus.COMPLETED.name &&
              Validator().calculateGlobalDate(
                      taskDetailResponse.value.data!.task!.endDate!) >=
                  0) {
            reAssignToTask = true.obs;
          } else {
            reAssignToTask = false.obs;
          }
          if (!isStrictlyPastDate(
              taskDetailResponse.value.data!.taskDate ?? "")) {
            if (taskDetailStatus.value == TaskStatus.NOT_STARTED.name ||
                taskDetailStatus.value == TaskStatus.PENDING.name) {
              statusUpdate(
                  int.parse(
                    taskDetailResponse.value.data!.task_id!,
                  ),
                  taskDetailResponse.value.data!.task_schedule_id!,
                  status: TaskStatus.ONGOING.name.toString());
            }
          }
        }
        update();
        return;
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  RxBool isLoadingNotificationApi = false.obs;

  Future<void> getTaskAssignees(String taskScheduleId) async {
    try {
      // Check if it's a workflow task
      if (taskDetailResponse.value.data?.task?.taskAssigneeType == "workflow") {
        print('█ This is a workflow task - calling workflow API instead');
        await getWorkflowTaskDetails(
            int.parse(taskDetailResponse.value.data!.task_id!));
      } else {
        // Silent background call - no loader
        isLoadingAssignees.value = true;

        var newUrl =
            addStoreIdWithApi(EndPoints.taskAssignees + taskScheduleId);

        print('█ Background API: Fetching assignees');
        print('█ URL: $newUrl');

        var response =
            await http.get(Uri.parse(newUrl), headers: Globals.headers);

        print('█ Assignees Response Status: ${response.statusCode}');
        print('█ Assignees Response Body: ${response.body}');

        if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          if (data['data'] != null && data['data']['assignees'] != null) {
            taskAssigneesList.value =
                List<Map<String, dynamic>>.from(data['data']['assignees']);
            print('█ Assignees loaded: ${taskAssigneesList.length} users');
          }
        } else {
          // Silent failure - don't show error to user
          print('█ Failed to load assignees: ${response.statusCode}');
          print('█ Error Response: ${response.body}');
        }

        isLoadingAssignees.value = false;
      }
    } catch (e) {
      // Silent failure - don't show error to user
      isLoadingAssignees.value = false;
      print('█ Error loading assignees: $e');
    }
  }

  Future<void> getWorkflowTaskDetails(int taskId) async {
    try {
      isLoadingWorkflow.value = true;

      var newUrl = addStoreIdWithApi(EndPoints.workflowTaskDetails);

      print('█ Background API: Fetching workflow task details');
      print('█ URL: $newUrl');

      var body = jsonEncode({"task_id": taskId});

      print('█ Request Body: $body');

      var response = await http.post(
        Uri.parse(newUrl),
        headers: {
          ...Globals.headers,
          "x-getway-pass": "12345678",
          "Content-Type": "application/json"
        },
        body: body,
      );
      print('█ Workflow Response Status: ${response}');
      print('█ Workflow Response Status: ${response.statusCode}');
      print('█ Workflow Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          workflowTaskDetail.value = WorkflowTaskDetailModel.fromJson(data);
          print(
              '█ Workflow loaded: ${workflowTaskDetail.value!.data!.workflowSteps!.length} steps');
        }
      } else {
        // Silent failure - don't show error to user
        print('█ Failed to load workflow: ${response.statusCode}');
        print('█ Error Response: ${response.body}');
      }

      isLoadingWorkflow.value = false;
    } catch (e) {
      // Silent failure - don't show error to user
      isLoadingWorkflow.value = false;
      print('█ Error loading workflow: $e');
    }
  }

  Future<void> getTaskDetailForNotification(String taskId) async {
    isLoadingNotificationApi.value = true;
    try {
      var newUrl = addStoreIdWithApi(EndPoints.taskDetail + taskId);
      if (isCreatedByMe.value) {
        newUrl = newUrl + "&createdBy=${Globals.userId}";
      }
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print(newUrl);
      if (response.statusCode == 200) {
        isLoadingNotificationApi.value = false;
        var data = jsonDecode(response.body);
        if (data['data'] == null) {
          await CustomToast.instance.showMsg(MyStrings.taskNotFound);
          return;
        }
        var tempTaskDetail = TaskDetailModel.fromJson(data);
        print("reguiuler_task ${tempTaskDetail.data?.task_type} ${data}");
        Get.toNamed(AppRoutes.taskDetailScreen, arguments: {
          "task_id": tempTaskDetail.data?.id.toString(),
          "is_irregular":
              tempTaskDetail.data?.task_type == "regular" ? false : true,
          "task_schedule_id": tempTaskDetail.data?.task_schedule_id.toString(),
          "task_type": tempTaskDetail.data?.task_type.toString(),
        });

        update();
      } else {
        isLoadingNotificationApi.value = false;
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      isLoadingNotificationApi.value = false;
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  setRemovedIndex(int newIndex) {
    removeIndex = newIndex;
    update();
  }

  Future<void> taskRemoveAssignedUser(
      int user_id, String userName, int index) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskAssignUserRemove);
    loadAssignRemoveApi = true;
    Map body = {
      "task_id": taskDetailResponse.value.data!.task_id,
      "assign_user_id": user_id,
      "task_schedule_id": taskDetailResponse.value.data!.task_schedule_id
    };

    try {
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson, body: json.encode(body));
      var data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        loadAssignRemoveApi = false;

        // Find and mark the user as removed in taskAssignUser by user_id instead of index
        if (taskDetailResponse.value.data!.taskAssignUser != null) {
          for (var assignedUser
              in taskDetailResponse.value.data!.taskAssignUser!) {
            if (assignedUser.userId == user_id) {
              assignedUser.isRemove = true;
              break;
            }
          }
        }

        await getTaskDetailsDataSetnew(
            taskDetailResponse.value.data!.task_schedule_id.toString(),
            isBlack: true);
        update();
        CustomToast.instance
            .showMsg("${userName} Removed From Task", isSuccess: true);
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
      loadAssignRemoveApi = false;
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> taskLocationCreate(
      String taskId, String lat, String long) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskLocationCreate);
    try {
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson,
          body: json.encode({
            "task_id": taskId,
            "address": "test",
            "latitude": lat,
            "longitude": long,
            "task_schedule_id": taskDetailResponse.value.data!.task_schedule_id
          }));

      if (response.statusCode == 200) {
        Get.back();
        CustomToast.instance.showMsg("Location add successfully");
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> taskLocationUpdate(
      String taskId, String lat, String long) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskLocationUpdate + taskId);
    try {
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson,
          body: json.encode({
            "task_id": taskId,
            "address": "test",
            "latitude": lat,
            "longitude": long,
            "task_schedule_id": taskDetailResponse.value.data!.task_schedule_id
          }));
      if (response.statusCode == 200) {
        CustomToast.instance.showMsg(MyStrings.locationUpdatedSuccessfully);
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> getUserList() async {
    var newUrl = addStoreIdWithApi(
        "${EndPoints.userListWithTaskId}${taskDetailResponse.value.data?.task_schedule_id}",
        isAmpersand: true);
    try {
      var response = await http.get(
        Uri.parse(newUrl),
        headers: Globals.headers,
      );
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        userList.value = UserListModel.fromJson(data);
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  // Fetch business user categories (tabs)
  Future<void> getBusinessUserCategories() async {
    var newUrl = EndPoints.businessUserCategoryList;
    try {
      loadingCategories.value = true;
      var response = await http.get(
        Uri.parse(newUrl),
        headers: {
          "x-getway-pass": "12345678",
          "requesttoken": "12345678",
          ...Globals.headers
        },
      );
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        businessUserCategoryList.value =
            BusinessUserCategoryModel.fromJson(data);

        // Fetch users for the first category
        if (businessUserCategoryList.value?.data?.data != null &&
            businessUserCategoryList.value!.data!.data!.isNotEmpty) {
          await getDynamicUserList(
              businessUserCategoryList.value!.data!.data![0].id ?? "");
        }
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    } finally {
      loadingCategories.value = false;
    }
  }

  // Fetch users by category type
  Future<void> getDynamicUserList(String userTypeId,
      {int page = 1, int pageSize = 100, String search = ""}) async {
    var newUrl =
        "${EndPoints.dynamicUserList}?userType=$userTypeId&page=$page&pageSize=$pageSize&search=$search";
    try {
      loadingUsers.value = true;
      var response = await http.get(
        Uri.parse(newUrl),
        headers: {
          "x-getway-pass": "12345678",
          "requesttoken": "12345678",
          ...Globals.headers
        },
      );
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        var userListModel = DynamicUserListModel.fromJson(data);

        // Filter out the currently logged-in user
        userListModel.data?.data
            ?.removeWhere((user) => user.username == Globals.userName);

        // Mark users as assigned if they are already in the task
        if (taskDetailResponse.value.data?.taskAssignUser != null) {
          for (var user in userListModel.data?.data ?? []) {
            user.assigned = taskDetailResponse.value.data!.taskAssignUser!.any(
                (assignedUser) =>
                    assignedUser.userId.toString() == user.userId);
          }
        }

        dynamicUserListByCategory[userTypeId] = userListModel;
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    } finally {
      loadingUsers.value = false;
    }
  }

  // Assign user from dynamic list
  Future<void> assignDynamicUser(
      int taskId, String userId, String userTypeId, String userName) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskAssignUser);
    try {
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson,
          body: json.encode({
            "task_id": taskId,
            "status": TaskStatus.ONGOING.name,
            "user_type": userTypeId,
            "assign_user_id": int.parse(userId),
            "task_schedule_id": taskScheduleId
          }));

      if (response.statusCode == 200) {
        CustomToast.instance
            .showMsg("Task assigned to $userName", isSuccess: true);

        // Update the assigned status in the list
        var userList = dynamicUserListByCategory[userTypeId];
        if (userList != null && userList.data?.data != null) {
          for (var user in userList.data!.data!) {
            if (user.userId == userId) {
              user.assigned = true;
              break;
            }
          }
        }

        // Refresh task details
        getTaskDetailsDataSetnew(
            taskDetailResponse.value.data!.task_schedule_id.toString(),
            isBlack: true);

        // Refresh the dynamic list
        dynamicUserListByCategory.refresh();
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> assignUser(int taskId, int userId, String userType,
      taskScheduleId, String? userName, int index) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskAssignUser);
    print(newUrl);
    try {
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson,
          body: json.encode({
            "task_id": taskId,
            "status": TaskStatus.ONGOING.name,
            "user_type": userType.toLowerCase(),
            "assign_user_id": userId,
            "task_schedule_id": taskScheduleId
          }));

      print({
        "task_id": taskId,
        "status": TaskStatus.ONGOING.name,
        "user_type": userType.toLowerCase(),
        "assign_user_id": userId,
        "task_schedule_id": taskScheduleId
      });
      print(response.body);
      if (response.statusCode == 200) {
        CustomToast.instance
            .showMsg("Task assigned to ${userName}", isSuccess: true);
        if (userType == UserType.supervisor.name.toString().capitalize!) {
          userList.value.data!.supervisorList![index].assigned = true;
        } else {
          userList.value.data!.workerLIst![index].assigned = true;
        }
        getTaskDetailsDataSetnew(
            taskDetailResponse.value.data!.task_schedule_id.toString(),
            isBlack: true);
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> statusUpdate(int taskId, taskScheduleId,
      {String? status, bool? isModify = false}) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskStatusChange);
    try {
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson,
          body: json.encode({
            "task_id": taskId,
            "status": status,
            "task_schedule_id": taskScheduleId,
            if (isModify!) "modified": true,
          }));
      print(newUrl);
      print(response.body);
      if (response.statusCode == 200) {
        if (status == TaskStatus.COMPLETED.name.toString()) {
          CustomToast.instance
              .showMsg(MyStrings.taskCompleted, isSuccess: true);
        }
        getTaskDetailsDataSetnew(
            taskDetailResponse.value.data!.task_schedule_id.toString(),
            isBlack: true);
      } else {
        // ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> commentCreate(List<File> fileList, String comment,
      descriptionController, String taskId, scheduleId) async {
    var newUrl = addStoreIdWithApi(EndPoints.commentCreate);
    loadComment.value = true;
    update();
    try {
      var commentAttach = null;

      // Use new file upload API to get S3 keys only if there are files
      if (fileList.isNotEmpty) {
        print('=========== Starting file upload ===========');
        List<dynamic> uploadedFiles = await doFetchUploadAppCommentFiles(
            fileList, taskId, scheduleId, Globals.userId);

        print('Upload result: $uploadedFiles');

        // Extract keys from response and join with commas
        if (uploadedFiles.isNotEmpty) {
          List<String> keys = [];
          for (int i = 0; i < uploadedFiles.length; i++) {
            if (uploadedFiles[i]["key"] != null) {
              keys.add(uploadedFiles[i]["key"]);
            }
          }
          if (keys.isNotEmpty) {
            commentAttach = keys.join(",");
            print('Comment attachment keys: $commentAttach');
          }
        }
      }

      var response = await http.post(
        Uri.parse(newUrl),
        headers: Globals.headersJson,
        body: json.encode(
          [
            {
              "uuid": const Uuid().v1(),
              "user_id": Globals.userId,
              "task_id": taskId,
              "task_schedule_id": scheduleId,
              "user_type": Globals.userType,
              "comment_title": "Title",
              "comment_description": descriptionController,
              "comment_attachment": commentAttach,
              "dateTime": DateTime.now().toString()
            }
          ],
        ),
      );

      if (response.statusCode == 200) {
        loadComment.value = false;
        update();
        Get.back();
        CustomToast.instance
            .showMsg("Comment Add Successfully", isSuccess: true);
        getTaskDetailsDataSetnew(
            taskDetailResponse.value.data!.task_schedule_id.toString(),
            isBlack: true);
      } else {
        loadComment.value = false;
        update();
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      loadComment.value = false;
      update();
      print('ERROR in commentCreate: $e');
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
  }

  // New file upload function for app comments using S3 with custom keys
  Future<List<dynamic>> doFetchUploadAppCommentFiles(List<File> fileList,
      String taskId, String scheduleId, String userId) async {
    var newUrl = addStoreIdWithApi(EndPoints.uploadAppCommentFiles);
    List<dynamic> list = [];
    try {
      var headers = Globals.headers;
      var request = http.MultipartRequest('POST', Uri.parse(newUrl));

      print('========== doFetchUploadAppCommentFiles ==========');
      print('API URL: $newUrl');
      print('Number of files: ${fileList.length}');

      // Add files with custom S3 keys
      for (int i = 0; i < fileList.length; i++) {
        String fileName = fileList[i].path.split('/').last;
        String fileExtension = fileName.split('.').last;
        String timestamp = DateTime.now().millisecondsSinceEpoch.toString();

        // Add file
        request.files
            .add(await http.MultipartFile.fromPath('files', fileList[i].path));
        // Add custom key for S3 path with format: comments/task/{taskid}_{scheduleid}_{userid}_{timestamp}.{ext}
        request.fields['key_$i'] =
            'comments/task/${taskId}_${scheduleId}_${userId}_$timestamp.$fileExtension';
        print('File $i: $fileName');
        print(
            'Key $i: comments/task/${taskId}_${scheduleId}_${userId}_$timestamp.$fileExtension');
      }

      print('Request Fields: ${request.fields}');
      print('Request Files Count: ${request.files.length}');
      print('Request Headers: $headers');

      request.headers.addAll(headers);

      http.StreamedResponse streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('===================================================');

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        print('Parsed Response Data: $responseData');
        if (responseData["data"] != null) {
          list = responseData["data"];
          print('Extracted list: $list');
        }
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      print('ERROR in doFetchUploadAppCommentFiles: $e');
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
    return list;
  }

  Future<List<dynamic>> uploadImage(
      List<File> fileList, String? taskId, String? taskScheduleId) async {
    var newUrl = addStoreIdWithApi(EndPoints.fileUpload);
    List<dynamic> list = [];
    try {
      var headers = Globals.headers;
      var request = http.MultipartRequest('POST', Uri.parse(newUrl));
      var mainbody = jsonEncode({
        "feature": "TASK",
        "uniqueID": "${taskScheduleId}",
        "task_id": "${taskId}",
        "fileType": "TASK_COMMENT_IMAGE"
      });

      request.fields.addAll({'metaData': mainbody});
      for (int i = 0; i < fileList.length; i++) {
        request.files
            .add(await http.MultipartFile.fromPath('files', fileList[i].path));
      }
      request.headers.addAll(headers);

      http.StreamedResponse streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      print('uploadImage------------------');
      print(newUrl);
      print(response.body);
      if (response.statusCode == 200) {
        list = json.decode(response.body)["data"];
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
    return list;
  }
}
