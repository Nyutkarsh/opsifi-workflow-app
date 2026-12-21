import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:opsifi_flutter/model/response/login/user_list_model.dart';
import 'package:opsifi_flutter/model/response/task_detail/comment_update_model.dart';
import 'package:opsifi_flutter/model/response/task_detail/task_model.dart';
import 'package:opsifi_flutter/model/response/task_detail/workflow_task_detail_model.dart';
import 'package:opsifi_flutter/model/response/user/business_user_category_model.dart';
import 'package:opsifi_flutter/model/response/user/dynamic_user_list_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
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
  RxBool statusCalled = false.obs;
  int removeIndex = -1;
  bool loadReopenApi = false;
  int reopenIndex = -1;
  var userList = UserListModel().obs;
  var totalNewTask = 0.obs;
  var commentUpdateResponse = CommentUpdateModel();

  // File upload progress tracking
  RxInt uploadingFileIndex = 0.obs;
  RxInt totalFilesToUpload = 0.obs;
  RxString uploadStatusMessage = ''.obs;
  RxBool isUploadingFiles = false.obs;
  RxString currentUploadingFileName = ''.obs;
  RxDouble uploadProgress = 0.0.obs;

  // Task assignees list (loaded in background)
  RxList<Map<String, dynamic>> taskAssigneesList = <Map<String, dynamic>>[].obs;
  RxBool isLoadingAssignees = false.obs;

  // Workflow task details
  Rxn<WorkflowTaskDetailModel> workflowTaskDetail = Rxn();
  RxBool isLoadingWorkflow = false.obs;

  // Review data from task/detailreview API (for submission history)
  Rxn<Map<String, dynamic>> reviewData = Rxn();
  RxBool isLoadingReviewData = false.obs;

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
        // Check total file size limit (75 MB)
        int totalSize = 0;
        for (File file in [...imageFileList, ...files]) {
          totalSize += file.lengthSync();
        }

        const int maxSizeInBytes = 75 * 1024 * 1024; // 75 MB
        if (totalSize > maxSizeInBytes) {
          CustomToast.instance.showMsg(
              'Total file size cannot exceed 75 MB. Current size: ${_formatFileSize(totalSize)}',
              isSuccess: false);
          return;
        }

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
      File newFile = File(selectedImages.path);

      // Check total file size limit (75 MB)
      int totalSize = newFile.lengthSync();
      for (File file in imageFileList) {
        totalSize += file.lengthSync();
      }

      const int maxSizeInBytes = 75 * 1024 * 1024; // 75 MB
      if (totalSize > maxSizeInBytes) {
        CustomToast.instance.showMsg(
            'Total file size cannot exceed 75 MB. Current size: ${_formatFileSize(totalSize)}',
            isSuccess: false);
        return;
      }

      imageFileList.add(newFile);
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

      // Handle REQUESTED_TASK as a special case for review tasks
      if (status == "REQUESTED_TASK") {
        statusType = "&review=true";
      } else if (status == HomeOptions.OVERDUE.name ||
          status == HomeOptions.DELAYED.name) {
        statusType = "&sub_status=${status}";
      } else {
        statusType = "&status=${status}";
      }
      String selectedDate = Globals.date.isNotEmpty
          ? Globals.date
          : DateFormat('yyyy-MM-dd').format(DateTime.now());
      var url =
          "${EndPoints.taskList}?page=$page&pageSize=$pageSize$statusType";
      var newUrl =
          addStoreIdWithApi(url, isAmpersand: true, date: selectedDate);
      print('▓ API URL: $newUrl');
      print('▓ Headers: ${Globals.headers}');
      print('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓');
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print('▓ Response Status: ${response.statusCode}');
      print('▓ Response Body Length: ${response.body}');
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
        print(
            '▓ Response Body Length: irregularTasksList ========== ${newTaskListResponse.value?.data?.irregularTasksList?.length}');
        print(
            '▓ Response Body Length: irregularTasksList ========== ${newTaskListResponse.value?.data?.regularTasksList?.length}');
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
    return tasks!;
    if (Globals.date.isNotEmpty &&
            Globals.date != DateFormat('yyyy-MM-dd').format(DateTime.now()) ||
        true) {
      return tasks!;
    }
    return tasks!;
    var taskist = tasks?.where((task) {
          if (task.task!.fromTime == null) {
            return true;
          }
          if (task.task_type == 'irregular') {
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
      String selectedDate = Globals.date.isNotEmpty
          ? Globals.date
          : DateFormat('yyyy-MM-dd').format(DateTime.now());
      var url =
          "${EndPoints.taskList}?page=$page&pageSize=${pageSize}${alfabetical != null ? '&alfa=${alfabetical}' : ""}${time != "" ? '&time=${time}' : ""}${createdBy != null ? '&createdBy=${createdBy}' : ""}";
      var newUrl =
          addStoreIdWithApi(url, isAmpersand: true, date: selectedDate);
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

      // Load review details if approve_status is not null
      if (taskDetailResponse.value.data?.task_assign?.approve_status != null) {
        print(
            '█ approve_status found: ${taskDetailResponse.value.data?.task_assign?.approve_status}');
        print('█ Fetching detailed review data...');
        fetchReviewData();
      }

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
                taskDetailResponse.value.data!.taskDate ?? "") &&
            !isCreatedByMe.value) {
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

        // Load review details if approve_status is not null
        if (taskDetailResponse.value.data?.task_assign?.approve_status !=
            null) {
          print(
              '█ approve_status found: ${taskDetailResponse.value.data?.task_assign?.approve_status}');
          print('█ Fetching detailed review data...');
          fetchReviewData();
        }

        if (taskDetailStatus.value.isNotEmpty) {
          if (taskDetailStatus.value == TaskStatus.COMPLETED.name &&
              Validator().calculateGlobalDate(
                      taskDetailResponse.value.data!.task!.endDate!) >=
                  0) {
            reAssignToTask = true.obs;
          } else {
            reAssignToTask = false.obs;
          }
          if ((!isStrictlyPastDate(
                      taskDetailResponse.value.data!.taskDate ?? "") ||
                  taskDetailResponse.value.data?.task_type == 'irregular') &&
              !statusCalled.value) {
            if (taskDetailStatus.value == TaskStatus.NOT_STARTED.name ||
                taskDetailStatus.value == TaskStatus.PENDING.name) {
              statusUpdate(
                  int.parse(
                    taskDetailResponse.value.data!.task_id!,
                  ),
                  taskDetailResponse.value.data!.task_schedule_id!,
                  status: TaskStatus.ONGOING.name.toString());
              statusCalled.value = true;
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
            taskAssigneesList.value = List<Map<String, dynamic>>.from(
                data['data']['assignees'].map((assignee) {
              // Handle checklist - convert string to array if needed
              if (assignee['checklist'] != null &&
                  assignee['checklist'] is String) {
                assignee['checklist'] = jsonDecode(assignee['checklist']);
              }
              return assignee;
            }));
            print('█ Assignees loaded: ${taskAssigneesList.length} users');
            update(); // Notify GetBuilder widgets to rebuild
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

  setReopenIndex(int newIndex) {
    reopenIndex = newIndex;
    update();
  }

  Future<void> taskReopen(int user_id, String userName, int index) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskReopen);
    loadReopenApi = true;
    Map body = {
      "task_id": taskDetailResponse.value.data!.task_id,
      "user_id": user_id,
      "task_schedule_id": taskDetailResponse.value.data!.task_schedule_id
    };

    print('========== TASK REOPEN API ==========');
    print('URL: $newUrl');
    print('Body: ${json.encode(body)}');
    print('Headers: ${Globals.headersJson}');
    print('=====================================');

    try {
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson, body: json.encode(body));
      var data = jsonDecode(response.body);

      print('========== TASK REOPEN RESPONSE ==========');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('Response Data: $data');
      print('==========================================');

      if (response.statusCode == 200) {
        loadReopenApi = false;

        print('========== RELOADING TASK DETAILS ==========');
        await getTaskDetailsDataSetnew(
            taskDetailResponse.value.data!.task_schedule_id.toString(),
            isBlack: true);
        print('Task details reloaded successfully');

        // Wait a bit to ensure assignees are loaded
        await Future.delayed(Duration(milliseconds: 500));
        print('Assignees list updated: ${taskAssigneesList.length} users');
        print('============================================');

        update(); // Force UI update
        CustomToast.instance
            .showMsg("Task reopened for ${userName}", isSuccess: true);
      } else {
        loadReopenApi = false;
        print('ERROR: Response status code is not 200');
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      loadReopenApi = false;
      print('========== TASK REOPEN ERROR ==========');
      print('Error: $e');
      print('=======================================');
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  // Workflow reopen - removes subsequent step assignees before reopening
  Future<void> taskWorkflowReopen(
      int stepNumber, int userId, String userName) async {
    print('========== WORKFLOW REOPEN START ==========');
    print('Reopening step: $stepNumber for user: $userName');
    loadReopenApi = true;
    update();

    try {
      // Get all workflow steps
      final workflowSteps = workflowTaskDetail.value?.data?.workflowSteps;
      if (workflowSteps == null) {
        throw Exception('Workflow steps not found');
      }

      // Find subsequent steps that have assignees
      List<AssignedUser> subsequentAssignees = [];
      for (var step in workflowSteps) {
        if (step.stepNumber != null &&
            step.stepNumber! > stepNumber &&
            step.assignedUser?.isAssigned == true &&
            step.assignedUser?.userId != null) {
          subsequentAssignees.add(step.assignedUser!);
        }
      }

      print('Found ${subsequentAssignees.length} subsequent assigned steps');

      // Remove assignees from subsequent steps
      for (var assignee in subsequentAssignees) {
        print(
            'Removing assignee: ${assignee.userName} (Step ${assignee.userId})');
        await _removeWorkflowAssignee(assignee.userId!);
      }

      print('All subsequent assignees removed');

      // Now call the reopen API
      var newUrl = addStoreIdWithApi(EndPoints.taskReopen);
      Map body = {
        "task_id": taskDetailResponse.value.data!.task_id,
        "user_id": userId,
        "task_schedule_id": taskDetailResponse.value.data!.task_schedule_id
      };

      print('Calling reopen API');
      print('URL: $newUrl');
      print('Body: ${json.encode(body)}');

      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson, body: json.encode(body));
      var data = jsonDecode(response.body);

      print('Reopen Response Status: ${response.statusCode}');
      print('Reopen Response Body: ${response.body}');

      if (response.statusCode == 200) {
        loadReopenApi = false;

        // Reload workflow data
        await getWorkflowTaskDetails(
            int.parse(taskDetailResponse.value.data!.task_id!));

        // Also reload task details
        await getTaskDetailsDataSetnew(
            taskDetailResponse.value.data!.task_schedule_id.toString(),
            isBlack: true);

        await Future.delayed(Duration(milliseconds: 500));

        update(); // Force UI update
        CustomToast.instance.showMsg(
            "Step $stepNumber reopened for ${userName}",
            isSuccess: true);
      } else {
        loadReopenApi = false;
        print('ERROR: Reopen failed with status ${response.statusCode}');
        ExceptionHandling().handleApiError(response, newUrl);
      }

      print('========== WORKFLOW REOPEN COMPLETE ==========');
    } catch (e) {
      loadReopenApi = false;
      print('========== WORKFLOW REOPEN ERROR ==========');
      print('Error: $e');
      print('==========================================');
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  // Helper method to remove workflow assignee
  Future<void> _removeWorkflowAssignee(int userId) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskAssignUserRemove);
    Map body = {
      "task_id": taskDetailResponse.value.data!.task_id,
      "assign_user_id": userId,
      "task_schedule_id": taskDetailResponse.value.data!.task_schedule_id
    };

    try {
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson, body: json.encode(body));

      if (response.statusCode == 200) {
        print('Successfully removed assignee: $userId');
      } else {
        print('Failed to remove assignee: $userId');
        print('Response: ${response.body}');
      }
    } catch (e) {
      print('Error removing assignee $userId: $e');
      // Don't throw, continue with other removals
    }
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

  // Update checklist
  Future<void> updateChecklist({
    required String taskId,
    required String taskScheduleId,
    required int userId,
    required List<Map<String, dynamic>> checklist,
  }) async {
    var newUrl = addStoreIdWithApi(EndPoints.taskUpdateChecklist);

    Map body = {
      "task_id": taskId,
      "task_schedule_id": taskScheduleId,
      "user_id": userId,
      "checklist": checklist,
    };

    print('========== UPDATE CHECKLIST API ==========');
    print('URL: $newUrl');
    print('Body: ${json.encode(body)}');
    print('=========================================');

    try {
      var response = await http.post(
        Uri.parse(newUrl),
        headers: Globals.headersJson,
        body: json.encode(body),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          CustomToast.instance
              .showMsg('Checklist updated successfully', isSuccess: true);
          // Refresh task details to get updated data
          await getTaskDetailsDataSetnew(taskScheduleId);
        } else {
          CustomToast.instance.showMsg(
              responseData['message'] ?? MyStrings.somethingWentWrong,
              isSuccess: true);
        }
      } else {
        CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log('Update checklist error: ${e.toString()}');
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

      // Use signed URL approach to upload files
      if (fileList.isNotEmpty) {
        print('=========== Starting file upload with signed URLs ===========');
        List<String> uploadedKeys = await uploadFilesWithSignedUrls(
            fileList, taskId, scheduleId, Globals.userId);

        print('Uploaded keys: $uploadedKeys');

        if (uploadedKeys.isNotEmpty) {
          commentAttach = uploadedKeys.join(",");
          print('Comment attachment keys: $commentAttach');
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

  // New function to upload files using signed URLs
  Future<List<String>> uploadFilesWithSignedUrls(List<File> fileList,
      String taskId, String scheduleId, String userId) async {
    List<String> uploadedKeys = [];

    try {
      // Initialize progress tracking
      isUploadingFiles.value = true;
      totalFilesToUpload.value = fileList.length;
      uploadingFileIndex.value = 0;
      currentUploadingFileName.value = '';
      uploadProgress.value = 0.0;
      uploadStatusMessage.value = 'Preparing upload...';

      // Step 1: Generate signed URLs
      var signedUrlApi =
          addStoreIdWithApi(EndPoints.generateSignedUrlsFromKeys);

      print('========== Generating Signed URLs ==========');
      print('API URL: $signedUrlApi');
      print('Number of files: ${fileList.length}');

      // Prepare request body with keys and content types
      Map<String, String> requestBody = {};
      for (int i = 0; i < fileList.length; i++) {
        String fileName = fileList[i].path.split('/').last;
        String fileExtension = fileName.split('.').last;
        String timestamp = DateTime.now().millisecondsSinceEpoch.toString();

        // Generate key for this file
        String key =
            'comments/task/${taskId}_${scheduleId}_${userId}_$timestamp.$fileExtension';

        // Get content type based on file extension
        String contentType = _getContentType(fileExtension);

        requestBody['key_$i'] = key;
        requestBody['contentType_$i'] = contentType;

        print('File $i: $fileName, ContentType: $contentType, Key: $key');
      }

      print('Request Body: $requestBody');

      uploadStatusMessage.value = 'Preparing...';

      // Call API to get signed URLs
      var response = await http.post(
        Uri.parse(signedUrlApi),
        headers: Globals.headersJson,
        body: json.encode(requestBody),
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);

        // Access files from nested data structure
        if (responseData['data'] != null &&
            responseData['data']['files'] != null) {
          List<dynamic> files = responseData['data']['files'];

          print('Found ${files.length} files to upload');

          // Step 2: Upload each file to its signed URL
          for (var fileData in files) {
            int index = fileData['index'];
            String signedUrl = fileData['signedUrl'];
            String key = fileData['key'];

            // Update progress
            uploadingFileIndex.value = index + 1;
            String fileName = fileList[index].path.split('/').last;
            String displayFileName = _getDisplayFileName(fileList[index].path);
            currentUploadingFileName.value = fileName;
            uploadProgress.value = (index / fileList.length) * 100;

            print('Uploading file $index to signed URL');
            print('Signed URL: $signedUrl');

            // Read file bytes
            File file = fileList[index];
            List<int> fileBytes = await file.readAsBytes();

            // Update with file size info
            String fileSize = _formatFileSize(fileBytes.length);

            // Simple progress message
            int progressPercentage =
                ((index + 1) / fileList.length * 100).round();
            uploadStatusMessage.value =
                'Upload (${index + 1}/${fileList.length}) $progressPercentage%';

            print('File size: ${fileBytes.length} bytes');

            // Upload to signed URL - Use minimal headers, Content-Type is already in the URL signature
            // Explicitly set empty headers to avoid any default headers that might conflict with S3 ACL settings
            var uploadResponse = await http.put(
              Uri.parse(signedUrl),
              headers: {}, // Explicitly empty headers - everything is in the signed URL
              body: fileBytes,
            );

            print(
                'Upload response status for file $index: ${uploadResponse.statusCode}');
            if (uploadResponse.statusCode != 200 &&
                uploadResponse.statusCode != 204) {
              print('Upload failed response body: ${uploadResponse.body}');
            }

            if (uploadResponse.statusCode == 200 ||
                uploadResponse.statusCode == 204) {
              uploadedKeys.add(key);
              print('Successfully uploaded file $index with key: $key');

              // Update progress for successful upload
              int progressPercentage =
                  ((index + 1) / fileList.length * 100).round();
              if (index + 1 == fileList.length) {
                uploadStatusMessage.value = 'Complete 100%';
              } else {
                uploadStatusMessage.value =
                    'Upload (${index + 1}/${fileList.length}) $progressPercentage%';
              }
            } else {
              print(
                  'Failed to upload file $index: ${uploadResponse.statusCode}');
              uploadStatusMessage.value =
                  'Failed (${index + 1}/${fileList.length})';
            }
          }
        }
      } else {
        print('Failed to generate signed URLs: ${response.statusCode}');
        uploadStatusMessage.value = 'Failed. Try again.';
        ExceptionHandling().handleApiError(response, signedUrlApi);
      }
    } catch (e) {
      print('ERROR in uploadFilesWithSignedUrls: $e');
      uploadStatusMessage.value = 'Upload failed. Try again.';
      log(e.toString());
    } finally {
      // Reset progress tracking
      isUploadingFiles.value = false;
      currentUploadingFileName.value = '';
      uploadProgress.value = 0.0;

      if (uploadedKeys.isNotEmpty) {
        uploadStatusMessage.value = 'Complete';

        // Clear success message after a delay
        Future.delayed(Duration(seconds: 2), () {
          uploadStatusMessage.value = '';
        });
      }
    }

    return uploadedKeys;
  }

  // Helper function to format file size
  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024)
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  // Helper function to get clean file name for display
  String _getDisplayFileName(String filePath) {
    String fileName = filePath.split('/').last;
    // Truncate long file names for better UI display
    if (fileName.length > 30) {
      String extension = fileName.contains('.') ? fileName.split('.').last : '';
      String nameWithoutExt = fileName.contains('.')
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;
      String truncatedName = nameWithoutExt.length > 20
          ? nameWithoutExt.substring(0, 20) + '...'
          : nameWithoutExt;
      return extension.isNotEmpty ? '$truncatedName.$extension' : truncatedName;
    }
    return fileName;
  }

  // Helper function to check if upload is in progress (for hiding buttons)
  bool get shouldHideActionButtons => isUploadingFiles.value;

  // Helper function to get current total file size
  String get currentFilesSize {
    if (imageFileList.isEmpty) return '0 B';
    int totalSize = 0;
    for (File file in imageFileList) {
      totalSize += file.lengthSync();
    }
    return _formatFileSize(totalSize);
  }

  // Helper function to check if can add more files (under 75MB limit)
  bool get canAddMoreFiles {
    if (imageFileList.isEmpty) return true;
    int totalSize = 0;
    for (File file in imageFileList) {
      totalSize += file.lengthSync();
    }
    const int maxSizeInBytes = 75 * 1024 * 1024; // 75 MB
    return totalSize < maxSizeInBytes;
  }

  // Helper function to get upload progress text
  String get uploadProgressText {
    if (!isUploadingFiles.value) return '';

    if (uploadingFileIndex.value > 0) {
      int progressPercentage = uploadProgress.value.round();
      return 'Upload (${uploadingFileIndex.value}/${totalFilesToUpload.value}) $progressPercentage%';
    }

    return uploadStatusMessage.value;
  }

  // Helper function to get content type based on file extension
  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'txt':
        return 'text/plain';
      case 'mp4':
        return 'video/mp4';
      case 'mp3':
        return 'audio/mpeg';
      default:
        return 'application/octet-stream';
    }
  }

  // Old file upload function for app comments using S3 with custom keys (kept for reference)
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

  // Parse validation field (can be String or List)
  List<Map<String, dynamic>> parseValidationArray(dynamic validation) {
    List<Map<String, dynamic>> validationArray = [];
    try {
      if (validation != null) {
        if (validation is String) {
          validationArray =
              List<Map<String, dynamic>>.from(jsonDecode(validation));
        } else if (validation is List) {
          validationArray = List<Map<String, dynamic>>.from(validation);
        }
      }
    } catch (e) {
      print('Error parsing validation: $e');
    }
    return validationArray;
  }

  // Extract validation types from validation array
  List<String> getValidationTypes(dynamic validation) {
    List<Map<String, dynamic>> validationArray =
        parseValidationArray(validation);
    return validationArray.map((v) => v['name'] as String).toList();
  }

  // Check if all checklist items are completed
  bool areAllChecklistItemsCompleted() {
    final checklist = taskDetailResponse.value.data?.task_assign?.checklist;
    if (checklist == null || checklist.isEmpty) return true;
    return checklist.every((item) => item.completed == true);
  }

  // Submit validation with files
  Future<bool> submitValidationWithFiles({
    required Map<String, File?>
        validationFiles, // Map of validation type to file
    String? parentId, // For resubmission
  }) async {
    try {
      loadComment.value = true;
      update();

      String taskId = taskDetailResponse.value.data!.task_id!;
      String scheduleId = taskDetailResponse.value.data!.task_schedule_id!;
      String userId = Globals.userId.toString();

      // Step 1: Upload files to S3
      List<File> filesToUpload =
          validationFiles.values.where((f) => f != null).cast<File>().toList();
      List<String> uploadedKeys = [];

      if (filesToUpload.isNotEmpty) {
        uploadedKeys = await uploadFilesWithSignedUrls(
            filesToUpload, taskId, scheduleId, userId);

        if (uploadedKeys.length != filesToUpload.length) {
          CustomToast.instance
              .showMsg('Some files failed to upload', isSuccess: false);
          loadComment.value = false;
          update();
          return false;
        }
      }

      // Step 2: Build validation data array
      List<Map<String, dynamic>> validationData = [];
      int fileIndex = 0;

      validationFiles.forEach((validationType, file) {
        if (validationType == 'CHECKLIST') {
          validationData.add({
            "name": "CHECKLIST",
            "value": "COMPLETED",
            "status": "INREVIEW"
          });
        } else {
          if (file != null && fileIndex < uploadedKeys.length) {
            validationData.add({
              "name": validationType,
              "value": uploadedKeys[fileIndex],
              "status": "INREVIEW"
            });
            fileIndex++;
          }
        }
      });

      // Step 3: Create validation comment
      var commentCreateUrl = addStoreIdWithApi(EndPoints.commentCreate);
      String commentDescription = jsonEncode(validationData);
      String commentAttachment = uploadedKeys.join(',');

      var response = await http.post(
        Uri.parse(commentCreateUrl),
        headers: Globals.headersJson,
        body: jsonEncode([
          {
            "uuid": const Uuid().v1(),
            "user_id": int.parse(userId),
            "task_id": taskId,
            "task_schedule_id": scheduleId,
            "user_type": Globals.userType,
            "comment_title":
                parentId != null ? "Resubmitted for Review" : "In Review",
            "comment_description": commentDescription,
            "comment_attachment":
                commentAttachment.isNotEmpty ? commentAttachment : null,
            "is_validation": true,
            if (parentId != null) "parent_id": parentId,
            "dateTime": DateTime.now().millisecondsSinceEpoch
          }
        ]),
      );

      print('========== Submit Validation Comment ==========');
      print('URL: $commentCreateUrl');
      print('Response: ${response.body}');

      if (response.statusCode != 200) {
        CustomToast.instance
            .showMsg('Failed to create validation comment', isSuccess: false);
        loadComment.value = false;
        update();
        return false;
      }

      // Step 4: Update task status to INREVIEW
      var statusUpdateUrl = addStoreIdWithApi(EndPoints.taskStatusChange);
      var statusResponse = await http.post(
        Uri.parse(statusUpdateUrl),
        headers: Globals.headersJson,
        body: jsonEncode({
          "task_id": taskId,
          "task_schedule_id": scheduleId,
          "status": "INREVIEW",
          "approve_status": "INREVIEW",
        }),
      );

      print('========== Update Task Status ==========');
      print('URL: $statusUpdateUrl');
      print('Response: ${statusResponse.body}');

      if (statusResponse.statusCode == 200) {
        CustomToast.instance.showMsg('Task under review', isSuccess: true);
        loadComment.value = false;
        update();

        // Refresh task details
        await getTaskDetailsDataSetnew(scheduleId);
        return true;
      } else {
        CustomToast.instance.showMsg('Status update failed', isSuccess: false);
        loadComment.value = false;
        update();
        return false;
      }
    } catch (e) {
      print('ERROR in submitValidationWithFiles: $e');
      CustomToast.instance
          .showMsg(MyStrings.somethingWentWrong, isSuccess: false);
      loadComment.value = false;
      update();
      return false;
    }
  }

  // Get review details
  Future<Map<String, dynamic>?> getReviewDetails() async {
    try {
      String? scheduleId =
          taskDetailResponse.value.data?.task_schedule_id?.toString();
      String userId = Globals.userId.toString();

      if (scheduleId == null) return null;

      var reviewUrl =
          '${EndPoints.baseUrl}task/detailreview/$scheduleId?user_id=$userId';

      print('========== Get Review Details ==========');
      print('URL: $reviewUrl');

      var response =
          await http.get(Uri.parse(reviewUrl), headers: Globals.headers);

      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data'];
        }
      }
    } catch (e) {
      print('ERROR in getReviewDetails: $e');
    }
    return null;
  }

  // Fetch and store review data in background
  Future<void> fetchReviewData() async {
    try {
      isLoadingReviewData.value = true;
      print('█ fetchReviewData: Starting...');

      Map<String, dynamic>? data = await getReviewDetails();

      if (data != null) {
        reviewData.value = data;
        print(
            '█ fetchReviewData: Success! Comments count: ${data['comment']?.length ?? 0}');
        update();
      } else {
        print('█ fetchReviewData: No data returned');
      }
    } catch (e) {
      print('ERROR in fetchReviewData: $e');
    } finally {
      isLoadingReviewData.value = false;
    }
  }

  // Get latest validation comment
  Comment? getLatestValidationComment() {
    final comments = taskDetailResponse.value.data?.comment;
    if (comments == null || comments.isEmpty) return null;

    final validationComments =
        comments.where((c) => c.isValidation == true).toList();
    if (validationComments.isEmpty) return null;

    // Return the most recent validation comment
    validationComments.sort((a, b) => (b.createdAt ?? DateTime.now())
        .compareTo(a.createdAt ?? DateTime.now()));
    return validationComments.first;
  }

  // Parse validation feedback from comment description
  List<Map<String, dynamic>> parseValidationFeedback(
      String? commentDescription) {
    if (commentDescription == null || commentDescription.isEmpty) return [];

    try {
      return List<Map<String, dynamic>>.from(jsonDecode(commentDescription));
    } catch (e) {
      print('Error parsing validation feedback: $e');
      return [];
    }
  }

  // Get rejected validation items
  List<Map<String, dynamic>> getRejectedValidationItems() {
    Comment? latestComment = getLatestValidationComment();
    if (latestComment == null) return [];

    List<Map<String, dynamic>> feedback =
        parseValidationFeedback(latestComment.commentDescription);
    return feedback.where((item) => item['status'] == 'REJECTED').toList();
  }

  // Check if task needs validation
  bool taskNeedsValidation() {
    var validation = taskDetailResponse.value.data?.task?.validation;
    if (validation == null) return false;

    List<Map<String, dynamic>> validationArray =
        parseValidationArray(validation);
    return validationArray.isNotEmpty;
  }

  // Check if task is in review
  bool isTaskInReview() {
    // Check approve_status first for validation workflows
    String? approveStatus = taskDetailResponse
        .value.data?.task_assign?.approve_status
        ?.toUpperCase();

    // If approve_status is INREVIEW, task is waiting for review
    if (approveStatus != 'INREVIEW') {
      return false;
    }

    // Check if the review is for the logged-in user
    Comment? latestValidationComment = getLatestValidationComment();
    if (latestValidationComment == null) {
      return false;
    }

    // If there's a parent_id, this is a review comment, check the original submission
    if (latestValidationComment.parentId != null) {
      final comments = taskDetailResponse.value.data?.comment;
      if (comments != null) {
        try {
          var originalSubmission = comments.firstWhere(
              (c) => c.commentId == latestValidationComment.parentId);
          return originalSubmission.userId?.toString() ==
              Globals.userId.toString();
        } catch (e) {
          return false;
        }
      }
    } else {
      // This is the original submission, check if it's by current user
      return latestValidationComment.userId?.toString() ==
          Globals.userId.toString();
    }

    return false;
  }

  // Check if task is approved
  bool isTaskApproved() {
    String? approveStatus = taskDetailResponse
        .value.data?.task_assign?.approve_status
        ?.toUpperCase();
    return approveStatus == 'APPROVED';
  }

  // Check if task is rejected
  bool isTaskRejected() {
    // Check approve_status directly - this is the source of truth
    String? approveStatus = taskDetailResponse
        .value.data?.task_assign?.approve_status
        ?.toUpperCase();

    // Show resubmit button only when status is NOT_APPROVED
    // Don't show if INREVIEW (waiting for review) or APPROVED (already approved) or null
    if (approveStatus != 'NOT_APPROVED') {
      return false;
    }

    // Verify the task has validation requirements
    var validation = taskDetailResponse.value.data?.task?.validation;
    if (validation == null) return false;

    List<Map<String, dynamic>> validationArray =
        parseValidationArray(validation);
    if (validationArray.isEmpty) return false;

    // Verify it's the current user's task
    var assignedUserId =
        taskDetailResponse.value.data?.task_assign?.user_id?.toString();
    return assignedUserId == Globals.userId.toString();
  }
}
