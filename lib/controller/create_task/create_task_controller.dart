import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:bkd_flutter/model/response/store/group_list_model.dart';
import 'package:bkd_flutter/model/response/store/store_list_model.dart';
import 'package:bkd_flutter/model/response/user/user_list_response_model.dart';
import 'package:bkd_flutter/model/response/workflow/workflow_list_model.dart';
import 'package:bkd_flutter/service/endpoints.dart';
import 'package:bkd_flutter/utils/commonfunction.dart';
import 'package:bkd_flutter/utils/exception.dart';
import 'package:bkd_flutter/utils/global.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/view/widget/custom_toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CreateTaskController extends GetxController {
  // Form Controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final startTimeController = TextEditingController();
  final expectedTimeController = TextEditingController();
  final monthlyDatesController = TextEditingController();
  final yearlyDatesController = TextEditingController();
  final customIntervalController = TextEditingController();

  // Observables
  RxString taskType = 'UN-ROUTINE'.obs;
  RxString assigneeType = 'User'.obs;
  RxString selectedPriority = 'Low'.obs;
  RxString selectedInterval = ''.obs;
  RxBool isRepeatableTask = false.obs;
  RxBool isLoading = false.obs;
  RxBool isLoadingTeamMembers = false.obs;
  RxBool isLoadingGroups = false.obs;
  RxBool isLoadingWorkflows = false.obs;

  // Multiple Time Slots for repeatable tasks
  RxList<Map<String, TextEditingController>> timeSlots =
      <Map<String, TextEditingController>>[].obs;

  // Monthly dates selection
  RxList<int> selectedMonthlyDates = <int>[].obs;

  // File attachments
  RxList<File> attachmentFiles = <File>[].obs;

  // API Data
  Rxn<UserListResponseModel> managerList = Rxn();
  Rxn<UserListResponseModel> userList = Rxn();
  Rxn<StoreListModel> storeList = Rxn();
  Rxn<GroupListModel> groupList = Rxn();
  Rxn<WorkflowListModel> workflowList = Rxn();

  // Selected items - Multi-select
  RxList<UserItem> selectedManagers = <UserItem>[].obs;
  RxList<UserItem> selectedUsers = <UserItem>[].obs;
  RxList<StoreItem> selectedStores = <StoreItem>[].obs;
  RxList<GroupItem> selectedGroups = <GroupItem>[].obs;
  Rxn<WorkflowItem> selectedWorkflow = Rxn();

  // Dropdown lists with value/label structure
  final List<Map<String, dynamic>> priorities = [
    {'label': 'Low', 'value': 1},
    {'label': 'Medium', 'value': 2},
    {'label': 'High', 'value': 3},
    {'label': 'Highest', 'value': 4},
  ];

  final List<Map<String, dynamic>> intervals = [
    {'value': '1', 'label': 'Daily'},
    {'value': '2', 'label': 'Weekly'},
    {'value': '3', 'label': '15 Days'},
    {'value': '4', 'label': '30 Days'},
    {'value': '5', 'label': 'Monthly'},
    {'value': '6', 'label': 'Yearly'},
    {'value': 'custom', 'label': 'Custom'},
  ];

  // Monthly date options (1-31)
  final List<int> monthlyDateOptions = List.generate(31, (index) => index + 1);

  @override
  void onInit() {
    super.onInit();
    // Set default dates
    startDateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    endDateController.text =
        DateFormat('yyyy-MM-dd').format(DateTime.now().add(Duration(days: 7)));
    startTimeController.text = DateFormat('HH:mm').format(DateTime.now());

    // Initialize with one time slot
    addTimeSlot();

    // Load initial data
    getManagerList();
    getUserList();
    getStoreList();
    getGroupList();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    startTimeController.dispose();
    expectedTimeController.dispose();
    monthlyDatesController.dispose();
    yearlyDatesController.dispose();
    customIntervalController.dispose();
  }

  // Pick Start Date
  Future<void> pickStartDate(BuildContext context) async {
    print('▓ pickStartDate - Current taskType: ${taskType.value}');
    print('▓ pickStartDate - Current assigneeType: ${assigneeType.value}');
    
    // For irregular tasks (UN-ROUTINE), prevent selecting past dates
    DateTime firstDate =
        taskType.value == 'UN-ROUTINE' ? DateTime.now() : DateTime(2000);
    
    print('▓ pickStartDate - Using firstDate: $firstDate (${taskType.value == 'UN-ROUTINE' ? 'irregular' : 'routine'} task)');

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      // Additional validation for irregular tasks (UN-ROUTINE)
      if (taskType.value == 'UN-ROUTINE') {
        DateTime today = DateTime.now();
        DateTime selectedDate =
            DateTime(pickedDate.year, pickedDate.month, pickedDate.day);
        DateTime todayDate = DateTime(today.year, today.month, today.day);

        if (selectedDate.isBefore(todayDate)) {
          CustomToast.instance
              .showMsg('Cannot select past date for irregular tasks');
          return;
        }
      }

      startDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);

      // Clear time fields when date changes for irregular tasks to force re-validation
      if (taskType.value == 'UN-ROUTINE') {
        startTimeController.clear();
        expectedTimeController.clear();
      }

      update();
    }
  }

  // Pick End Date
  Future<void> pickEndDate(BuildContext context) async {
    print('▓ pickEndDate - Current taskType: ${taskType.value}');
    
    // For irregular tasks (UN-ROUTINE), prevent selecting past dates
    DateTime firstDate =
        taskType.value == 'UN-ROUTINE' ? DateTime.now() : DateTime(2000);
    
    print('▓ pickEndDate - Using firstDate: $firstDate (${taskType.value == 'UN-ROUTINE' ? 'irregular' : 'routine'} task)');

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 1)),
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      // Additional validation for irregular tasks (UN-ROUTINE)
      if (taskType.value == 'UN-ROUTINE') {
        DateTime today = DateTime.now();
        DateTime selectedDate =
            DateTime(pickedDate.year, pickedDate.month, pickedDate.day);
        DateTime todayDate = DateTime(today.year, today.month, today.day);

        if (selectedDate.isBefore(todayDate)) {
          CustomToast.instance
              .showMsg('Cannot select past date for irregular tasks');
          return;
        }
      }

      endDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      update();
    }
  }

  // Pick Start Time
  Future<void> pickStartTime(BuildContext context) async {
    print('▓ pickStartTime - Current taskType: ${taskType.value}');
    
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      final dt = DateTime(
          now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);

      // For irregular tasks (UN-ROUTINE), validate against current time when date is today
      if (taskType.value == 'UN-ROUTINE' &&
          startDateController.text.isNotEmpty) {
        print('▓ pickStartTime - Applying irregular task validation');
        DateTime selectedDate =
            DateFormat('yyyy-MM-dd').parse(startDateController.text);
        DateTime today = DateTime(now.year, now.month, now.day);
        DateTime selectedDateOnly =
            DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

        if (selectedDateOnly.isAtSameMomentAs(today)) {
          // If today is selected, check if time is not in the past
          if (dt.isBefore(now)) {
            CustomToast.instance
                .showMsg('Cannot select past time for today\'s irregular task');
            startTimeController
                .clear(); // Clear the field when validation fails
            update();
            return;
          }
        }
      }

      startTimeController.text = DateFormat('HH:mm').format(dt);

      // Clear expected time to force re-validation for all task types
      expectedTimeController.clear();

      update();
    }
  }

  // Pick Expected Time
  Future<void> pickExpectedTime(BuildContext context) async {
    print('▓ pickExpectedTime - Current taskType: ${taskType.value}');
    
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      final dt = DateTime(
          now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);

      // For ROUTINE tasks only, validate that submit time is not less than start time
      // For UN-ROUTINE tasks, skip this validation since they can span multiple days
      if (taskType.value == 'ROUTINE' && startTimeController.text.isNotEmpty) {
        print('▓ pickExpectedTime - Validating submit time > start time for ROUTINE task');
        try {
          DateTime startTime =
              DateFormat('HH:mm').parse(startTimeController.text);
          DateTime endTime =
              DateFormat('HH:mm').parse(DateFormat('HH:mm').format(dt));

          // Convert to same day for comparison
          DateTime startDateTime = DateTime(
              now.year, now.month, now.day, startTime.hour, startTime.minute);
          DateTime endDateTime = DateTime(
              now.year, now.month, now.day, endTime.hour, endTime.minute);

          if (endDateTime.isBefore(startDateTime) ||
              endDateTime.isAtSameMomentAs(startDateTime)) {
            CustomToast.instance
                .showMsg('Submit time must be after start time');
            expectedTimeController
                .clear(); // Clear the field when validation fails
            update();
            return;
          }
        } catch (e) {
          print('Error parsing time: $e');
        }
      }

      // For irregular tasks (UN-ROUTINE), validate against current time when date is today
      if (taskType.value == 'UN-ROUTINE' &&
          startDateController.text.isNotEmpty) {
        print('▓ pickExpectedTime - Applying irregular task time validation');
        DateTime selectedDate =
            DateFormat('yyyy-MM-dd').parse(startDateController.text);
        DateTime today = DateTime(now.year, now.month, now.day);
        DateTime selectedDateOnly =
            DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

        if (selectedDateOnly.isAtSameMomentAs(today)) {
          // If today is selected, check if time is not in the past
          if (dt.isBefore(now)) {
            CustomToast.instance
                .showMsg('Cannot select past time for today\'s irregular task');
            expectedTimeController
                .clear(); // Clear the field when validation fails
            update();
            return;
          }
        }
      }

      expectedTimeController.text = DateFormat('HH:mm').format(dt);
      update();
    }
  }

  // Add Time Slot
  void addTimeSlot() {
    final startTimeCtrl = TextEditingController();
    final endTimeCtrl = TextEditingController();

    // Set default times
    startTimeCtrl.text = DateFormat('HH:mm').format(DateTime.now());
    endTimeCtrl.text =
        DateFormat('HH:mm').format(DateTime.now().add(Duration(hours: 1)));

    timeSlots.add({
      'startTime': startTimeCtrl,
      'endTime': endTimeCtrl,
    });
  }

  // Remove Time Slot
  void removeTimeSlot(int index) {
    if (timeSlots.length > 1) {
      timeSlots[index]['startTime']?.dispose();
      timeSlots[index]['endTime']?.dispose();
      timeSlots.removeAt(index);
    }
  }

  // Pick time for a specific slot
  Future<void> pickTimeSlot(
      BuildContext context, int index, bool isStartTime) async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      final dt = DateTime(
          now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
      final timeString = DateFormat('HH:mm').format(dt);

      // Validate end time is not less than or equal to start time for ROUTINE tasks only  
      // For UN-ROUTINE tasks, skip this validation since they can span multiple days
      if (!isStartTime && taskType.value == 'ROUTINE') {
        String startTimeText = timeSlots[index]['startTime']!.text;
        if (startTimeText.isNotEmpty) {
          try {
            DateTime startTime = DateFormat('HH:mm').parse(startTimeText);
            DateTime endTime = DateFormat('HH:mm').parse(timeString);

            // Convert to same day for comparison
            DateTime startDateTime = DateTime(
                now.year, now.month, now.day, startTime.hour, startTime.minute);
            DateTime endDateTime = DateTime(
                now.year, now.month, now.day, endTime.hour, endTime.minute);

            if (endDateTime.isBefore(startDateTime) ||
                endDateTime.isAtSameMomentAs(startDateTime)) {
              CustomToast.instance.showMsg(
                  'Submit time must be after start time');
              timeSlots[index]['endTime']!
                  .clear(); // Clear the field when validation fails
              update();
              return;
            }
          } catch (e) {
            print('Error parsing time slot: $e');
          }
        }
      }

      if (isStartTime) {
        timeSlots[index]['startTime']!.text = timeString;
        // Clear end time to force re-validation
        timeSlots[index]['endTime']!.clear();
      } else {
        timeSlots[index]['endTime']!.text = timeString;
      }
      update();
    }
  }

  // Pick Attachments
  Future<void> pickAttachments() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      List<File> files = result.paths.map((path) => File(path!)).toList();
      attachmentFiles.addAll(files);
      update();
    }
  }

  // Remove Attachment
  void removeAttachment(int index) {
    attachmentFiles.removeAt(index);
    update();
  }

  // New file upload function for task files using S3 with custom keys
  Future<List<dynamic>> doFetchUploadTaskFiles(
      List<File> fileList, String taskId) async {
    var newUrl = addStoreIdWithApi(EndPoints.uploadAppCommentFiles);
    List<dynamic> list = [];
    try {
      var headers = Globals.headers;
      var request = http.MultipartRequest('POST', Uri.parse(newUrl));

      print('========== doFetchUploadTaskFiles ==========');
      print('API URL: $newUrl');
      print('Task ID: $taskId');
      print('Number of files: ${fileList.length}');

      // Add files with custom S3 keys
      for (int i = 0; i < fileList.length; i++) {
        String fileName = fileList[i].path.split('/').last;
        String fileExtension = fileName.split('.').last;
        String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
        // Add file
        request.files
            .add(await http.MultipartFile.fromPath('files', fileList[i].path));
        // Add custom key for S3 path with taskId and timestamp
        request.fields['key_$i'] = 'tasks/${taskId}_$timestamp.$fileExtension';
        print('File $i: $fileName');
        print('Key $i: tasks/${taskId}_$timestamp.$fileExtension');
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
      print('ERROR in doFetchUploadTaskFiles: $e');
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
    return list;
  }

  // Get Manager List
  Future<void> getManagerList() async {
    try {
      // Only show loading if data doesn't exist yet
      bool hasExistingData =
          (managerList.value?.data?.data?.isNotEmpty ?? false) ||
              (userList.value?.data?.data?.isNotEmpty ?? false);
      if (!hasExistingData) {
        isLoadingTeamMembers.value = true;
      }
      var newUrl =
          '${EndPoints.userList}?userType=2&page=1&pageSize=1000&search=&date=${Globals.date}';
      print('▓ Getting Manager List: $newUrl');

      var response = await http.get(Uri.parse(newUrl),
          headers: {...Globals.headers, "x-getway-pass": "12345678"});

      print('▓ Manager List Response Status: ${response.statusCode}');
      print('▓ Manager List Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        managerList.value = UserListResponseModel.fromJson(data);
        print(
            '▓ Manager List Count: ${managerList.value?.data?.data?.length ?? 0}');
        if (managerList.value?.data?.data != null) {
          for (var manager in managerList.value!.data!.data!) {
            print('▓ Manager: ${manager.name} (${manager.userId})');
          }
        }
        update();
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    } finally {
      if (isLoadingTeamMembers.value) {
        isLoadingTeamMembers.value = false;
      }
    }
  }

  // Get User List
  Future<void> getUserList() async {
    try {
      // Loading state is shared with managers
      var newUrl =
          '${EndPoints.userList}?userType=1&page=1&pageSize=1000&search=&date=${Globals.date}';
      print('▓ Getting User List: $newUrl');

      var response = await http.get(Uri.parse(newUrl),
          headers: {...Globals.headers, "x-getway-pass": "12345678"});

      print('▓ User List Response Status: ${response.statusCode}');
      print('▓ User List Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        userList.value = UserListResponseModel.fromJson(data);
        print('▓ User List Count: ${userList.value?.data?.data?.length ?? 0}');
        if (userList.value?.data?.data != null) {
          for (var user in userList.value!.data!.data!) {
            print('▓ User: ${user.name} (${user.userId})');
          }
        }
        update();
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
  }

  // Get Store List
  Future<void> getStoreList() async {
    try {
      var newUrl =
          '${EndPoints.mainUrl}/workflow_api/bkdapp/api_controller/store-new/get_all_store';
      print('▓ Getting Store List: $newUrl');

      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        storeList.value = StoreListModel.fromJson(data);
        update();
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
  }

  // Get Group List
  Future<void> getGroupList() async {
    try {
      // Only show loading if data doesn't exist yet
      if (groupList.value?.data?.groups?.isEmpty ?? true) {
        isLoadingGroups.value = true;
      }
      var url =
          '${EndPoints.mainUrl}/workflow_api/api/v1/admin/group/list?page=1&pageSize=1000';
      print('▓ Getting Group List: $url ${Globals.headers}');

      var response = await http.get(Uri.parse(url),
          headers: {...Globals.headers, "x-getway-pass": "12345678"});

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        groupList.value = GroupListModel.fromJson(data);
        update();
      } else {
        ExceptionHandling().handleApiError(response, url);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    } finally {
      if (isLoadingGroups.value) {
        isLoadingGroups.value = false;
      }
    }
  }

  // Get Workflow List
  Future<void> getWorkflowList() async {
    try {
      if (workflowList.value?.data?.data?.isEmpty ?? true) {
        isLoadingWorkflows.value = true;
      }
      var url = '${EndPoints.workflowList}?page=1&pageSize=1000';
      print('▓ Getting Workflow List: $url');

      var response = await http.get(Uri.parse(url),
          headers: {...Globals.headers, "x-getway-pass": "12345678"});

      print('▓ Workflow List Response Status: ${response.statusCode}');
      print('▓ Workflow List Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        workflowList.value = WorkflowListModel.fromJson(data);
        print(
            '▓ Workflow List Count: ${workflowList.value?.data?.data?.length ?? 0}');
        update();
      } else {
        ExceptionHandling().handleApiError(response, url);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    } finally {
      if (isLoadingWorkflows.value) {
        isLoadingWorkflows.value = false;
      }
    }
  }

  // Toggle User Selection
  void toggleUserSelection(UserItem user) {
    if (selectedUsers.any((u) => u.userId == user.userId)) {
      selectedUsers.removeWhere((u) => u.userId == user.userId);
    } else {
      selectedUsers.add(user);
    }
    update();
  }

  // Toggle Store Selection
  void toggleStoreSelection(StoreItem store) {
    if (selectedStores.any((s) => s.id == store.id)) {
      selectedStores.removeWhere((s) => s.id == store.id);
    } else {
      selectedStores.add(store);
    }
    update();
  }

  // Toggle Group Selection
  void toggleGroupSelection(GroupItem group) {
    if (selectedGroups.any((g) => g.id == group.id)) {
      selectedGroups.removeWhere((g) => g.id == group.id);
    } else {
      selectedGroups.add(group);
    }
    update();
  }

  // Select All Users
  void selectAllUsers() {
    if (userList.value?.data?.data != null) {
      selectedUsers.value = List.from(userList.value!.data!.data!);
      update();
    }
  }

  // Select All Groups
  void selectAllGroups() {
    if (groupList.value?.data?.groups != null) {
      selectedGroups.value = List.from(groupList.value!.data!.groups!);
      update();
    }
  }

  // Validate and Create Task
  bool validateForm() {
    print('▓ Validating Form...');
    print('▓ Title: ${titleController.text.trim()}');
    print('▓ Assignee Type: ${assigneeType.value}');

    if (titleController.text.trim().isEmpty) {
      CustomToast.instance.showMsg('Please enter task title');
      return false;
    }

    // Validation based on assignee type
    if (assigneeType.value == 'Workflow') {
      if (selectedWorkflow.value == null) {
        CustomToast.instance.showMsg('Please select a workflow');
        return false;
      }
    } else {
      // User mode validation
      print('▓ Selected Managers Count: ${selectedManagers.length}');
      print(
          '▓ Selected Managers: ${selectedManagers.map((m) => m.name).toList()}');
      print('▓ Selected Users Count: ${selectedUsers.length}');
      print('▓ Selected Groups Count: ${selectedGroups.length}');

      if (selectedManagers.isEmpty) {
        CustomToast.instance.showMsg('Please select at least one team member');
        return false;
      }

      if (assigneeType.value == 'User' && selectedUsers.isEmpty) {
        // Use team members as assignees if no separate users selected
        print(
            '▓ Using Team Members as assignees since no separate users selected');
      }

      if (assigneeType.value == 'Facility' && selectedGroups.isEmpty) {
        CustomToast.instance.showMsg('Please select at least one group');
        return false;
      }
    }

    if (startDateController.text.isEmpty) {
      CustomToast.instance.showMsg('Please select start date');
      return false;
    }

    if (endDateController.text.isEmpty) {
      CustomToast.instance.showMsg('Please select end date');
      return false;
    }

    if (startTimeController.text.isEmpty) {
      CustomToast.instance.showMsg('Please select start time');
      return false;
    }

    print('▓ Validation Passed!');
    return true;
  }

  // Helper to get priority value for API
  int getPriorityValue(String priorityLabel) {
    var priority = priorities.firstWhere(
      (p) => p['label'] == priorityLabel,
      orElse: () => {'label': 'Low', 'value': 1},
    );
    return priority['value'] as int;
  }

  // Helper to get interval value for API
  String getIntervalValue(String intervalLabel) {
    var interval = intervals.firstWhere(
      (i) => i['label'] == intervalLabel,
      orElse: () => {'value': '1', 'label': 'Daily'},
    );
    return interval['value'] as String;
  }

  // Add Task Files API - Called after file upload to link files to task
  Future<void> addTaskFiles(String taskId, List<String> fileKeys) async {
    try {
      var newUrl = addStoreIdWithApi(EndPoints.addTaskFiles);

      // Convert fileKeys to array of objects with "key" property
      List<Map<String, String>> uploadedFiles =
          fileKeys.map((key) => {"key": key}).toList();

      Map<String, dynamic> body = {
        "task_id": taskId,
        "uploadedFiles": uploadedFiles,
      };

      print('▓ =====================================');
      print('▓ Adding Task Files API');
      print('▓ URL: $newUrl');
      print('▓ Request Body: ${jsonEncode(body)}');
      print('▓ =====================================');

      var response = await http.post(
        Uri.parse(newUrl),
        headers: Globals.headersJson,
        body: jsonEncode(body),
      );

      print('▓ Add Task Files Response Status Code: ${response.statusCode}');
      print('▓ Add Task Files Response Body: ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        print('▓ ⚠️ Warning: Add task files failed but continuing...');
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      print('▓ ⚠️ Warning: Exception in addTaskFiles: $e');
      // Don't throw - continue even if this fails
    }
  }

  // Create Task API
  Future<void> createTask() async {
    if (!validateForm()) return;

    try {
      isLoading.value = true;

      // Get comma-separated manager IDs
      String managerIds =
          selectedManagers.map((u) => u.userId.toString()).join(',');

      print('▓ Selected Managers IDs: $managerIds');
      print('▓ Selected Users: ${selectedUsers.map((u) => u.userId).toList()}');
      print('▓ Selected Groups: ${selectedGroups.map((g) => g.id).toList()}');
      print('▓ Assignee Type: ${assigneeType.value}');
      print('▓ Selected Workflow: ${selectedWorkflow.value?.workflowName}');

      // Prepare request body matching API specification
      Map<String, dynamic> body = {
        "task_name": titleController.text.trim(),
        "task_discription": descriptionController.text.trim(),
        "date": startDateController.text,
        "task_type": taskType.value == 'ROUTINE' ? 'regular' : 'irregular',
        "end_date": endDateController.text,
        "priority": getPriorityValue(selectedPriority.value),
        "location_status": false,
        "isRepeatable": isRepeatableTask.value,
        "to_time": expectedTimeController.text.isNotEmpty
            ? "${expectedTimeController.text}:00"
            : "23:59:00",
        "from_time": startTimeController.text.isNotEmpty
            ? "${startTimeController.text}:00"
            : "00:00:00",
      };

      // Add workflow or user-specific fields
      if (assigneeType.value == 'Workflow') {
        body["task_assignee_type"] = "workflow";
        body["workflow_id"] = selectedWorkflow.value!.id.toString();
        body["monthly_dates"] = "";
        body["yearly_dates"] = "";
      } else {
        body["task_for"] =
            assigneeType.value.toLowerCase() == 'user' ? 'user' : 'group';
        body["interval"] = selectedInterval.value == 'Custom'
            ? customIntervalController.text.trim()
            : getIntervalValue(selectedInterval.value);
        body["task_assignee_type"] = assigneeType.value.toLowerCase();
        body["manager_id"] = managerIds;
        body["monthly_dates"] = getIntervalValue(selectedInterval.value) == '5'
            ? selectedMonthlyDates.join(',')
            : "";
        body["yearly_dates"] = getIntervalValue(selectedInterval.value) == '6'
            ? yearlyDatesController.text.trim()
            : "";

        // Add user IDs or group IDs based on selection
        if (assigneeType.value == 'User') {
          // Use selectedUsers if available, otherwise use selectedManagers
          String userIds = selectedUsers.isNotEmpty
              ? selectedUsers.map((u) => u.userId).toList().join(',')
              : selectedManagers.map((u) => u.userId).toList().join(',');
          body["user_id"] = userIds;
          print('▓ Using user_id: $userIds');
        } else {
          body["group_id"] = selectedGroups.map((g) => g.id).toList().join(',');
        }
      }

      // Add multiple_times if repeatable task is enabled
      if (isRepeatableTask.value && timeSlots.isNotEmpty) {
        List<Map<String, String>> formattedTimes = timeSlots.map((timeSlot) {
          return {
            "from_time": timeSlot['startTime']!.text.isNotEmpty
                ? "${timeSlot['startTime']!.text}:00"
                : "00:00:00",
            "to_time": timeSlot['endTime']!.text.isNotEmpty
                ? "${timeSlot['endTime']!.text}:00"
                : "23:59:00",
          };
        }).toList();

        body["multiple_times"] = jsonEncode(formattedTimes);
        print('▓ Multiple Times: ${body["multiple_times"]}');
      }

      // Step 1: Create Task (without files)
      var newUrl = addStoreIdWithApi(EndPoints.taskCreate);
      print('▓ =====================================');
      print('▓ Step 1: Creating Task API');
      print('▓ URL: $newUrl');
      print('▓ Request Body: ${jsonEncode(body)}');
      print('▓ =====================================');

      var response = await http.post(
        Uri.parse(newUrl),
        headers: Globals.headersJson,
        body: jsonEncode(body),
      );

      print('▓ =====================================');
      print('▓ Response Status Code: ${response.statusCode}');
      print('▓ Response Body: ${response.body}');
      print('▓ =====================================');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('▓ ✅ Task created successfully!');
        var responseData = jsonDecode(response.body);
        print('▓ Response Data: $responseData');

        // Extract task_id from response
        String? taskId;
        if (responseData['data'] != null &&
            responseData['data']['task_id'] != null) {
          taskId = responseData['data']['task_id'].toString();
        } else if (responseData['task_id'] != null) {
          taskId = responseData['task_id'].toString();
        }

        print('▓ Extracted Task ID: $taskId');

        // Step 2: Upload files if there are any (only if task was created successfully)
        if (attachmentFiles.isNotEmpty && taskId != null) {
          print('▓ =========== Step 2: Starting file upload ===========');
          List<dynamic> uploadedFiles =
              await doFetchUploadTaskFiles(attachmentFiles, taskId);
          print('▓ Upload result: $uploadedFiles');

          // Step 3: Call add-task-files API with the uploaded file keys
          if (uploadedFiles.isNotEmpty) {
            List<String> fileKeys = [];
            for (var file in uploadedFiles) {
              if (file["key"] != null) {
                fileKeys.add(file["key"]);
              }
            }

            if (fileKeys.isNotEmpty) {
              print('▓ =========== Step 3: Adding files to task ===========');
              await addTaskFiles(taskId, fileKeys);
              print('▓ ✅ Files added to task successfully!');
            }
          }
        }

        // All operations complete
        isLoading.value = false;
        Get.back();
        await Future.delayed(Duration(milliseconds: 500));
        CustomToast.instance
            .showMsg('Task created successfully', isSuccess: true);

        // Small delay to ensure toast is shown before navigation
        // await Future.delayed(Duration(milliseconds: 3000));
        // Get.back();
      } else {
        isLoading.value = false;
        print('▓ ❌ Task creation failed!');
        print('▓ Error Status Code: ${response.statusCode}');
        print('▓ Error Response: ${response.body}');
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e, stackTrace) {
      isLoading.value = false;
      print('▓ ❌ Exception occurred while creating task');
      print('▓ Error: $e');
      print('▓ StackTrace: $stackTrace');
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
  }
}
