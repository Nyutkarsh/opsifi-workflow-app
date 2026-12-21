import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:opsifi_flutter/model/response/login/department_list_model.dart';
import 'package:opsifi_flutter/model/response/store/group_list_model.dart';
import 'package:opsifi_flutter/model/response/store/store_list_model.dart';
import 'package:opsifi_flutter/model/response/task/approval_list_model.dart';
import 'package:opsifi_flutter/model/response/user/user_list_response_model.dart';
import 'package:opsifi_flutter/model/response/workflow/workflow_list_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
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
  final completeInDaysController = TextEditingController();

  // Observables
  RxString taskType = 'UN-ROUTINE'.obs;
  RxString assigneeType = 'User'.obs;
  RxString selectedPriority = 'Low'.obs;
  RxString selectedInterval = ''.obs;
  RxString selectedWeekDay = ''.obs;
  RxBool isRepeatableTask = false.obs;
  RxBool isLoading = false.obs;
  RxBool isLoadingTeamMembers = false.obs;
  RxBool isLoadingGroups = false.obs;
  RxBool isLoadingWorkflows = false.obs;
  RxBool enableTaskApproval = false.obs;
  RxBool isLoadingApprovals = false.obs;
  RxBool shareComment = true.obs;

  // File upload progress tracking
  RxBool isUploadingFiles = false.obs;
  RxInt uploadingFileIndex = 0.obs;
  RxInt totalFilesToUpload = 0.obs;
  RxString uploadStatusMessage = ''.obs;
  RxDouble uploadProgress = 0.0.obs;

  // Multiple Time Slots for repeatable tasks
  RxList<Map<String, TextEditingController>> timeSlots =
      <Map<String, TextEditingController>>[].obs;

  // Monthly dates selection
  RxList<int> selectedMonthlyDates = <int>[].obs;

  // File attachments
  RxList<File> attachmentFiles = <File>[].obs;

  // checklist
  RxList<TextEditingController> checklistControllers =
      <TextEditingController>[].obs;

  // Workflow Manual - Editable workflow steps with checklists
  RxList<Map<String, dynamic>> workflowManual = <Map<String, dynamic>>[].obs;

  // API Data
  Rxn<UserListResponseModel> managerList = Rxn();
  Rxn<UserListResponseModel> userList = Rxn();
  Rxn<StoreListModel> storeList = Rxn();
  Rxn<GroupListModel> groupList = Rxn();
  Rxn<WorkflowListModel> workflowList = Rxn();
  Rxn<ApprovalListModel> approvalList = Rxn();
  Rxn<DeparmentListResponse> departmentList = Rxn();

  // Selected items - Multi-select
  RxList<UserItem> selectedManagers = <UserItem>[].obs;
  RxList<UserItem> selectedUsers = <UserItem>[].obs;
  RxList<StoreItem> selectedStores = <StoreItem>[].obs;
  RxList<GroupItem> selectedGroups = <GroupItem>[].obs;
  Rxn<WorkflowItem> selectedWorkflow = Rxn();

  // Approval related
  RxList<UserItem> selectedApprovers = <UserItem>[].obs;
  RxList<String> selectedValidations = <String>[].obs;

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

  // Days of week for Weekly interval
  final List<Map<String, String>> daysOfWeek = [
    {'label': 'Sunday', 'value': 'sun'},
    {'label': 'Monday', 'value': 'mon'},
    {'label': 'Tuesday', 'value': 'tue'},
    {'label': 'Wednesday', 'value': 'wed'},
    {'label': 'Thursday', 'value': 'thu'},
    {'label': 'Friday', 'value': 'fri'},
    {'label': 'Saturday', 'value': 'sat'},
  ];

  @override
  void onInit() {
    super.onInit();
    // Set default dates
    startDateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    endDateController.text =
        DateFormat('yyyy-MM-dd').format(DateTime.now().add(Duration(days: 7)));
    startTimeController.text = DateFormat('HH:mm').format(DateTime.now());

    // Set default submit time to 11:59 PM
    expectedTimeController.text = '23:59';

    // Set default complete in days to 0
    completeInDaysController.text = '0';

    // Listen for interval changes to auto-set start date
    ever(selectedInterval, (interval) {
      if (interval == 'Weekly' ||
          interval == 'Monthly' ||
          interval == 'Yearly') {
        startDateController.text =
            DateFormat('yyyy-MM-dd').format(DateTime.now());
      }
      // Reset selectedWeekDay when interval changes from Weekly
      if (interval != 'Weekly') {
        selectedWeekDay.value = '';
      }
    });

    // Initialize with one time slot
    addTimeSlot();

    // Load initial data
    getManagerList();
    getUserList();
    getStoreList();
    getGroupList();
    getDepartmentList();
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
    completeInDaysController.dispose();
  }

  // Clear all form fields after task creation
  void clearAllFields() {
    // Clear text controllers
    titleController.clear();
    descriptionController.clear();
    monthlyDatesController.clear();
    yearlyDatesController.clear();
    customIntervalController.clear();

    // Reset dates to defaults
    startDateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    endDateController.text =
        DateFormat('yyyy-MM-dd').format(DateTime.now().add(Duration(days: 7)));
    startTimeController.text = DateFormat('HH:mm').format(DateTime.now());
    expectedTimeController.text = '23:59';
    completeInDaysController.text = '0';

    // Reset observables to defaults
    taskType.value = 'UN-ROUTINE';
    assigneeType.value = 'User';
    selectedPriority.value = 'Low';
    selectedInterval.value = '';
    selectedWeekDay.value = '';
    isRepeatableTask.value = false;

    // Clear all lists
    selectedMonthlyDates.clear();
    attachmentFiles.clear();
    selectedManagers.clear();
    selectedUsers.clear();
    selectedStores.clear();
    selectedGroups.clear();
    selectedWorkflow.value = null;
    workflowManual.clear();

    // Clear approval
    enableTaskApproval.value = false;
    selectedApprovers.clear();
    selectedValidations.clear();

    // Clear checklist controllers
    for (var controller in checklistControllers) {
      controller.dispose();
    }
    checklistControllers.clear();

    // Clear time slots controllers
    for (var timeSlot in timeSlots) {
      timeSlot['startTime']?.dispose();
      timeSlot['endTime']?.dispose();
    }
    timeSlots.clear();

    // Re-initialize with one time slot
    addTimeSlot();

    print('▓ All fields cleared after task creation');
  }

  // Pick Start Date
  Future<void> pickStartDate(BuildContext context) async {
    print('▓ pickStartDate - Current taskType: ${taskType.value}');
    print('▓ pickStartDate - Current assigneeType: ${assigneeType.value}');

    // For irregular tasks (UN-ROUTINE), prevent selecting past dates
    DateTime firstDate =
        taskType.value == 'UN-ROUTINE' ? DateTime.now() : DateTime(2000);

    print(
        '▓ pickStartDate - Using firstDate: $firstDate (${taskType.value == 'UN-ROUTINE' ? 'irregular' : 'routine'} task)');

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
    print(
        '▓ pickEndDate - Current selectedInterval: ${selectedInterval.value}');

    // For Monthly and Yearly intervals, show year picker only
    if (selectedInterval.value == 'Monthly' ||
        selectedInterval.value == 'Yearly') {
      print('▓ Showing year picker for ${selectedInterval.value} interval');

      await showDialog(
        context: context,
        builder: (BuildContext context) {
          int selectedYear = DateTime.now().year;
          return AlertDialog(
            title: Text('Select Year'),
            content: Container(
              width: 300,
              height: 300,
              child: YearPicker(
                firstDate: DateTime(DateTime.now().year),
                lastDate: DateTime(2100),
                selectedDate: DateTime(selectedYear),
                onChanged: (DateTime dateTime) {
                  selectedYear = dateTime.year;
                  endDateController.text = '$selectedYear-12-31';
                  Navigator.pop(context);
                  update();
                },
              ),
            ),
          );
        },
      );
      return;
    }

    // For other intervals, show normal date picker
    // For irregular tasks (UN-ROUTINE), prevent selecting past dates
    // For routine tasks, also prevent selecting past dates for end date
    DateTime firstDate = DateTime.now();

    print('▓ pickEndDate - Using firstDate: $firstDate');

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
        print(
            '▓ pickExpectedTime - Validating submit time > start time for ROUTINE task');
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

      // For irregular tasks (UN-ROUTINE), validate against current time when end date is today
      if (taskType.value == 'UN-ROUTINE' && endDateController.text.isNotEmpty) {
        print('▓ pickExpectedTime - Applying irregular task time validation');
        DateTime selectedEndDate =
            DateFormat('yyyy-MM-dd').parse(endDateController.text);
        DateTime today = DateTime(now.year, now.month, now.day);
        DateTime selectedEndDateOnly = DateTime(
            selectedEndDate.year, selectedEndDate.month, selectedEndDate.day);

        if (selectedEndDateOnly.isAtSameMomentAs(today)) {
          // If today is selected as end date, check if end time is not in the past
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

      // For irregular tasks (UN-ROUTINE), validate that complete task date+time is after start date+time
      if (taskType.value == 'UN-ROUTINE' &&
          startDateController.text.isNotEmpty &&
          endDateController.text.isNotEmpty &&
          startTimeController.text.isNotEmpty) {
        print(
            '▓ pickExpectedTime - Validating end date+time > start date+time for irregular task');
        try {
          DateTime startDate =
              DateFormat('yyyy-MM-dd').parse(startDateController.text);
          DateTime endDate =
              DateFormat('yyyy-MM-dd').parse(endDateController.text);
          DateTime startTime =
              DateFormat('HH:mm').parse(startTimeController.text);
          DateTime endTime =
              DateFormat('HH:mm').parse(DateFormat('HH:mm').format(dt));

          // Create complete datetime objects
          DateTime startDateTime = DateTime(startDate.year, startDate.month,
              startDate.day, startTime.hour, startTime.minute);
          DateTime endDateTime = DateTime(endDate.year, endDate.month,
              endDate.day, endTime.hour, endTime.minute);

          if (endDateTime.isBefore(startDateTime) ||
              endDateTime.isAtSameMomentAs(startDateTime)) {
            CustomToast.instance
                .showMsg('Task completion time must be after start time');
            expectedTimeController.clear();
            update();
            return;
          }
        } catch (e) {
          print('Error parsing date/time for irregular task validation: $e');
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
              CustomToast.instance
                  .showMsg('Submit time must be after start time');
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

  // Add checklist
  void addChecklistItem() {
    checklistControllers.add(TextEditingController());
    update();
  }

  // Remove checklist
  void removeChecklistItem(int index) {
    checklistControllers[index].dispose();
    checklistControllers.removeAt(index);
    update();
  }

  // Initialize workflow manual from selected workflow
  void initializeWorkflowManual() {
    if (selectedWorkflow.value == null) {
      workflowManual.clear();
      return;
    }

    final steps = selectedWorkflow.value!.flow?.workflowSteps ?? [];
    final workflowChecklists = selectedWorkflow.value!.checklist ?? [];

    workflowManual.clear();

    for (int i = 0; i < steps.length; i++) {
      final step = steps[i];
      final stepNumber = i + 1;

      // Find checklist for this step from workflow-level checklist array
      List<Map<String, dynamic>> existingChecklist = [];
      final checklistForStep = workflowChecklists.firstWhere(
        (c) => c.step == stepNumber,
        orElse: () => WorkflowChecklistStep(step: stepNumber, checklist: null),
      );

      if (checklistForStep.checklist != null &&
          checklistForStep.checklist!.isNotEmpty) {
        existingChecklist = checklistForStep.checklist!
            .map((item) => <String, dynamic>{
                  'name': item.name ?? '',
                  'completed': item.completed ?? false,
                })
            .toList();
      }

      // Get team or facility name from cached data
      String? teamName = step.teamName;
      String? facilityName = step.facilityName;
      String? storeName = step.storeName;
      String? departmentName = step.departmentName;

      // If not in API response, try to find from cached lists
      if (step.workflowType == 'teams' &&
          step.teamId != null &&
          teamName == null) {
        // Search in manager list
        final manager = managerList.value?.data?.data?.firstWhere(
          (u) => u.userId.toString() == step.teamId,
          orElse: () => UserItem(),
        );
        if (manager?.name != null) {
          teamName = manager!.name;
        } else {
          // Search in user list
          final user = userList.value?.data?.data?.firstWhere(
            (u) => u.userId.toString() == step.teamId,
            orElse: () => UserItem(),
          );
          teamName = user?.name;
        }
      } else if (step.workflowType == 'facility' &&
          step.facilityId != null &&
          facilityName == null) {
        // Search in store list
        final store = storeList.value?.data?.firstWhere(
          (s) => s.id.toString() == step.facilityId,
          orElse: () => StoreItem(),
        );
        facilityName = store?.storeName;
      }

      // Look up store name if we have store_id but no store_name
      if (step.storeId != null && storeName == null) {
        final store = storeList.value?.data?.firstWhere(
          (s) => s.id.toString() == step.storeId,
          orElse: () => StoreItem(),
        );
        storeName = store?.storeName;
      }

      // Look up department name if we have department_id but no department_name
      if (step.departmentId != null && departmentName == null) {
        final department = departmentList.value?.data?.data?.firstWhere(
          (d) => d.departmentId.toString() == step.departmentId,
          orElse: () => DepartmentData(),
        );
        departmentName = department?.name;
      }

      workflowManual.add(<String, dynamic>{
        'step': stepNumber,
        'step_title': step.stepTitle ?? '',
        'workflow_type': step.workflowType ?? '',
        'team_id': step.teamId,
        'facility_id': step.facilityId,
        'team_name': teamName,
        'facility_name': facilityName,
        'store_id': step.storeId,
        'department_id': step.departmentId,
        'store_name': storeName,
        'department_name': departmentName,
        'checklist': existingChecklist,
      });
    }
  }

  // Add checklist to a specific workflow step
  void addWorkflowChecklistItem(int stepIndex, String itemName) {
    if (stepIndex >= 0 && stepIndex < workflowManual.length) {
      final checklist =
          workflowManual[stepIndex]['checklist'] as List<Map<String, dynamic>>;
      checklist.add(<String, dynamic>{
        'name': itemName,
        'completed': false,
      });
      workflowManual.refresh();
    }
  }

  // Edit checklist in a specific workflow step
  void editWorkflowChecklistItem(int stepIndex, int itemIndex, String newName) {
    if (stepIndex >= 0 && stepIndex < workflowManual.length) {
      final checklist =
          workflowManual[stepIndex]['checklist'] as List<Map<String, dynamic>>;
      if (itemIndex >= 0 && itemIndex < checklist.length) {
        checklist[itemIndex]['name'] = newName;
        workflowManual.refresh();
      }
    }
  }

  // Delete checklist from a specific workflow step
  void deleteWorkflowChecklistItem(int stepIndex, int itemIndex) {
    if (stepIndex >= 0 && stepIndex < workflowManual.length) {
      final checklist =
          workflowManual[stepIndex]['checklist'] as List<Map<String, dynamic>>;
      if (itemIndex >= 0 && itemIndex < checklist.length) {
        checklist.removeAt(itemIndex);
        workflowManual.refresh();
      }
    }
  }

  // Update workflow step (change between facility and teams)
  void updateWorkflowStep(
      int stepIndex,
      String? stepTitle,
      String workflowType,
      String? selectedId,
      String? selectedName,
      String? storeId,
      String? departmentId,
      String? storeName,
      String? departmentName) {
    if (stepIndex >= 0 && stepIndex < workflowManual.length) {
      workflowManual[stepIndex]['step_title'] = stepTitle;
      workflowManual[stepIndex]['store_id'] = storeId;
      workflowManual[stepIndex]['department_id'] = departmentId;
      workflowManual[stepIndex]['store_name'] = storeName;
      workflowManual[stepIndex]['department_name'] = departmentName;

      if (workflowType == 'teams') {
        workflowManual[stepIndex]['workflow_type'] = 'teams';
        workflowManual[stepIndex]['team_id'] = selectedId;
        workflowManual[stepIndex]['team_name'] = selectedName;
        workflowManual[stepIndex]['facility_id'] = null;
        workflowManual[stepIndex]['facility_name'] = null;
      } else if (workflowType == 'facility') {
        workflowManual[stepIndex]['workflow_type'] = 'facility';
        workflowManual[stepIndex]['facility_id'] = selectedId;
        workflowManual[stepIndex]['facility_name'] = selectedName;
        workflowManual[stepIndex]['team_id'] = null;
        workflowManual[stepIndex]['team_name'] = null;
        workflowManual[stepIndex]['store_id'] = null;
        workflowManual[stepIndex]['department_id'] = null;
        workflowManual[stepIndex]['store_name'] = null;
        workflowManual[stepIndex]['department_name'] = null;
      }
      workflowManual.refresh();
      print(
          '▓ Updated workflow step $stepIndex: title=$stepTitle, type=$workflowType, id=$selectedId, name=$selectedName, store=$storeId/$storeName, dept=$departmentId/$departmentName');
    }
  }

  // New file upload function for task files using signed URLs
  Future<List<dynamic>> doFetchUploadTaskFiles(
      List<File> fileList, String taskId) async {
    List<dynamic> uploadedFiles = [];

    try {
      print('========== doFetchUploadTaskFiles (New Approach) ==========');
      print('Task ID: $taskId');
      print('Number of files: ${fileList.length}');

      // Initialize progress tracking
      isUploadingFiles.value = true;
      totalFilesToUpload.value = fileList.length;
      uploadingFileIndex.value = 0;
      uploadProgress.value = 0.0;
      uploadStatusMessage.value = 'Preparing...';

      // Step 1: Generate signed URLs
      var signedUrlEndpoint =
          addStoreIdWithApi(EndPoints.generateSignedUrlsFromKeys);
      print('▓ Step 1: Generating signed URLs');
      print('▓ URL: $signedUrlEndpoint');

      Map<String, dynamic> requestBody = {};

      // Prepare request body with key_0, contentType_0, key_1, contentType_1, etc.
      for (int i = 0; i < fileList.length; i++) {
        String fileName = fileList[i].path.split('/').last;
        String fileExtension = fileName.split('.').last;
        String timestamp = DateTime.now().millisecondsSinceEpoch.toString();

        // Generate custom key for S3 path
        String customKey = 'tasks/${taskId}_$timestamp.$fileExtension';

        // Get content type based on file extension
        String contentType = _getContentType(fileExtension);

        requestBody['key_$i'] = customKey;
        requestBody['contentType_$i'] = contentType;

        print('▓ File $i: $fileName');
        print('▓ Key $i: $customKey');
        print('▓ ContentType $i: $contentType');
      }

      print('▓ Request Body: ${jsonEncode(requestBody)}');

      // Call generate-signed-urls-from-keys API
      var signedUrlResponse = await http.post(
        Uri.parse(signedUrlEndpoint),
        headers: Globals.headersJson,
        body: jsonEncode(requestBody),
      );

      print('▓ Signed URL Response Status: ${signedUrlResponse.statusCode}');
      print('▓ Signed URL Response Body: ${signedUrlResponse.body}');

      if (signedUrlResponse.statusCode == 200) {
        var signedUrlData = jsonDecode(signedUrlResponse.body);
        List<dynamic> files = signedUrlData['data']['files'] ?? [];

        print('▓ Step 2: Uploading files to S3 using signed URLs');

        // Step 2: Upload each file to its signed URL
        for (var fileData in files) {
          int index = fileData['index'];
          String signedUrl = fileData['signedUrl'];
          String publicUrl = fileData['url'];
          String key = fileData['key'];

          // Update progress
          uploadingFileIndex.value = index + 1;
          uploadProgress.value = (index / fileList.length) * 100;

          // Simple progress message
          int progressPercentage =
              ((index + 1) / fileList.length * 100).round();
          uploadStatusMessage.value =
              'Upload (${index + 1}/${fileList.length}) $progressPercentage%';

          print('▓ Uploading file index $index to S3...');
          print('▓ Key: $key');
          print('▓ Signed URL: $signedUrl');

          // Read file bytes
          File file = fileList[index];
          List<int> fileBytes = await file.readAsBytes();

          // Get content type for this file
          String fileName = file.path.split('/').last;
          String fileExtension = fileName.split('.').last;
          String contentType = _getContentType(fileExtension);

          // Upload to S3 using PUT request
          var uploadResponse = await http.put(
            Uri.parse(signedUrl),
            headers: {
              'Content-Type': contentType,
            },
            body: fileBytes,
          );

          print(
              '▓ Upload Response Status for index $index: ${uploadResponse.statusCode}');

          if (uploadResponse.statusCode == 200 ||
              uploadResponse.statusCode == 204) {
            print('▓ ✅ File $index uploaded successfully!');
            // Add the public URL to the result list
            uploadedFiles.add({
              'key': key,
              'url': publicUrl,
              'index': index,
            });
          } else {
            print('▓ ❌ Failed to upload file $index');
            print('▓ Response: ${uploadResponse.body}');
          }
        }

        print('▓ ✅ All files uploaded successfully!');
        print('▓ Uploaded files: $uploadedFiles');
        uploadStatusMessage.value = 'Complete';
      } else {
        print('▓ ❌ Failed to generate signed URLs');
        uploadStatusMessage.value = 'Failed. Try again.';
        ExceptionHandling()
            .handleApiError(signedUrlResponse, signedUrlEndpoint);
      }

      print('===================================================');
    } catch (e) {
      print('ERROR in doFetchUploadTaskFiles: $e');
      uploadStatusMessage.value = 'Failed. Try again.';
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    } finally {
      // Reset progress tracking
      isUploadingFiles.value = false;
      uploadingFileIndex.value = 0;
      uploadProgress.value = 0.0;

      if (uploadedFiles.isNotEmpty) {
        uploadStatusMessage.value = 'Complete';

        // Clear success message after a delay
        Future.delayed(Duration(seconds: 2), () {
          uploadStatusMessage.value = '';
        });
      }
    }

    return uploadedFiles;
  }

  // Helper method to get content type based on file extension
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
      case 'zip':
        return 'application/zip';
      default:
        return 'application/octet-stream';
    }
  }

  // Helper function to check if upload is in progress (for hiding buttons)
  bool get shouldHideActionButtons => isUploadingFiles.value;

  // Helper function to get upload progress text
  String get uploadProgressText {
    if (!isUploadingFiles.value) return '';

    if (uploadingFileIndex.value > 0) {
      int progressPercentage = uploadProgress.value.round();
      return 'Upload (${uploadingFileIndex.value}/${totalFilesToUpload.value}) $progressPercentage%';
    }

    return uploadStatusMessage.value;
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
          '${EndPoints.mainUrl}/api/user/store/list?page=1&pageSize=10000';
      print('▓ =====================================');
      print('▓ Getting Store List API');
      print('▓ URL: $newUrl');
      print('▓ Headers: ${Globals.headers}');
      print('▓ =====================================');

      var response = await http.get(Uri.parse(newUrl),
          headers: {...Globals.headers, "x-getway-pass": "12345678"});

      print('▓ Store List Response Status Code: ${response.statusCode}');
      print('▓ Store List Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        print('▓ Decoded JSON Data: $data');
        print('▓ Data Type: ${data.runtimeType}');
        print('▓ Data Keys: ${data is Map ? data.keys.toList() : "Not a Map"}');

        storeList.value = StoreListModel.fromJson(data);
        print('▓ Store List Count: ${storeList.value?.data?.length ?? 0}');

        if (storeList.value?.data != null &&
            storeList.value!.data!.isNotEmpty) {
          print('▓ First store: ${storeList.value!.data!.first.storeName}');
          print('▓ First store ID: ${storeList.value!.data!.first.id}');
        } else {
          print('▓ ⚠️ Store list is empty or null');
        }
        update();
      } else {
        print('▓ ❌ Store List API Error - Status: ${response.statusCode}');
        print('▓ Error Response Body: ${response.body}');
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e, stackTrace) {
      print('▓ ❌ Exception in getStoreList');
      print('▓ Error: $e');
      print('▓ StackTrace: $stackTrace');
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

  // Get Approval List
  Future<void> getApprovalList() async {
    try {
      if (approvalList.value?.data?.approvals?.isEmpty ?? true) {
        isLoadingApprovals.value = true;
      }
      var url =
          '${EndPoints.mainUrl}/workflow_api/opsifiapp/api_controller/task/approval-list?page=1&pageSize=1000';
      print('▓ Getting Approval List: $url');

      var response = await http.get(Uri.parse(url),
          headers: {...Globals.headers, "x-getway-pass": "12345678"});

      print('▓ Approval List Response Status: ${response.statusCode}');
      print('▓ Approval List Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        approvalList.value = ApprovalListModel.fromJson(data);
        print(
            '▓ Approval List Count: ${approvalList.value?.data?.approvals?.length ?? 0}');
        update();
      } else {
        ExceptionHandling().handleApiError(response, url);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    } finally {
      if (isLoadingApprovals.value) {
        isLoadingApprovals.value = false;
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

  // Helper to get week day value for API
  String getWeekDayValue(String dayLabel) {
    if (dayLabel.isEmpty) return '';
    var day = daysOfWeek.firstWhere(
      (d) => d['label'] == dayLabel,
      orElse: () => {'label': '', 'value': ''},
    );
    return day['value'] as String;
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

      // Prepare checklist data (only for non-workflow tasks)
      dynamic checklistData;
      if (assigneeType.value != 'Workflow') {
        // Get non-empty checklist
        List<Map<String, String>> checklistItems = checklistControllers
            .where((controller) => controller.text.trim().isNotEmpty)
            .map((controller) => {'name': controller.text.trim()})
            .toList();

        // Only set checklistData if there are items, otherwise null
        if (checklistItems.isNotEmpty) {
          checklistData = jsonEncode(checklistItems);
        } else {
          checklistData = null;
        }
      } else {
        checklistData = null;
      }

      print('▓ Checklist Data: $checklistData');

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
        "share_comment": shareComment.value ? 1 : 0,
      };

      // Add checklist if not null
      if (checklistData != null) {
        body['checklist'] = checklistData;
      }

      // Add workflow or user-specific fields
      if (assigneeType.value == 'Workflow') {
        body["task_assignee_type"] = "workflow";
        body["workflow_id"] = selectedWorkflow.value!.id.toString();
        body["monthly_dates"] = "";
        body["yearly_dates"] = "";

        // Add workflow_manual with editable checklists
        if (workflowManual.isNotEmpty) {
          body["workflow_manual"] = workflowManual.toList();
          print('▓ Workflow Manual: ${jsonEncode(workflowManual)}');
        }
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

        // Add week day for Weekly interval
        body["week"] = getIntervalValue(selectedInterval.value) == '2'
            ? getWeekDayValue(selectedWeekDay.value)
            : "";

        // Add task_end_days for Monthly and Yearly intervals
        String intervalValue = getIntervalValue(selectedInterval.value);
        body["task_end_days"] = (intervalValue == '5' || intervalValue == '6')
            ? completeInDaysController.text.trim()
            : "0";

        print('▓ Using bodybodybodybody: ${body}');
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

      // Add approval data if enabled
      if (enableTaskApproval.value) {
        // Add approval_ids as comma-separated string
        if (selectedApprovers.isNotEmpty) {
          String approvalIds =
              selectedApprovers.map((u) => u.userId.toString()).join(',');
          body["approval_ids"] = approvalIds;
          print('▓ Approval IDs: $approvalIds');
        }

        // Add validation as JSON array
        if (selectedValidations.isNotEmpty) {
          List<Map<String, String>> validationItems = selectedValidations
              .map((validation) => {'name': validation})
              .toList();
          body["validation"] = jsonEncode(validationItems);
          print('▓ Validation: ${body["validation"]}');
        }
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

        // Clear all fields for next task creation
        clearAllFields();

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

  // Get Department List
  Future<void> getDepartmentList() async {
    try {
      var url =
          '${EndPoints.mainUrl}/api/user/department/list?page=1&pageSize=1000';
      print('▓ Getting Department List: $url');

      var response = await http.get(Uri.parse(url),
          headers: {...Globals.headers, "x-getway-pass": "12345678"});

      print('▓ Department List Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        departmentList.value = DeparmentListResponse.fromJson(data);
        print(
            '▓ Department List Count: ${departmentList.value?.data?.data?.length ?? 0}');
        update();
      } else {
        ExceptionHandling().handleApiError(response, url);
      }
    } catch (e) {
      print('▓ ❌ Exception in getDepartmentList: $e');
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
  }

  // Get User Details by User ID
  Future<Map<String, dynamic>?> getUserDetails(String userId) async {
    try {
      var url = '${EndPoints.mainUrl}/api/user/user/detail?user_id=$userId';
      print('▓ Getting User Details: $url');

      var response = await http.get(Uri.parse(url),
          headers: {...Globals.headers, "x-getway-pass": "12345678"});

      print('▓ User Details Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          print('▓ User Details Retrieved Successfully');
          return data['data'];
        }
      } else {
        ExceptionHandling().handleApiError(response, url);
      }
    } catch (e) {
      print('▓ ❌ Exception in getUserDetails: $e');
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
    return null;
  }
}
