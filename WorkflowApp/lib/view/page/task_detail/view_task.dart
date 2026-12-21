import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/model/response/task_detail/task_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/status_colors.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/task_list_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/enums.dart';
import '../../../utils/global.dart';

class ViewAllTask extends StatefulWidget {
  const ViewAllTask({super.key});

  @override
  State<ViewAllTask> createState() => _ViewAllTaskState();
}

class _ViewAllTaskState extends State<ViewAllTask> {
  TaskDetailController taskDetailController =
      Get.isRegistered<TaskDetailController>()
          ? Get.find<TaskDetailController>()
          : Get.put(TaskDetailController());

  // Remove TabController since we're using single list now

  // @override
  // void dispose() {
  //   // TODO: implement dispose
  //   super.dispose();
  //   print('despose--------------------------');
  //   taskDetailController.taskListResponse.value = null;
  // }
  //
  // @override
  // void didChangeDependencies() {
  //   // TODO: implement didChangeDependencies
  //   super.didChangeDependencies();
  //   taskDetailController.taskListResponse.value = null;
  // }
  @override
  void initState() {
    // Remove TabController initialization since we're not using tabs anymore

    if (taskDetailController.taskListResponse.value != null) {
      if (taskDetailController
              .taskListResponse.value!.data!.regularTasksList!.isEmpty &&
          taskDetailController
              .taskListResponse.value!.data!.irregularTasksList!.isEmpty) {
        taskDetailController.page = 1;
        taskDetailController.getTaskData();
      }
      if (taskDetailController.newTaskListResponse.value != null) {
        if (taskDetailController
                .newTaskListResponse.value!.data!.regularTasksList!.isEmpty &&
            taskDetailController
                .newTaskListResponse.value!.data!.irregularTasksList!.isEmpty) {
          taskDetailController.page = 1;
          taskDetailController
              .getNewTaskData(HomeOptions.NOT_STARTED.name.toString());
        }
      }
    } else {
      taskDetailController.page = 1;
      taskDetailController.getTaskData();
      taskDetailController
          .getNewTaskData(HomeOptions.NOT_STARTED.name.toString());
    }

    // Set selected date with safety check
    if (Globals.date.isEmpty) {
      Globals.date = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
    taskDetailController.selectedDateString =
        DateFormat('yyyy-MM-dd').format(DateTime.parse(Globals.date));

    super.initState();
  }

  String? selectedAlphaDate = "A to Z";
  String? selectedOrderDate = "new";
  String? selectedValue =
      "A to Z"; // Holds the currently selected value in the dropdown
  String? selectedTime =
      Time.Latest.name; // Holds the currently selected value in the dropdown
  String? selectedTaskType =
      "All"; // Task type filter: All, Routine, Un-Routine
  String? selectedPrioritySort =
      "High to Low"; // Priority sorting filter (null = no sorting)
  List<String> alphaList = ["A to Z", "Z to A"];
  List<String> timeOrderList = [Time.Latest.name, Time.Old.name];
  List<String> taskTypeList = ["All", "Routine", "Un-Routine"];
  List<String> prioritySortList = ["None", "High to Low", "Low to High"];

  // Status filter
  String selectedStatusFilter = "ALL";

  // Quick-action chip toggles
  // _quickSortBySoon is independent; priority chip is driven by selectedPrioritySort
  bool _quickSortBySoon = false;

  customDialogWidget(BuildContext context) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFD946EF).withOpacity(0.1),
                        const Color(0xFFEC4899).withOpacity(0.05),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFD946EF).withOpacity(0.2),
                              const Color(0xFFEC4899).withOpacity(0.2),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.filter_list_rounded,
                          color: const Color(0xFFD946EF),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Filter Tasks",
                              style: MyStyles.semiBold16.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF2D3748),
                              ),
                            ),
                            Text(
                              "Customize your task view",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Get.back(),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              Icons.close_rounded,
                              size: 22,
                              color: const Color(0xFF718096),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Flexible(
                  child: StatefulBuilder(builder: (context, setDialogState) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Task Type Filter
                          _buildFilterSection(
                            icon: Icons.category_rounded,
                            label: 'Task Type',
                            child: DropdownButtonFormField<String>(
                              borderRadius: BorderRadius.circular(12),
                              value: selectedTaskType,
                              decoration:
                                  _getInputDecoration('Select Task Type'),
                              items: taskTypeList.map((item) {
                                return DropdownMenuItem(
                                  value: item,
                                  child: Row(
                                    children: [
                                      Icon(
                                        item == "All"
                                            ? Icons.all_inclusive
                                            : item == "Routine"
                                                ? Icons.repeat_rounded
                                                : Icons.event_note_rounded,
                                        size: 18,
                                        color: const Color(0xFFD946EF),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item,
                                        style: MyStyles.medium14.copyWith(
                                          color: const Color(0xFF2D3748),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedTaskType = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Alphabetically Filter
                          _buildFilterSection(
                            icon: Icons.sort_by_alpha_rounded,
                            label: 'Alphabetically',
                            child: DropdownButtonFormField<String>(
                              borderRadius: BorderRadius.circular(12),
                              value: selectedValue,
                              decoration: _getInputDecoration('Select Order'),
                              items: alphaList.map((item) {
                                return DropdownMenuItem(
                                  onTap: () {
                                    if (item == "A to Z") {
                                      selectedAlphaDate = "atoz";
                                    } else {
                                      selectedAlphaDate = "ztoa";
                                    }
                                  },
                                  value: item,
                                  child: Row(
                                    children: [
                                      Icon(
                                        item == "A to Z"
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: 18,
                                        color: const Color(0xFFD946EF),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item,
                                        style: MyStyles.medium14.copyWith(
                                          color: const Color(0xFF2D3748),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedValue = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Time Filter
                          _buildFilterSection(
                            icon: Icons.access_time_rounded,
                            label: 'Time',
                            child: DropdownButtonFormField<String>(
                              borderRadius: BorderRadius.circular(12),
                              value: selectedTime,
                              decoration:
                                  _getInputDecoration('Select Time Order'),
                              items: timeOrderList.map((item) {
                                return DropdownMenuItem(
                                  onTap: () {
                                    if (item == "Latest") {
                                      selectedOrderDate = "new";
                                    } else {
                                      selectedOrderDate = "old";
                                    }
                                  },
                                  value: item,
                                  child: Row(
                                    children: [
                                      Icon(
                                        item == "Latest"
                                            ? Icons.new_releases_rounded
                                            : Icons.history_rounded,
                                        size: 18,
                                        color: const Color(0xFFD946EF),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item,
                                        style: MyStyles.medium14.copyWith(
                                          color: const Color(0xFF2D3748),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedTime = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Priority Sort Filter
                          _buildFilterSection(
                            icon: Icons.low_priority_rounded,
                            label: 'Sort by Priority',
                            child: DropdownButtonFormField<String>(
                              borderRadius: BorderRadius.circular(12),
                              value: selectedPrioritySort,
                              decoration:
                                  _getInputDecoration('Select Priority Order'),
                              items: prioritySortList.map((item) {
                                return DropdownMenuItem(
                                  value: item == "None" ? null : item,
                                  child: Row(
                                    children: [
                                      Icon(
                                        item == "None"
                                            ? Icons.clear_rounded
                                            : item == "High to Low"
                                                ? Icons.arrow_downward_rounded
                                                : Icons.arrow_upward_rounded,
                                        size: 18,
                                        color: const Color(0xFFD946EF),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item,
                                        style: MyStyles.medium14.copyWith(
                                          color: const Color(0xFF2D3748),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedPrioritySort = value;
                                });
                              },
                            ),
                          ),
                          // const SizedBox(height: 16),

                          // // Date Filter
                          // _buildFilterSection(
                          //   icon: Icons.calendar_today_rounded,
                          //   label: 'Date',
                          //   child: GetBuilder<TaskDetailController>(
                          //     builder: (controller) {
                          //       return TextFormField(
                          //         onTap: () {
                          //           controller.pickDate(context);
                          //           setDialogState(() {});
                          //         },
                          //         controller: TextEditingController(
                          //             text:
                          //                 controller.selectedDateString ?? ""),
                          //         readOnly: true,
                          //         style: MyStyles.medium14
                          //             .copyWith(color: const Color(0xFF2D3748)),
                          //         decoration: _getInputDecoration('Select Date')
                          //             .copyWith(
                          //           suffixIcon: Icon(
                          //             Icons.calendar_month_rounded,
                          //             color: const Color(0xFFD946EF),
                          //             size: 22,
                          //           ),
                          //         ),
                          //       );
                          //     },
                          //   ),
                          // ),
                        ],
                      ),
                    );
                  }),
                ),

                // Action Buttons
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFC),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(
                              color: const Color(0xFFE2E8F0),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Cancel",
                            style: MyStyles.semiBold14.copyWith(
                              color: const Color(0xFF718096),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment(0.707, -0.707),
                              end: Alignment(-0.707, 0.707),
                              colors: [
                                Color(0xFFD946EF),
                                Color(0xFFEC4899),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFD946EF).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () {
                                taskDetailController.getTaskData(
                                  alfabetical: selectedAlphaDate,
                                  time: selectedOrderDate,
                                  createdBy:
                                      taskDetailController.isCreatedByMe.value
                                          ? Globals.userId
                                          : null,
                                  isRefresh: true,
                                );
                                Get.back();
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                alignment: Alignment.center,
                                child: Text(
                                  "Apply Filters",
                                  style: MyStyles.semiBold14.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper method for filter section
  Widget _buildFilterSection({
    required IconData icon,
    required String label,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: const Color(0xFFD946EF),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: MyStyles.semiBold14.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2D3748),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }

  // Helper method for input decoration
  InputDecoration _getInputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF7FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: const Color(0xFFD946EF), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      hintText: hint,
      hintStyle: MyStyles.medium14.copyWith(color: const Color(0xFFA0AEC0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskDetailController>(builder: (taskDetailController) {
      return UserType.event_pi_user.name == Globals.userType
          ? Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(MyStrings.loginAsMainUser,
                        style: MyStyles.semiBold16.copyWith(height: 1.5)),
                    SizedBox(
                      height: 10,
                    ),
                    CustomElevatedButton(
                        text: MyStrings.logout,
                        onPressed: () async {
                          final SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          prefs.remove("loginData");
                          Get.offAndToNamed(AppRoutes.loginTypeScreen);
                        })
                  ],
                ),
              ),
            )
          : PopScope(
              onPopInvoked: (pop) async {
                taskDetailController.selectedDateString =
                    DateFormat('yyyy-MM-dd')
                        .format(DateTime.parse(Globals.date));
                // Refresh with existing filters when coming back from detail screen
                if (taskDetailController.lastAlfabetical != null ||
                    taskDetailController.lastCreatedBy != null) {
                  taskDetailController.page = 1;
                  await taskDetailController.getTaskData(
                    alfabetical: taskDetailController.lastAlfabetical,
                    time: taskDetailController.lastTime,
                    createdBy: taskDetailController.lastCreatedBy,
                  );
                } else {
                  await taskDetailController.getTaskData();
                }
                setState(() {});
              },
              child: Scaffold(
                backgroundColor: const Color(0xFFFDF7F4),
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  centerTitle: false,
                  automaticallyImplyLeading: false,
                  title: Text(
                    MyStrings.todayTasks,
                    style: MyStyles.semiBold18.copyWith(
                      color: const Color(0xFF2D3748),
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      letterSpacing: -0.5,
                    ),
                  ),
                  actions: [
                    Container(
                      margin: EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.appPrimary.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          onTap: () {
                            customDialogWidget(context);
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColor.appPrimary.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              color: AppColor.appPrimary,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
                floatingActionButton: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment(0.707, -0.707), // 135deg
                      end: Alignment(-0.707, 0.707),
                      colors: [
                        Color(0xFFD946EF), // hsl(280, 87%, 65%)
                        Color(0xFFEC4899), // hsl(340, 75%, 55%)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD946EF).withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        Get.toNamed(AppRoutes.createTaskScreen);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ),
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: Column(
                    children: [
                      // Remove TabBar section completely
                      const SizedBox(height: 8),
                      // Created by me checkbox - simple design
                      Obx(() => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () {
                                taskDetailController.isCreatedByMe.value =
                                    !taskDetailController.isCreatedByMe.value;
                                // Reset status filter when checking "created by me"
                                if (taskDetailController.isCreatedByMe.value) {
                                  setState(() {
                                    selectedStatusFilter = "ALL";
                                  });
                                }
                                taskDetailController.page = 1;
                                taskDetailController.getTaskData(
                                  alfabetical:
                                      taskDetailController.lastAlfabetical,
                                  time: taskDetailController.lastTime,
                                  createdBy:
                                      taskDetailController.isCreatedByMe.value
                                          ? Globals.userId
                                          : null,
                                );
                              },
                              child: Row(
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      gradient: taskDetailController
                                              .isCreatedByMe.value
                                          ? const LinearGradient(
                                              begin: Alignment(0.707, -0.707),
                                              end: Alignment(-0.707, 0.707),
                                              colors: [
                                                Color(0xFFD946EF),
                                                Color(0xFFEC4899),
                                              ],
                                            )
                                          : null,
                                      color: taskDetailController
                                              .isCreatedByMe.value
                                          ? null
                                          : Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child:
                                        taskDetailController.isCreatedByMe.value
                                            ? const Icon(
                                                Icons.check,
                                                color: Colors.white,
                                                size: 14,
                                              )
                                            : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Tasks created by you',
                                    style: MyStyles.medium13.copyWith(
                                      color: const Color(0xFF2D3748),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )),
                      // Status Filter Chips - hidden when "created by me" is checked
                      if (!taskDetailController.isCreatedByMe.value)
                        Container(
                          height: 34,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            children: [
                              _buildStatusChip(
                                  "ALL", "All", Icons.grid_view_rounded),
                              _buildStatusChip("NOT_STARTED", "Not Started",
                                  Icons.play_circle_outline),
                              _buildStatusChip("ONGOING", "Ongoing",
                                  Icons.timelapse_rounded),
                              _buildStatusChip(
                                  "OVERDUE", "Overdue", Icons.warning_rounded),
                              _buildStatusChip("UPCOMING", "Upcoming",
                                  Icons.schedule_rounded),
                              _buildStatusChip("INREVIEW", "In Review",
                                  Icons.hourglass_empty_rounded),
                              _buildStatusChip("COMPLETED", "Completed",
                                  Icons.check_circle_outline),
                            ],
                          ),
                        ),
                      // Sort quick-action chips row
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            // Sort: Tasks To Complete Soon
                            _buildQuickChip(
                              label: 'Tasks To Complete Soon',
                              icon: Icons.alarm_rounded,
                              isActive: _quickSortBySoon,
                              activeColor: const Color(0xFFF59E0B),
                              onTap: () {
                                setState(() {
                                  _quickSortBySoon = !_quickSortBySoon;
                                });
                              },
                            ),
                            const SizedBox(width: 8),
                            // Sort: Priority High→Low  (linked to dialog filter)
                            _buildQuickChip(
                              label: 'Priority: High→Low',
                              icon: Icons.trending_down_rounded,
                              isActive: selectedPrioritySort == 'High to Low',
                              activeColor: const Color(0xFFEF4444),
                              onTap: () {
                                setState(() {
                                  selectedPrioritySort =
                                      selectedPrioritySort == 'High to Low'
                                          ? null
                                          : 'High to Low';
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Obx(() {
                          if (taskDetailController.taskListResponse.value ==
                              null) {
                            return Center(
                              child: Lottie.asset(
                                'assets/Loading.json',
                                width: 120,
                                height: 120,
                                fit: BoxFit.contain,
                              ),
                            );
                          }

                          // Combine both regular and irregular tasks into single list
                          var regularTasks = taskDetailController
                                  .filterUpcomingTasks(taskDetailController
                                      .taskListResponse
                                      .value!
                                      .data!
                                      .regularTasksList) ??
                              [];
                          var irregularTasks = taskDetailController
                                  .taskListResponse
                                  .value!
                                  .data!
                                  .irregularTasksList ??
                              [];

                          // Create combined list with task type indicator
                          List<Map<String, dynamic>> allTasks = [];

                          // Add regular tasks if filter allows
                          if (selectedTaskType == "All" ||
                              selectedTaskType == "Routine") {
                            for (var task in regularTasks) {
                              allTasks.add({
                                'task': task,
                                'isRoutine': true,
                              });
                            }
                          }

                          // Add irregular tasks if filter allows
                          if (selectedTaskType == "All" ||
                              selectedTaskType == "Un-Routine") {
                            for (var task in irregularTasks) {
                              allTasks.add({
                                'task': task,
                                'isRoutine': false,
                              });
                            }
                          }

                          // Apply status filter (skip if "created by me" is checked)
                          if (selectedStatusFilter != "ALL" &&
                              !taskDetailController.isCreatedByMe.value) {
                            allTasks = allTasks.where((taskData) {
                              var task = taskData['task'];

                              // For OVERDUE, check sub_status
                              if (selectedStatusFilter == "OVERDUE") {
                                String subStatus = Validator()
                                    .checkTaskDetailSubStatus(
                                        task.task_assign, task.taskAssignUser!);
                                return subStatus == 'OVERDUE' ||
                                    subStatus == 'DELAYED';
                              }

                              // For INREVIEW, check sub_status
                              if (selectedStatusFilter == "INREVIEW") {
                                String subStatus = Validator()
                                    .checkTaskDetailSubStatus(
                                        task.task_assign, task.taskAssignUser!);
                                return subStatus == 'INREVIEW';
                              }

                              // For other statuses, check normal status
                              String status = Validator().checkTaskDetailStatus(
                                  task.task_assign, task.taskAssignUser!);
                              return status == selectedStatusFilter;
                            }).toList();
                          }

                          // Apply quick sort chips — both can be active simultaneously.
                          // Priority sort fires first, then deadline sort is applied on top.
                          if (selectedPrioritySort == 'High to Low') {
                            _sortTasksByPriority(allTasks, 'High to Low');
                          } else if (selectedPrioritySort == 'Low to High') {
                            _sortTasksByPriority(allTasks, 'Low to High');
                          }
                          if (_quickSortBySoon) {
                            allTasks.sort((a, b) {
                              var taskA = a['task'] as TasksItem;
                              var taskB = b['task'] as TasksItem;

                              // Build full DateTime from endDate + toTime (submit deadline)
                              DateTime? dtA = _buildDeadlineDateTime(
                                  taskA.task?.endDate, taskA.task?.toTime);
                              DateTime? dtB = _buildDeadlineDateTime(
                                  taskB.task?.endDate, taskB.task?.toTime);

                              if (dtA == null && dtB == null) return 0;
                              if (dtA == null) return 1;
                              if (dtB == null) return -1;
                              return dtA.compareTo(dtB);
                            });
                          }
                          // (priority already applied above via selectedPrioritySort)

                          if (allTasks.isEmpty) {
                            return RefreshIndicator(
                              color: AppColor.appPrimary,
                              onRefresh: () async {
                                taskDetailController.page = 1;
                                await taskDetailController.getTaskData();
                              },
                              child: SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.6,
                                  alignment: Alignment.center,
                                  child: Text(
                                    "No tasks available",
                                    style: MyStyles.medium16.copyWith(
                                      color: const Color(0xFF718096),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }

                          return RefreshIndicator(
                            color: AppColor.appPrimary,
                            onRefresh: () async {
                              taskDetailController.page = 1;
                              await taskDetailController.getTaskData();
                            },
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics()),
                              itemCount: allTasks.length,
                              itemBuilder: (context, index) {
                                var taskData = allTasks[index];
                                var task = taskData['task'];
                                bool isRoutine = taskData['isRoutine'];

                                return Container(
                                  margin:
                                      const EdgeInsets.only(bottom: 12, top: 8),
                                  child: TaskListItem(
                                    task: task,
                                    isRoutine: isRoutine,
                                    showStatus: !taskDetailController
                                        .isCreatedByMe.value,
                                  ),
                                );
                              },
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            );
    });
  }

  // Build quick-action toggle chip
  Widget _buildQuickChip({
    required String label,
    required IconData icon,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? activeColor : Colors.grey.shade300,
              width: 1.2,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: activeColor.withOpacity(0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: isActive ? Colors.white : activeColor,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    color: isActive ? Colors.white : const Color(0xFF374151),
                  ),
                ),
              ),
              if (isActive) ...[
                const SizedBox(width: 4),
                const Icon(Icons.close_rounded, size: 11, color: Colors.white70)
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Build status filter chip
  Widget _buildStatusChip(String status, String label, IconData icon) {
    bool isSelected = selectedStatusFilter == status;
    Color chipColor = StatusColors.getStatusColor(status);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              selectedStatusFilter = status;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? chipColor : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? chipColor : Colors.grey.shade300,
                width: 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: chipColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 14,
                  color: isSelected ? Colors.white : chipColor,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF2D3748),
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Combine endDate + toTime (submit deadline time shown in UI, e.g. "HH:mm:ss")
  /// into a single DateTime for accurate "complete soon" sorting.
  DateTime? _buildDeadlineDateTime(DateTime? endDate, String? toTime) {
    if (endDate == null) return null;
    if (toTime == null || toTime.isEmpty) {
      // No time set — treat as end of day
      return DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
    }
    try {
      // toTime can be "HH:mm:ss" or "HH:mm"
      final parts = toTime.split(':');
      final h = int.parse(parts[0]);
      final m = parts.length > 1 ? int.parse(parts[1]) : 0;
      final s = parts.length > 2 ? int.parse(parts[2]) : 0;
      return DateTime(endDate.year, endDate.month, endDate.day, h, m, s);
    } catch (_) {
      return DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
    }
  }

  /// Sort tasks by priority
  /// Priority: 1=Low, 2=Medium, 3=High, 4=Highest
  /// null values are treated as Low (1)
  void _sortTasksByPriority(
      List<Map<String, dynamic>> tasks, String sortOrder) {
    tasks.sort((a, b) {
      var taskA = a['task'];
      var taskB = b['task'];

      // Get priority values, treating null as 1 (Low)
      int priorityA = taskA.task?.priority ?? 1;
      int priorityB = taskB.task?.priority ?? 1;

      // Sort based on selected order
      if (sortOrder == "High to Low") {
        return priorityB.compareTo(priorityA); // Descending
      } else {
        return priorityA.compareTo(priorityB); // Ascending
      }
    });
  }
}
