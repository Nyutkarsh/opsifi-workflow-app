import 'package:bkd_flutter/controller/main/home/home_controller.dart';
import 'package:bkd_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:bkd_flutter/model/response/task_detail/task_model.dart';
import 'package:bkd_flutter/routes/app_routes.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

import '../../../utils/enums.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  TaskDetailController taskDetailController =
      Get.isRegistered<TaskDetailController>()
          ? Get.find<TaskDetailController>()
          : Get.put(TaskDetailController());

  HomeScreenController homeScreenController =
      Get.isRegistered<HomeScreenController>()
          ? Get.find<HomeScreenController>()
          : Get.put(HomeScreenController());

  var argument;

  @override
  void initState() {
    argument = Get.arguments;
    taskDetailController.page = 1;
    taskDetailController.getNewTaskData(argument);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) async {
        homeScreenController.getHomeData();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF7F4),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          automaticallyImplyLeading: true,
          title: Text(
            argument == HomeOptions.NOT_STARTED.name
                ? 'New Task'
                : '${argument.toString().capitalize!.replaceAll('_', ' ')}',
            style: MyStyles.semiBold18.copyWith(
              color: const Color(0xFF2D3748),
              fontWeight: FontWeight.w700,
              fontSize: 22,
              letterSpacing: -0.5,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Column(
            children: [
              const SizedBox(height: 18),
              Expanded(
                child: Obx(() {
                  if (taskDetailController.newTaskListResponse.value == null) {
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
                  var regularTasks = taskDetailController.filterUpcomingTasks(
                          taskDetailController.newTaskListResponse.value!.data!
                              .regularTasksList) ??
                      [];
                  var irregularTasks = taskDetailController.filterUpcomingTasks(
                          taskDetailController.newTaskListResponse.value!.data!
                              .irregularTasksList) ??
                      [];

                  // Create combined list with task type indicator
                  List<Map<String, dynamic>> allTasks = [];

                  // Add regular tasks with status filtering
                  for (var task in regularTasks) {
                    String taskStatus = Validator().checkTaskDetailStatus(
                        task.task_assign, task.taskAssignUser!);
                    // Only add if status matches the argument
                    if (taskStatus == argument) {
                      allTasks.add({
                        'task': task,
                        'isRoutine': true,
                      });
                    }
                  }

                  // Add irregular tasks with status filtering
                  for (var task in irregularTasks) {
                    String taskStatus = Validator().checkTaskDetailStatus(
                        task.task_assign, task.taskAssignUser!);
                    // Only add if status matches the argument
                    if (taskStatus == argument) {
                      allTasks.add({
                        'task': task,
                        'isRoutine': false,
                      });
                    }
                  }

                  if (allTasks.isEmpty) {
                    return Center(
                      child: Text(
                        "No tasks available",
                        style: MyStyles.medium16.copyWith(
                          color: const Color(0xFF718096),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    itemCount: allTasks.length,
                    itemBuilder: (context, index) {
                      var taskData = allTasks[index];
                      var task = taskData['task'];
                      bool isRoutine = taskData['isRoutine'];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Original TaskListWidget design
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  Get.toNamed(AppRoutes.taskDetailScreen,
                                      arguments: {
                                        "task_id": task.id.toString(),
                                        "is_irregular": !isRoutine,
                                        "task_schedule_id":
                                            task.task_schedule_id.toString(),
                                        "task_type": task.task_type.toString(),
                                      });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: Colors.grey.withOpacity(0.1),
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Compact Task Header
                                      Row(
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: !isRoutine
                                                  ? Colors.orange.shade400
                                                  : AppColor.appPrimary,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              task.task?.taskName ?? "",
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF2D3748),
                                                letterSpacing: -0.2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      // Task Description
                                      Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        child: Text(
                                          task.task?.taskDescription ?? "",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            color: const Color(0xFF718096),
                                            height: 1.3,
                                          ),
                                        ),
                                      ),
                                      // Time and Status Information
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF7FAFC),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: !isRoutine
                                            ? _buildIrregularTimeInfo(task)
                                            : _buildRegularTimeInfo(task),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Chip positioned to overlap card edge
                            Positioned(
                              top: -6,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF6C63FF),
                                      Color(0xFFFF6B6B),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF6C63FF)
                                          .withOpacity(0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  isRoutine ? "Routine" : "Unroutine",
                                  style: MyStyles.medium12.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(TasksItem task) {
    String status = Validator()
        .checkTaskDetailStatus(task.task_assign, task.taskAssignUser!);
    switch (status) {
      case 'COMPLETED':
        return Colors.green.shade600;
      case 'MODIFIED':
        return Colors.blue.shade600;
      case 'IN_PROGRESS':
        return Colors.orange.shade600;
      case 'NOT_STARTED':
        return Colors.grey.shade600;
      case 'OVERDUE':
        return Colors.red.shade600;
      default:
        return AppColor.appPrimary;
    }
  }

  Widget _buildIrregularTimeInfo(task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: AppColor.appPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              "Duration",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D3748),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "From",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('dd MMM, yyyy').format(
                        DateFormat('yyyy-MM-dd').parse(task.task_date!)),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  if (task.task!.fromTime != null)
                    Text(
                      DateFormat('hh:mm a').format(DateFormat('hh:mm')
                          .parse(Validator().formatTime(task.task!.fromTime!))),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColor.appPrimary,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: Colors.grey.withOpacity(0.3),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "To",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    task.end_time != null
                        ? DateFormat('dd MMM, yyyy').format(
                            DateFormat('yyyy-MM-dd').parse(task.end_time!))
                        : "Not set",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D3748),
                    ),
                  ),
                  if (task.task!.toTime != null)
                    Text(
                      DateFormat('hh:mm a').format(DateFormat('hh:mm')
                          .parse(Validator().formatTime(task.task!.toTime!))),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColor.appPrimary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: SizedBox()),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor(task),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                Validator().checkTaskDetailStatus(
                    task.task_assign, task.taskAssignUser!),
                style: MyStyles.medium12.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegularTimeInfo(task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildTimeInfoItem(
                "Date",
                DateFormat('dd MMM, yyyy')
                    .format(DateFormat('yyyy-MM-dd').parse(task.task_date!)),
                Icons.calendar_today_outlined,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTimeInfoItem(
                "Start Time",
                task.task != null && task.task?.fromTime != null
                    ? DateFormat('hh:mm a')
                        .format(DateFormat('hh:mm').parse(task.task!.fromTime!))
                    : "Not set",
                Icons.play_circle_outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTimeInfoItem(
                "Submit Time",
                (task.task != null && task.task?.toTime != null)
                    ? Validator().formatTime(task.task?.toTime ?? "")
                    : "Pending",
                Icons.check_circle_outline,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor(task),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                Validator().checkTaskDetailStatus(
                    task.task_assign, task.taskAssignUser!),
                style: MyStyles.medium12.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeInfoItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: const Color(0xFF718096),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF718096),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3748),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
//   return NotificationListener<ScrollNotification>(
//       onNotification: (notification) {
//         if (notification is ScrollEndNotification &&
//             notification.metrics.extentAfter == 0) {
//           if (!taskDetailController.loadTaskList) {
//             taskDetailController.page = taskDetailController.page + 1;
//             taskDetailController.getNewTaskData(argument);
//           }
//         }
//         return false;
//       },
//       child: RefreshIndicator(
//         onRefresh: () async {
//           taskDetailController.page = 1;
//           taskDetailController.getNewTaskData(argument);
//         },
//         child: ListView.builder(
//             itemCount: taskList.length,
//             itemBuilder: (context, index) {
//               return GestureDetector(
//                 onTap: () {
//                   Get.toNamed(AppRoutes.taskDetailScreen, arguments: {
//                     "task_id": taskList[index].id.toString(),
//                     "is_irregular": isIrregular,
//                     "task_schedule_id":
//                         taskList[index].task_schedule_id.toString(),
//                     "task_type": taskList[index].task_type.toString(),
//                   })?.then((value) => {
//                         taskDetailController.page = 1,
//                         taskDetailController.getNewTaskData(argument)
//                       });
//                 },
//                 child: Container(
//                   margin: const EdgeInsets.all(10),
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 18, vertical: 15),
//                   decoration: BoxDecoration(
//                       color: AppColor.white,
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                             color: AppColor.grey.withOpacity(0.4),
//                             blurRadius: 15.0)
//                       ]),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           isIrregular
//                               ? Column(
//                                   crossAxisAlignment:
//                                       CrossAxisAlignment.start,
//                                   children: [
//                                     RichText(
//                                         text: TextSpan(children: [
//                                       TextSpan(
//                                         text: DateFormat('dd MMM, yyyy')
//                                             .format(DateFormat('yyyy-MM-dd')
//                                                 .parse(taskList[index]
//                                                     .task_date!)),
//                                         style: MyStyles.medium13.copyWith(
//                                             color: AppColor.greyLightText),
//                                       ),
//                                       taskList[index].task!.fromTime != null
//                                           ? TextSpan(
//                                               text:
//                                                   " ${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskList[index].task!.fromTime!))}",
//                                               style: MyStyles.medium13
//                                                   .copyWith(
//                                                       color: AppColor
//                                                           .greyLightText),
//                                             )
//                                           : TextSpan(
//                                               text: "",
//                                               style: MyStyles.medium13
//                                                   .copyWith(
//                                                       color: AppColor
//                                                           .greyLightText),
//                                             ),
//                                       TextSpan(
//                                         text: " to",
//                                         style: MyStyles.medium13.copyWith(
//                                             color: AppColor.greyLightText),
//                                       )
//                                     ])),
//                                     RichText(
//                                         text: TextSpan(children: [
//                                       TextSpan(
//                                         text: DateFormat('dd MMM, yyyy')
//                                             .format(taskList[index]
//                                                 .task!
//                                                 .endDate!),
//                                         style: MyStyles.medium13.copyWith(
//                                             color: AppColor.greyLightText),
//                                       ),
//                                       taskList[index].task!.fromTime != null
//                                           ? TextSpan(
//                                               text:
//                                                   " ${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskList[index].task!.toTime!))}",
//                                               style: MyStyles.medium13
//                                                   .copyWith(
//                                                       color: AppColor
//                                                           .greyLightText),
//                                             )
//                                           : TextSpan(
//                                               text: "",
//                                               style: MyStyles.medium13
//                                                   .copyWith(
//                                                       color: AppColor
//                                                           .greyLightText),
//                                             )
//                                     ])),
//                                   ],
//                                 )
//                               : Column(
//                                   crossAxisAlignment:
//                                       CrossAxisAlignment.start,
//                                   children: [
//                                     RichText(
//                                         text: TextSpan(children: [
//                                       TextSpan(
//                                         text: DateFormat('dd MMM, yyyy')
//                                             .format(DateFormat('yyyy-MM-dd')
//                                                 .parse(taskList[index]
//                                                     .task_date!)),
//                                         style: MyStyles.medium13.copyWith(
//                                             color: AppColor.greyLightText),
//                                       ),
//                                     ])),
//                                   ],
//                                 ),
//                           Column(
//                             mainAxisAlignment: MainAxisAlignment.end,
//                             crossAxisAlignment: CrossAxisAlignment.end,
//                             children: [
//                               Text(
//                                 Validator().checkTaskDetailStatus(
//                                     taskList[index].task_assign!,
//                                     taskList[index].taskAssignUser!),
//                                 style: MyStyles.medium14
//                                     .copyWith(color: AppColor.appPrimary),
//                               ),
//                               Text(
//                                 Validator().checkTaskDetailSubStatus(
//                                     taskList[index].task_assign!,
//                                     taskList[index].taskAssignUser!),
//                                 style: MyStyles.medium14.copyWith(
//                                     color: Validator().checkTaskDetailSubStatus(
//                                                     taskList[index]
//                                                         .task_assign!,
//                                                     taskList[index]
//                                                         .taskAssignUser!) ==
//                                                 HomeOptions.OVERDUE.name ||
//                                             Validator()
//                                                     .checkTaskDetailSubStatus(
//                                                         taskList[index]
//                                                             .task_assign!,
//                                                         taskList[index]
//                                                             .taskAssignUser!) ==
//                                                 HomeOptions.DELAYED.name
//                                         ? Colors.red
//                                         : Colors.green),
//                               ),
//                             ],
//                           )
//                         ],
//                       ),
//                       if (isIrregular)
//                         Text(
//                           "${MyStrings.timeDuration} : ${Validator.getDuration(taskList[index].task!.toTime!, taskList[index].task!.fromTime!)}",
//                           style: MyStyles.semiBold14
//                               .copyWith(color: AppColor.appPrimary),
//                         ),
//                       Text(
//                         taskList[index].task!.taskName ?? "",
//                         style: MyStyles.semiBold16
//                             .copyWith(color: AppColor.titleText),
//                       ),
//                       Text(
//                         taskList[index].task!.taskDescription ?? "",
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: MyStyles.medium14
//                             .copyWith(color: AppColor.titleText),
//                       ),
//                       if (taskList[index].taskAssignUser!.isNotEmpty &&
//                           taskList[index].taskAssignUser!.length > 0 &&
//                           Globals.userType == UserType.manager.name)
//                         Column(
//                           mainAxisAlignment: MainAxisAlignment.start,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Divider(
//                               color: AppColor.greyLightText.withOpacity(0.5),
//                             ),
//                             RichText(
//                                 text: TextSpan(children: [
//                               TextSpan(
//                                   text: "${MyStrings.assigned}: ",
//                                   style: MyStyles.small16
//                                       .copyWith(color: Colors.blue)),
//                               TextSpan(
//                                   text:
//                                       "${taskList[index].taskAssignUser!.where((single) => single.userType == "supervisor").length} Supervisors",
//                                   style: MyStyles.semiBold15
//                                       .copyWith(color: AppColor.titleText)),
//                               TextSpan(
//                                   text: " | ",
//                                   style: MyStyles.small16
//                                       .copyWith(color: AppColor.titleText)),
//                               TextSpan(
//                                   text:
//                                       "${taskList[index].taskAssignUser!.where((single) => single.userType == "worker").length} Workers",
//                                   style: MyStyles.semiBold15
//                                       .copyWith(color: AppColor.titleText))
//                             ])),
//                             const SizedBox(height: 5),
//                           ],
//                         ),
//                     ],
//                   ),
//                 ),
//               );
//             }),
//       ));
// }
// }
