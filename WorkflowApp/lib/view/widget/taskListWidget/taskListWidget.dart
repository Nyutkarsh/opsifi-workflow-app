import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../model/response/task_detail/task_model.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/colors.dart';
import '../../../utils/enums.dart';
import '../../../utils/global.dart';
import '../../../utils/strings.dart';
import '../../../utils/styles.dart';
import '../../../utils/validator.dart';

class TaskListWidget extends StatelessWidget {
  final List<TasksItem>? taskList;
  final TaskDetailController? taskDetailController;
  final VoidCallback? onTap;
  final bool? isIrregular;
  final bool? isNewTask;
  final String? statusType;

  const TaskListWidget(
      {super.key,
      this.taskList,
      this.taskDetailController,
      this.onTap,
      this.isIrregular = false,
      this.isNewTask = false,
      this.statusType});

  @override
  Widget build(BuildContext context) {
    return taskList!.isEmpty
        ? const Center(
            child: Text("Not Found Data"),
          )
        : GetBuilder<TaskDetailController>(builder: (taskDetailController) {
            return NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollEndNotification &&
                      notification.metrics.extentAfter == 0) {
                    if (!taskDetailController.loadTaskList) {
                      taskDetailController.page = taskDetailController.page + 1;
                      if (isNewTask!) {
                        taskDetailController.getNewTaskData(
                            statusType ?? HomeOptions.NOT_STARTED.name);
                      } else {
                        taskDetailController.getTaskData();
                      }
                    }
                  }
                  return false;
                },
                child: RefreshIndicator(
                  onRefresh: () async {
                    taskDetailController.page = 1;
                    if (isNewTask!) {
                      taskDetailController.getNewTaskData(
                          statusType ?? HomeOptions.NOT_STARTED.name);
                    } else {
                      taskDetailController.getTaskData();
                    }
                  },
                  child: ListView.builder(
                      itemCount: taskList?.length,
                      shrinkWrap: true,
                      physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics()),
                      padding: EdgeInsets.only(
                        bottom: Globals.userType != UserType.event_pi_user.name
                            ? 100
                            : 20,
                      ),
                      itemBuilder: (context, index) {
                        return Container(
                          margin: EdgeInsets.only(
                            left: 2,
                            right: 2,
                            bottom: 8,
                            top: index == 0 ? 2 : 0,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                Get.toNamed(AppRoutes.taskDetailScreen,
                                    arguments: {
                                      "task_id": taskList![index].id.toString(),
                                      "is_irregular": isIrregular,
                                      "task_schedule_id": taskList![index]
                                          .task_schedule_id
                                          .toString(),
                                      "task_type":
                                          taskList![index].task_type.toString(),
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
                                              color: isIrregular!
                                                  ? Colors.orange.shade400
                                                  : AppColor.appPrimary,
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              taskList![index].task!.taskName ??
                                                  "",
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF2D3748),
                                                letterSpacing: 0.1,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(
                                                      taskList![index])
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              Validator().checkTaskDetailStatus(
                                                  taskList![index].task_assign,
                                                  taskList![index]
                                                      .taskAssignUser!),
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: _getStatusColor(
                                                    taskList![index]),
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      // Task Description
                                      if (taskList![index]
                                                  .task!
                                                  .taskDescription !=
                                              null &&
                                          taskList![index]
                                              .task!
                                              .taskDescription!
                                              .isNotEmpty)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 10),
                                          child: Text(
                                            taskList![index]
                                                    .task!
                                                    .taskDescription ??
                                                "",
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
                                        child: isIrregular!
                                            ? _buildIrregularTimeInfo(
                                                taskList![index])
                                            : _buildRegularTimeInfo(
                                                taskList![index]),
                                      ),
                                      // Duration for irregular tasks
                                      if (isIrregular!)
                                        Container(
                                          margin: const EdgeInsets.only(top: 8),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColor.appPrimary
                                                .withOpacity(0.08),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.timer_outlined,
                                                size: 14,
                                                color: AppColor.appPrimary,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                "Duration: ${Validator.getDurationDate(taskList![index].task!.toTime!, taskList![index].task!.fromTime!, DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(taskList![index].task_date!)), DateFormat('dd-MM-yyyy').format(taskList![index].task!.endDate!))}",
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColor.appPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      // Completion Status
                                      //   if (taskList![index]
                                      //               .task_assign!
                                      //               .update_user !=
                                      //           null &&
                                      //       (Validator().checkTaskDetailStatus(
                                      //                   taskList![index]
                                      //                       .task_assign,
                                      //                   taskList![index]
                                      //                       .taskAssignUser!) ==
                                      //               TaskStatus.COMPLETED.name ||
                                      //           Validator().checkTaskDetailStatus(
                                      //                   taskList![index]
                                      //                       .task_assign,
                                      //                   taskList![index]
                                      //                       .taskAssignUser!) ==
                                      //               TaskStatus.MODIFIED.name))
                                      //     Container(
                                      //       margin: const EdgeInsets.only(top: 8),
                                      //       padding: const EdgeInsets.all(8),
                                      //       decoration: BoxDecoration(
                                      //         color: Colors.green.shade50,
                                      //         borderRadius:
                                      //             BorderRadius.circular(6),
                                      //         border: Border.all(
                                      //           color: Colors.green.shade200,
                                      //           width: 0.5,
                                      //         ),
                                      //       ),
                                      //       child: Row(
                                      //         children: [
                                      //           Icon(
                                      //             taskList![index]
                                      //                     .task_assign!
                                      //                     .isModified!
                                      //                 ? Icons.edit_outlined
                                      //                 : Icons.check_circle_outline,
                                      //             size: 14,
                                      //             color: Colors.green.shade600,
                                      //           ),
                                      //           const SizedBox(width: 6),
                                      //           Expanded(
                                      //             child: RichText(
                                      //               text: TextSpan(
                                      //                 children: [
                                      //                   TextSpan(
                                      //                     text:
                                      //                         "${taskList![index].task_assign!.isModified! ? 'Modified' : 'Completed'} by: ",
                                      //                     style: TextStyle(
                                      //                       fontSize: 11,
                                      //                       fontWeight:
                                      //                           FontWeight.w500,
                                      //                       color: Colors
                                      //                           .green.shade700,
                                      //                     ),
                                      //                   ),
                                      //                   TextSpan(
                                      //                     text: Globals.userName !=
                                      //                             taskList![index]
                                      //                                 .task_assign!
                                      //                                 .update_user!
                                      //                                 .username
                                      //                         ? taskList![index]
                                      //                             .task_assign!
                                      //                             .update_user!
                                      //                             .name
                                      //                         : "Me",
                                      //                     style: TextStyle(
                                      //                       fontSize: 11,
                                      //                       fontWeight:
                                      //                           FontWeight.w600,
                                      //                       color: Colors
                                      //                           .green.shade800,
                                      //                     ),
                                      //                   ),
                                      //                 ],
                                      //               ),
                                      //             ),
                                      //           ),
                                      //         ],
                                      //       ),
                                      //     ),

                                      //   if (taskList![index]
                                      //           .taskAssignUser!
                                      //           .isNotEmpty &&
                                      //       taskList![index]
                                      //               .taskAssignUser!
                                      //               .length >
                                      //           0 &&
                                      //       Globals.userType ==
                                      //           UserType.manager.name)
                                      //     Container(
                                      //       margin: const EdgeInsets.only(top: 8),
                                      //       padding: const EdgeInsets.all(8),
                                      //       decoration: BoxDecoration(
                                      //         color: Colors.blue.shade50,
                                      //         borderRadius:
                                      //             BorderRadius.circular(6),
                                      //         border: Border.all(
                                      //           color: Colors.blue.shade200,
                                      //           width: 0.5,
                                      //         ),
                                      //       ),
                                      //       child: Row(
                                      //         children: [
                                      //           Icon(
                                      //             Icons.group_outlined,
                                      //             size: 14,
                                      //             color: Colors.blue.shade600,
                                      //           ),
                                      //           const SizedBox(width: 6),
                                      //           Expanded(
                                      //             child: RichText(
                                      //               text: TextSpan(
                                      //                 children: [
                                      //                   TextSpan(
                                      //                     text: "Assigned: ",
                                      //                     style: TextStyle(
                                      //                       fontSize: 11,
                                      //                       fontWeight:
                                      //                           FontWeight.w500,
                                      //                       color: Colors
                                      //                           .blue.shade700,
                                      //                     ),
                                      //                   ),
                                      //                   TextSpan(
                                      //                     text:
                                      //                         "${taskList![index].taskAssignUser!.where((single) => single.userType == 'supervisor').length} Supervisors",
                                      //                     style: TextStyle(
                                      //                       fontSize: 11,
                                      //                       fontWeight:
                                      //                           FontWeight.w600,
                                      //                       color: const Color(
                                      //                           0xFF2D3748),
                                      //                     ),
                                      //                   ),
                                      //                   TextSpan(
                                      //                     text: " • ",
                                      //                     style: TextStyle(
                                      //                       fontSize: 11,
                                      //                       fontWeight:
                                      //                           FontWeight.w500,
                                      //                       color: Colors
                                      //                           .blue.shade700,
                                      //                     ),
                                      //                   ),
                                      //                   TextSpan(
                                      //                     text:
                                      //                         "${taskList![index].taskAssignUser!.where((single) => single.userType == 'worker').length} Workers",
                                      //                     style: TextStyle(
                                      //                       fontSize: 11,
                                      //                       fontWeight:
                                      //                           FontWeight.w600,
                                      //                       color: const Color(
                                      //                           0xFF2D3748),
                                      //                     ),
                                      //                   ),
                                      //                 ],
                                      //               ),
                                      //             ),
                                      //           ),
                                      //         ],
                                      //       ),
                                      //     ),
                                    ]),
                              ),
                            ),
                          ),
                        );
                      }),
                ));
          });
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

  Widget _buildIrregularTimeInfo(TasksItem task) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('dd MMM')
                    .format(DateFormat('yyyy-MM-dd').parse(task.task_date!)),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3748),
                ),
              ),
              if (task.task!.fromTime != null)
                Text(
                  DateFormat('hh:mm a').format(DateFormat('hh:mm')
                      .parse(Validator().formatTime(task.task!.fromTime!))),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColor.appPrimary,
                  ),
                ),
            ],
          ),
        ),
        Text(
          "to",
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF718096),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateFormat('dd MMM').format(task.task!.endDate!),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3748),
                ),
              ),
              if (task.task!.toTime != null)
                Text(
                  DateFormat('hh:mm a').format(DateFormat('hh:mm')
                      .parse(Validator().formatTime(task.task!.toTime!))),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColor.appPrimary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegularTimeInfo(TasksItem task) {
    return Column(
      children: [
        // Date without label
        Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 12,
              color: const Color(0xFF718096),
            ),
            const SizedBox(width: 6),
            Text(
              DateFormat('dd MMM')
                  .format(DateFormat('yyyy-MM-dd').parse(task.task_date!)),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D3748),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Start Time and Submit Time with labels
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Start Time",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.play_circle_outline,
                        size: 12,
                        color: const Color(0xFF718096),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          task.task != null && task.task?.fromTime != ""
                              ? DateFormat('hh:mm a').format(DateFormat('HH:mm')
                                  .parse(task.task!.fromTime!))
                              : "Not set",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Submit Time",
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 12,
                        color: const Color(0xFF718096),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          (task.task != null && task.task?.toTime != null)
                              ? DateFormat('hh:mm a').format(
                                  DateFormat('HH:mm').parse(task.task!.toTime!))
                              : "Pending",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
