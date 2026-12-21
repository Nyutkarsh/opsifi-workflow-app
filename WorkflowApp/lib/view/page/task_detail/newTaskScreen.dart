import 'package:opsifi_flutter/controller/main/home/home_controller.dart';
import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/model/response/task_detail/task_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/task_list_item.dart';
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
                : argument == "REQUESTED_TASK"
                    ? 'Approvals'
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

                  // Special handling for REQUESTED_TASK - show all tasks since API already filters with review=true
                  if (argument == "REQUESTED_TASK") {
                    // Add all regular tasks without filtering
                    for (var task in regularTasks) {
                      allTasks.add({
                        'task': task,
                        'isRoutine': true,
                      });
                    }

                    // Add all irregular tasks without filtering
                    for (var task in irregularTasks) {
                      allTasks.add({
                        'task': task,
                        'isRoutine': false,
                      });
                    }
                  } else {
                    // Original status-based filtering for other arguments
                    // Add regular tasks with status filtering
                    for (var task in regularTasks) {
                      if (argument == HomeOptions.OVERDUE.name ||
                          argument == HomeOptions.DELAYED.name) {
                        // For OVERDUE and DELAYED, check sub_status
                        String taskSubStatus = Validator()
                            .checkTaskDetailSubStatus(
                                task.task_assign, task.taskAssignUser!);
                        print('Regular Task: ${task.task?.taskName}');
                        print(
                            'Sub Status: $taskSubStatus, Looking for: $argument');
                        if (taskSubStatus == argument) {
                          allTasks.add({
                            'task': task,
                            'isRoutine': true,
                          });
                        }
                      } else {
                        // For other statuses, check main status
                        String taskStatus = Validator().checkTaskDetailStatus(
                            task.task_assign, task.taskAssignUser!);
                        print('Regular Task: ${task.task?.taskName}');
                        print('Status: $taskStatus, Looking for: $argument');
                        if (taskStatus == argument) {
                          allTasks.add({
                            'task': task,
                            'isRoutine': true,
                          });
                        }
                      }
                    }

                    // Add irregular tasks with status filtering
                    for (var task in irregularTasks) {
                      if (argument == HomeOptions.OVERDUE.name ||
                          argument == HomeOptions.DELAYED.name) {
                        String taskSubStatus = Validator()
                            .checkTaskDetailSubStatus(
                                task.task_assign, task.taskAssignUser!);
                        print('Irregular Task: ${task.task?.taskName}');
                        print(
                            'Sub Status: $taskSubStatus, Looking for: $argument');
                        if (taskSubStatus == argument) {
                          allTasks.add({
                            'task': task,
                            'isRoutine': false,
                          });
                        }
                      } else {
                        String taskStatus = Validator().checkTaskDetailStatus(
                            task.task_assign, task.taskAssignUser!);
                        print('Irregular Task: ${task.task?.taskName}');
                        print('Status: $taskStatus, Looking for: $argument');
                        if (taskStatus == argument) {
                          allTasks.add({
                            'task': task,
                            'isRoutine': false,
                          });
                        }
                      }
                    }
                  }

                  print('Total tasks found: ${allTasks.length}');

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
                        margin: const EdgeInsets.only(bottom: 12, top: 8),
                        child: TaskListItem(
                          task: task,
                          isRoutine: isRoutine,
                          showStatus: true,
                          isRequestedTask: argument == "REQUESTED_TASK",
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
