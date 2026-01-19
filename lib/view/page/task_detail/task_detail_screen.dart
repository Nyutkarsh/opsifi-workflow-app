import 'dart:async';

import 'package:bkd_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:bkd_flutter/routes/app_routes.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/enums.dart';
import 'package:bkd_flutter/utils/global.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:lottie/lottie.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/utils/svg.dart';
import 'package:bkd_flutter/utils/validator.dart';
import 'package:bkd_flutter/view/widget/custom_assign_widget.dart';
import 'package:bkd_flutter/view/widget/custom_comment_widget.dart';
import 'package:bkd_flutter/view/widget/custom_elevated_button.dart';
import 'package:bkd_flutter/view/widget/custom_toast.dart';
import 'package:bkd_flutter/view/widget/expandable_text.dart';
import 'package:bkd_flutter/view/widget/showImageFileBottomSheetWidget.dart';
import 'package:bkd_flutter/view/widget/showImagedialog.dart';
import 'package:bkd_flutter/view/widget/toolTipImageWidget.dart';
import 'package:bkd_flutter/view/widget/workflow_details_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  TaskDetailController taskDetailController =
      Get.isRegistered<TaskDetailController>()
          ? Get.find<TaskDetailController>()
          : Get.put(TaskDetailController());
  Map<String, dynamic> task = Get.arguments;
  String _remainingTime = "";

  void getRemainingTime(DateTime endDate) {
    final DateTime now = DateTime.now();
    if (now.isAfter(endDate)) {
      setState(() {
        _remainingTime = "Time is up!";
      });
    } else {
      final Duration difference = endDate.difference(now);
      final int hours = difference.inHours;
      final int minutes = difference.inMinutes % 60;
      final int seconds = difference.inSeconds % 60;
      setState(() {
        _remainingTime = "${hours}h ${minutes}m ${seconds}s";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    print('====== TASK DETAIL SCREEN INIT ======');
    print('task_schedule_id: ${task["task_schedule_id"]}');
    print('task_id: ${task["task_id"]}');
    print('is_irregular: ${task["is_irregular"]}');
    print('====================================');

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      print('====== CALLING getTaskDetailsData ======');
      taskDetailController.getTaskDetailsData(
          task["task_schedule_id"].toString(),
          isBlack: false);
      getTimes();
    });
  }

  getTimes() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      if (taskDetailController.taskDetailResponse.value.data != null) {
        if (mounted) {
          getRemainingTime(DateFormat('yyyy-MM-dd hh:mm').parse(
              "${DateFormat('yyyy-MM-dd').format(taskDetailController.taskDetailResponse.value.data!.task!.endDate!)} ${taskDetailController.taskDetailResponse.value.data!.task!.toTime!}"));
        }
      }
    });
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return CustomToast.instance.showMsg(MyStrings.locationServicesAreDisable);
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return CustomToast.instance
            .showMsg(MyStrings.locationPermissionAreDenied);
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return CustomToast.instance
          .showMsg(MyStrings.locationPermissionArePermanentDenied);
    }
    return await Geolocator.getCurrentPosition();
  }

  final key = new GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskDetailController>(builder: (controller) {
      return Scaffold(
          key: key,
          backgroundColor: AppColor.white,
          appBar: AppBar(
            centerTitle: false,
            elevation: 0,
            title: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColor.appPrimary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                      taskDetailController.taskDetailResponse.value.data != null
                          ? (taskDetailController.taskDetailResponse.value.data!
                                      .task_type ==
                                  TaskType.irregular.name
                              ? MyStrings.irregular
                              : MyStrings.regular)
                          : "",
                      style: MyStyles.semiBold12
                          .copyWith(color: AppColor.appPrimary)),
                ),
                const SizedBox(height: 2),
                InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(
                          text: controller.taskDetailResponse.value.data
                                  ?.task_schedule_id! ??
                              ""));
                      // CustomToast.instance
                      //     .showMsg(MyStrings.scheduleIdCopiedSuccessfully);
                    },
                    child: Text(
                        'ID: ${controller.taskDetailResponse.value.data?.task_schedule_id != null ? controller.taskDetailResponse.value.data!.task_schedule_id.toString().substring(0, 8) : ""}...',
                        style: MyStyles.medium12.copyWith(
                            color: AppColor.titleText.withOpacity(0.7)))),
              ],
            ),
            actions: [
              Obx(() {
                return Container(
                  margin: const EdgeInsets.only(right: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: controller.isCreatedByMe.value
                        ? [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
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
                                    color: const Color(0xFFD946EF)
                                        .withOpacity(0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                controller.taskDetailResponse.value.data != null
                                    ? controller
                                        .taskDetailResponse.value.data!.status
                                        .toString()
                                    : "",
                                style: MyStyles.semiBold12
                                    .copyWith(color: AppColor.white),
                              ),
                            ),
                            const SizedBox(height: 2),
                            (controller.taskDetailResponse.value.data != null)
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: (controller.taskDetailResponse
                                                      .value.data!.subStatus ==
                                                  HomeOptions.OVERDUE.name ||
                                              controller.taskDetailResponse
                                                      .value.data!.subStatus ==
                                                  HomeOptions.DELAYED.name)
                                          ? AppColor.red.withOpacity(0.1)
                                          : Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                        controller.taskDetailResponse.value
                                                    .data !=
                                                null
                                            ? controller.taskDetailResponse
                                                .value.data!.subStatus!
                                            : "",
                                        style: MyStyles.semiBold12.copyWith(
                                            color: controller
                                                            .taskDetailResponse
                                                            .value
                                                            .data!
                                                            .subStatus ==
                                                        HomeOptions
                                                            .OVERDUE.name ||
                                                    controller
                                                            .taskDetailResponse
                                                            .value
                                                            .data!
                                                            .subStatus ==
                                                        HomeOptions.DELAYED.name
                                                ? AppColor.red
                                                : Colors.green)),
                                  )
                                : Container()
                          ]
                        : [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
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
                                    color: const Color(0xFFD946EF)
                                        .withOpacity(0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                controller.taskDetailResponse.value.data != null
                                    ? controller.taskDetailStatus.value
                                        .toString()
                                    : "",
                                style: MyStyles.semiBold12
                                    .copyWith(color: AppColor.white),
                              ),
                            ),
                            const SizedBox(height: 2),
                            (controller.taskDetailResponse.value.data != null)
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: (Validator().checkTaskDetailSubStatus(
                                                      controller
                                                          .taskDetailResponse
                                                          .value
                                                          .data!
                                                          .task_assign!,
                                                      controller
                                                          .taskDetailResponse
                                                          .value
                                                          .data!
                                                          .taskAssignUser!) ==
                                                  HomeOptions.OVERDUE.name ||
                                              Validator().checkTaskDetailSubStatus(
                                                      controller
                                                          .taskDetailResponse
                                                          .value
                                                          .data!
                                                          .task_assign!,
                                                      controller
                                                          .taskDetailResponse
                                                          .value
                                                          .data!
                                                          .taskAssignUser!) ==
                                                  HomeOptions.DELAYED.name)
                                          ? AppColor.red.withOpacity(0.1)
                                          : Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                        controller.taskDetailResponse.value.data !=
                                                null
                                            ? Validator().checkTaskDetailSubStatus(
                                                controller.taskDetailResponse
                                                    .value.data!.task_assign!,
                                                controller
                                                    .taskDetailResponse
                                                    .value
                                                    .data!
                                                    .taskAssignUser!)
                                            : "",
                                        style: MyStyles.semiBold12.copyWith(
                                            color: Validator().checkTaskDetailSubStatus(controller.taskDetailResponse.value.data!.task_assign!, controller.taskDetailResponse.value.data!.taskAssignUser!) == HomeOptions.OVERDUE.name ||
                                                    Validator().checkTaskDetailSubStatus(controller.taskDetailResponse.value.data!.task_assign!, controller.taskDetailResponse.value.data!.taskAssignUser!) ==
                                                        HomeOptions.DELAYED.name
                                                ? AppColor.red
                                                : Colors.green)),
                                  )
                                : Container()
                          ],
                  ),
                );
              }),
              const SizedBox(
                width: 12,
              ),
            ],
          ),
          body: Obx(() {
            if (taskDetailController.taskDetailResponse.value.data == null) {
              return Center(
                child: Lottie.asset(
                  'assets/Loading.json',
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                taskDetailController.getTaskDetailsDataSetnew(controller
                    .taskDetailResponse.value.data!.task_schedule_id
                    .toString());
              },
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding:
                              const EdgeInsets.only(top: 12.0, bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              taskDetailController.taskDetailResponse.value
                                          .data!.task_type ==
                                      TaskType.irregular.name
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        RichText(
                                            text: TextSpan(children: [
                                          TextSpan(
                                            text: DateFormat('dd MMM, yyyy')
                                                .format(taskDetailController
                                                    .taskDetailResponse
                                                    .value
                                                    .data!
                                                    .task!
                                                    .startDate!),
                                            style: MyStyles.medium14.copyWith(
                                                color: AppColor.greyLightText),
                                          ),
                                          taskDetailController
                                                      .taskDetailResponse
                                                      .value
                                                      .data!
                                                      .task!
                                                      .fromTime !=
                                                  null
                                              ? TextSpan(
                                                  text:
                                                      " ${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskDetailController.taskDetailResponse.value.data!.task!.fromTime!))}",
                                                  style: MyStyles.medium14
                                                      .copyWith(
                                                          color: AppColor
                                                              .greyLightText),
                                                )
                                              : TextSpan(
                                                  text: "",
                                                  style: MyStyles.medium14
                                                      .copyWith(
                                                          color: AppColor
                                                              .greyLightText),
                                                ),
                                          TextSpan(
                                            text: " to",
                                            style: MyStyles.medium14.copyWith(
                                                color: AppColor.greyLightText),
                                          )
                                        ])),
                                        RichText(
                                            text: TextSpan(children: [
                                          TextSpan(
                                            text: DateFormat('dd MMM, yyyy')
                                                .format(taskDetailController
                                                    .taskDetailResponse
                                                    .value
                                                    .data!
                                                    .task!
                                                    .endDate!),
                                            style: MyStyles.medium14.copyWith(
                                                color: AppColor.greyLightText),
                                          ),
                                          taskDetailController
                                                      .taskDetailResponse
                                                      .value
                                                      .data!
                                                      .task!
                                                      .fromTime !=
                                                  null
                                              ? TextSpan(
                                                  text:
                                                      " ${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskDetailController.taskDetailResponse.value.data!.task!.toTime!))}",
                                                  style: MyStyles.medium14
                                                      .copyWith(
                                                          color: AppColor
                                                              .greyLightText),
                                                )
                                              : TextSpan(
                                                  text: "",
                                                  style: MyStyles.medium14
                                                      .copyWith(
                                                          color: AppColor
                                                              .greyLightText),
                                                )
                                        ])),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        RichText(
                                            text: TextSpan(children: [
                                          TextSpan(
                                            text: DateFormat('dd MMM, yyyy')
                                                .format(DateFormat("yyyy-MM-dd")
                                                    .parse(taskDetailController
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .taskDate!)),
                                            style: MyStyles.medium14.copyWith(
                                                color: AppColor.greyLightText),
                                          ),
                                        ])),
                                        RichText(
                                            text: TextSpan(children: [
                                          if (taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data!
                                                  .task!
                                                  .fromTime !=
                                              null)
                                            TextSpan(
                                              text:
                                                  "${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskDetailController.taskDetailResponse.value.data!.task!.fromTime!))}",
                                              style: MyStyles.medium13.copyWith(
                                                  color:
                                                      AppColor.greyLightText),
                                            ),
                                          if (taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data!
                                                  .task!
                                                  .toTime !=
                                              null)
                                            TextSpan(
                                              text:
                                                  "-${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskDetailController.taskDetailResponse.value.data!.task!.toTime!))}",
                                              style: MyStyles.medium13.copyWith(
                                                  color:
                                                      AppColor.greyLightText),
                                            )
                                        ])),
                                      ],
                                    ),
                              // if (Globals.isPrimary)
                              InkWell(
                                onTap: () {
                                  // Check if it's a workflow task
                                  if (taskDetailController.taskDetailResponse
                                          .value.data?.task?.taskAssigneeType ==
                                      "workflow") {
                                    // Show workflow bottom sheet
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) {
                                        return const WorkflowDetailsBottomSheet();
                                      },
                                    );
                                  } else {
                                    // Show regular assignees bottom sheet
                                    showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (contetx) {
                                          return GetBuilder<
                                                  TaskDetailController>(
                                              builder: (controller) {
                                            return CustomAssign(
                                              isEmpty: controller
                                                  .taskAssigneesList.isEmpty,
                                              clickAssign: () {
                                                controller.setTaskDetails(
                                                    controller
                                                        .taskDetailResponse
                                                        .value
                                                        .data
                                                        ?.task_schedule_id
                                                        .toString());
                                                Get.back();
                                                Get.toNamed(
                                                    AppRoutes.assignToScreen,
                                                    arguments: controller
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .task_id
                                                        .toString());
                                              },
                                              listAssign: Column(children: [
                                                for (int i = 0;
                                                    i <
                                                        controller
                                                            .taskAssigneesList
                                                            .length;
                                                    i++) ...[
                                                  Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                            bottom: 12),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors.black
                                                              .withOpacity(
                                                                  0.04),
                                                          blurRadius: 10,
                                                          offset: const Offset(
                                                              0, 2),
                                                        ),
                                                      ],
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              16),
                                                      child: Row(
                                                        children: [
                                                          // User avatar with gradient
                                                          Container(
                                                            width: 50,
                                                            height: 50,
                                                            decoration:
                                                                BoxDecoration(
                                                              gradient:
                                                                  const LinearGradient(
                                                                begin:
                                                                    Alignment(
                                                                        0.707,
                                                                        -0.707),
                                                                end: Alignment(
                                                                    -0.707,
                                                                    0.707),
                                                                colors: [
                                                                  Color(
                                                                      0xFFD946EF),
                                                                  Color(
                                                                      0xFFEC4899),
                                                                ],
                                                              ),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: const Color(
                                                                          0xFFD946EF)
                                                                      .withOpacity(
                                                                          0.3),
                                                                  blurRadius: 8,
                                                                  offset:
                                                                      const Offset(
                                                                          0, 2),
                                                                ),
                                                              ],
                                                            ),
                                                            child: Center(
                                                              child: Text(
                                                                controller
                                                                        .taskAssigneesList[
                                                                            i][
                                                                            'name']
                                                                        ?.toString()
                                                                        .substring(
                                                                            0,
                                                                            1)
                                                                        .toUpperCase() ??
                                                                    'U',
                                                                style:
                                                                    const TextStyle(
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 10),
                                                          // User info
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                // Name and Role in one line
                                                                RichText(
                                                                  text:
                                                                      TextSpan(
                                                                    children: [
                                                                      TextSpan(
                                                                        text: controller.taskAssigneesList[i]['name']?.toString().capitalize ??
                                                                            '',
                                                                        style:
                                                                            const TextStyle(
                                                                          fontSize:
                                                                              14,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                          color:
                                                                              Color(0xFF2D3748),
                                                                        ),
                                                                      ),
                                                                      if (controller.taskAssigneesList[i]
                                                                              [
                                                                              'role'] !=
                                                                          null)
                                                                        TextSpan(
                                                                          text:
                                                                              ' (${controller.taskAssigneesList[i]['role']})',
                                                                          style:
                                                                              const TextStyle(
                                                                            fontSize:
                                                                                11,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                            color:
                                                                                Color(0xFFD946EF),
                                                                          ),
                                                                        ),
                                                                    ],
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    height: 6),
                                                                // Status and Sub-status in one row
                                                                Row(
                                                                  children: [
                                                                    // Status chip
                                                                    if (controller.taskAssigneesList[i]
                                                                            [
                                                                            'status'] !=
                                                                        null)
                                                                      Container(
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                8,
                                                                            vertical:
                                                                                4),
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          color: _getAssigneeStatusColor(controller
                                                                              .taskAssigneesList[i]['status']
                                                                              .toString()),
                                                                          borderRadius:
                                                                              BorderRadius.circular(6),
                                                                        ),
                                                                        child:
                                                                            Text(
                                                                          controller
                                                                              .taskAssigneesList[i]['status']
                                                                              .toString()
                                                                              .replaceAll('_', ' '),
                                                                          style:
                                                                              const TextStyle(
                                                                            fontSize:
                                                                                9,
                                                                            fontWeight:
                                                                                FontWeight.w700,
                                                                            color:
                                                                                Colors.white,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    // Sub-status with icon
                                                                    if (controller.taskAssigneesList[i]
                                                                            [
                                                                            'sub_status'] !=
                                                                        null)
                                                                      Padding(
                                                                        padding: const EdgeInsets
                                                                            .only(
                                                                            left:
                                                                                6),
                                                                        child:
                                                                            Row(
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          children: [
                                                                            Icon(
                                                                              (controller.taskAssigneesList[i]['sub_status'] == HomeOptions.OVERDUE.name || controller.taskAssigneesList[i]['sub_status'] == HomeOptions.DELAYED.name) ? Icons.warning_rounded : Icons.check_circle_rounded,
                                                                              size: 12,
                                                                              color: (controller.taskAssigneesList[i]['sub_status'] == HomeOptions.OVERDUE.name || controller.taskAssigneesList[i]['sub_status'] == HomeOptions.DELAYED.name) ? Colors.red.shade600 : Colors.green.shade600,
                                                                            ),
                                                                            const SizedBox(width: 4),
                                                                            Text(
                                                                              controller.taskAssigneesList[i]['sub_status'].toString(),
                                                                              style: TextStyle(
                                                                                fontSize: 11,
                                                                                fontWeight: FontWeight.w600,
                                                                                color: (controller.taskAssigneesList[i]['sub_status'] == HomeOptions.OVERDUE.name || controller.taskAssigneesList[i]['sub_status'] == HomeOptions.DELAYED.name) ? Colors.red.shade600 : Colors.green.shade600,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          // Remove button
                                                          if (controller
                                                                      .taskDetailStatus
                                                                      .value !=
                                                                  TaskStatus
                                                                      .COMPLETED
                                                                      .name &&
                                                              controller.taskAssigneesList[
                                                                          i][
                                                                      'status'] !=
                                                                  TaskStatus
                                                                      .COMPLETED
                                                                      .name)
                                                            GestureDetector(
                                                              onTap: () async {
                                                                if (controller
                                                                    .loadAssignRemoveApi) {
                                                                  return;
                                                                }

                                                                // Show confirmation dialog
                                                                showDialog(
                                                                  context:
                                                                      context,
                                                                  builder:
                                                                      (BuildContext
                                                                          context) {
                                                                    return Dialog(
                                                                      shape:
                                                                          RoundedRectangleBorder(
                                                                        borderRadius:
                                                                            BorderRadius.circular(20),
                                                                      ),
                                                                      child:
                                                                          Padding(
                                                                        padding: const EdgeInsets
                                                                            .all(
                                                                            24.0),
                                                                        child:
                                                                            Column(
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          children: [
                                                                            Container(
                                                                              width: 80,
                                                                              height: 80,
                                                                              decoration: BoxDecoration(
                                                                                gradient: const LinearGradient(
                                                                                  begin: Alignment(0.707, -0.707),
                                                                                  end: Alignment(-0.707, 0.707),
                                                                                  colors: [
                                                                                    Color(0xFFEF4444),
                                                                                    Color(0xFFDC2626),
                                                                                  ],
                                                                                ),
                                                                                shape: BoxShape.circle,
                                                                              ),
                                                                              child: const Icon(
                                                                                Icons.delete_outline_rounded,
                                                                                color: Colors.white,
                                                                                size: 40,
                                                                              ),
                                                                            ),
                                                                            const SizedBox(height: 24),
                                                                            Text(
                                                                              'Do you want to remove this member from the task?',
                                                                              style: MyStyles.medium14.copyWith(
                                                                                color: AppColor.titleText,
                                                                              ),
                                                                              textAlign: TextAlign.center,
                                                                            ),
                                                                            const SizedBox(height: 24),
                                                                            Row(
                                                                              children: [
                                                                                Expanded(
                                                                                  child: OutlinedButton(
                                                                                    onPressed: () {
                                                                                      Get.back();
                                                                                    },
                                                                                    style: OutlinedButton.styleFrom(
                                                                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                                                                      side: BorderSide(
                                                                                        color: AppColor.greyLightText.withOpacity(0.3),
                                                                                      ),
                                                                                      shape: RoundedRectangleBorder(
                                                                                        borderRadius: BorderRadius.circular(12),
                                                                                      ),
                                                                                    ),
                                                                                    child: Text(
                                                                                      'No',
                                                                                      style: MyStyles.semiBold14.copyWith(
                                                                                        color: AppColor.titleText,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                const SizedBox(width: 12),
                                                                                Expanded(
                                                                                  child: ElevatedButton(
                                                                                    onPressed: () {
                                                                                      Get.back();
                                                                                      controller.setRemovedIndex(i);
                                                                                      controller.taskRemoveAssignedUser(
                                                                                        int.parse(controller.taskAssigneesList[i]['user_id'].toString()),
                                                                                        controller.taskAssigneesList[i]['name'],
                                                                                        i,
                                                                                      );
                                                                                    },
                                                                                    style: ElevatedButton.styleFrom(
                                                                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                                                                      backgroundColor: Colors.transparent,
                                                                                      shadowColor: Colors.transparent,
                                                                                      shape: RoundedRectangleBorder(
                                                                                        borderRadius: BorderRadius.circular(12),
                                                                                      ),
                                                                                    ).copyWith(
                                                                                      backgroundColor: MaterialStateProperty.all(Colors.transparent),
                                                                                    ),
                                                                                    child: Ink(
                                                                                      decoration: BoxDecoration(
                                                                                        gradient: const LinearGradient(
                                                                                          begin: Alignment(0.707, -0.707),
                                                                                          end: Alignment(-0.707, 0.707),
                                                                                          colors: [
                                                                                            Color(0xFFEF4444),
                                                                                            Color(0xFFDC2626),
                                                                                          ],
                                                                                        ),
                                                                                        borderRadius: BorderRadius.circular(12),
                                                                                      ),
                                                                                      child: Container(
                                                                                        alignment: Alignment.center,
                                                                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                                                                        child: Text(
                                                                                          'Yes',
                                                                                          style: MyStyles.semiBold14.copyWith(
                                                                                            color: Colors.white,
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                                );
                                                              },
                                                              child: Container(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        10),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  gradient:
                                                                      const LinearGradient(
                                                                    begin: Alignment(
                                                                        0.707,
                                                                        -0.707),
                                                                    end: Alignment(
                                                                        -0.707,
                                                                        0.707),
                                                                    colors: [
                                                                      Color(
                                                                          0xFFEF4444),
                                                                      Color(
                                                                          0xFFDC2626),
                                                                    ],
                                                                  ),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              10),
                                                                  boxShadow: [
                                                                    BoxShadow(
                                                                      color: const Color(
                                                                              0xFFEF4444)
                                                                          .withOpacity(
                                                                              0.3),
                                                                      blurRadius:
                                                                          6,
                                                                      offset:
                                                                          const Offset(
                                                                              0,
                                                                              2),
                                                                    ),
                                                                  ],
                                                                ),
                                                                child: (controller
                                                                            .loadAssignRemoveApi &&
                                                                        i ==
                                                                            controller.removeIndex)
                                                                    ? const SizedBox(
                                                                        height:
                                                                            16,
                                                                        width:
                                                                            16,
                                                                        child:
                                                                            CircularProgressIndicator(
                                                                          color:
                                                                              Colors.white,
                                                                          strokeWidth:
                                                                              2,
                                                                        ),
                                                                      )
                                                                    : const Icon(
                                                                        Icons
                                                                            .close_rounded,
                                                                        color: Colors
                                                                            .white,
                                                                        size:
                                                                            16,
                                                                      ),
                                                              ),
                                                            ),
                                                          if (controller
                                                                      .taskDetailStatus
                                                                      .value ==
                                                                  TaskStatus
                                                                      .COMPLETED
                                                                      .name ||
                                                              controller.taskAssigneesList[
                                                                          i][
                                                                      'status'] ==
                                                                  TaskStatus
                                                                      .COMPLETED
                                                                      .name)
                                                            Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(10),
                                                              decoration:
                                                                  BoxDecoration(
                                                                gradient:
                                                                    const LinearGradient(
                                                                  begin:
                                                                      Alignment(
                                                                          0.707,
                                                                          -0.707),
                                                                  end: Alignment(
                                                                      -0.707,
                                                                      0.707),
                                                                  colors: [
                                                                    Color(
                                                                        0xFF22C55E),
                                                                    Color(
                                                                        0xFF16A34A),
                                                                  ],
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            10),
                                                              ),
                                                              child: const Icon(
                                                                Icons
                                                                    .check_rounded,
                                                                color: Colors
                                                                    .white,
                                                                size: 16,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ]),
                                            );
                                          });
                                        });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment(0.707, -0.707),
                                      end: Alignment(-0.707, 0.707),
                                      colors: [
                                        Color(0xFFD946EF),
                                        Color(0xFFEC4899),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFD946EF)
                                            .withOpacity(0.25),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Check if workflow task
                                      if (taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data
                                              ?.task
                                              ?.taskAssigneeType ==
                                          "workflow")
                                        Icon(
                                          Icons.account_tree_rounded,
                                          color: AppColor.white,
                                          size: 18,
                                        )
                                      else
                                        Icon(
                                          Icons.people_rounded,
                                          color: AppColor.white,
                                          size: 18,
                                        ),
                                      const SizedBox(width: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColor.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          // Show workflow steps count or assignees count
                                          taskDetailController
                                                      .taskDetailResponse
                                                      .value
                                                      .data
                                                      ?.task
                                                      ?.taskAssigneeType ==
                                                  "workflow"
                                              ? '${taskDetailController.workflowTaskDetail.value?.data?.workflow?.totalSteps ?? 0}'
                                              : '${taskDetailController.taskAssigneesList.length}',
                                          style: MyStyles.semiBold12.copyWith(
                                            color: AppColor.appPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        if (taskDetailController.taskDetailResponse.value.data!
                                .task_assign!.update_user !=
                            null)
                          RichText(
                              text: TextSpan(children: [
                            TextSpan(
                              text:
                                  "${taskDetailController.taskDetailResponse.value.data!.task_assign!.isModified! ? "Modified" : "Completed"} By: ",
                              style: MyStyles.medium12
                                  .copyWith(color: AppColor.appPrimary),
                            ),
                            TextSpan(
                              text: Globals.userName !=
                                      taskDetailController
                                          .taskDetailResponse
                                          .value
                                          .data!
                                          .task_assign!
                                          .update_user!
                                          .username
                                  ? taskDetailController
                                      .taskDetailResponse
                                      .value
                                      .data!
                                      .task_assign!
                                      .update_user!
                                      .name
                                  : "Me",
                              style: MyStyles.medium12
                                  .copyWith(color: AppColor.appPrimary),
                            )
                          ])),
                        if (controller.taskDetailStatus.value ==
                            TaskStatus.COMPLETED.name)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "${MyStrings.timeToComplete}: 0 Hours",
                              style: MyStyles.medium13.copyWith(
                                  color: AppColor.titleText.withOpacity(0.7)),
                            ),
                          ),
                        if (taskDetailController
                                    .taskDetailResponse.value.data!.task_type ==
                                TaskType.irregular.name &&
                            controller.taskDetailStatus.value !=
                                TaskStatus.COMPLETED.name)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "${MyStrings.timeToComplete}: ${_remainingTime}",
                              style: MyStyles.medium13.copyWith(
                                  color: AppColor.titleText.withOpacity(0.7)),
                            ),
                          ),
                        if (taskDetailController
                                .taskDetailResponse.value.data!.task_type ==
                            TaskType.irregular.name)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "${MyStrings.timeDuration} : ${Validator.getDurationDate(taskDetailController.taskDetailResponse.value.data!.task!.toTime!, taskDetailController.taskDetailResponse.value.data!.task!.fromTime!, DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(taskDetailController.taskDetailResponse.value.data!.taskDate!)), DateFormat('dd-MM-yyyy').format(taskDetailController.taskDetailResponse.value.data!.task!.endDate!))}",
                              style: MyStyles.medium13.copyWith(
                                  color: AppColor.appPrimary.withOpacity(0.8)),
                            ),
                          ),
                        const SizedBox(
                          height: 16,
                        ),
                        SelectableText(
                          taskDetailController.taskDetailResponse.value.data!
                                  .task!.taskName ??
                              "",
                          style: MyStyles.semiBold18.copyWith(
                              color: AppColor.titleText,
                              height: 1.3,
                              letterSpacing: -0.5),
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        ExpandableText(
                            taskDetailController.taskDetailResponse.value.data!
                                    .task!.taskDescription ??
                                "",
                            trimLines: 8),
                        const SizedBox(
                          height: 16,
                        ),
                        // Task Reporter Section
                        if (taskDetailController.taskDetailResponse.value.data
                                ?.task?.createdByUser !=
                            null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color:
                                    const Color(0xFF22C55E).withOpacity(0.15),
                                width: 1,
                              ),
                            ),
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Task Reporter: ',
                                    style: MyStyles.medium13.copyWith(
                                      color: const Color(0xFF16A34A),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text: (taskDetailController
                                                    .taskDetailResponse
                                                    .value
                                                    .data
                                                    ?.task
                                                    ?.createdByUser
                                                    ?.name
                                                    ?.capitalize ??
                                                'Unknown')
                                            .capitalize ??
                                        'Unknown',
                                    style: MyStyles.medium13.copyWith(
                                      color: const Color(0xFF2D3748),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text: () {
                                      String role = taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data
                                              ?.task
                                              ?.createdByUser
                                              ?.role
                                              ?.toString() ??
                                          '';
                                      return role.isNotEmpty ? ' ($role)' : '';
                                    }(),
                                    style: MyStyles.medium12.copyWith(
                                      color: const Color(0xFF718096),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(
                          height: 20,
                        ),
                        if (taskDetailController.taskDetailResponse.value.data!
                            .task!.taskImage!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'Attachments',
                              style: MyStyles.semiBold12.copyWith(
                                color: AppColor.greyText,
                              ),
                            ),
                          ),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (int i = 0;
                                i <
                                    taskDetailController.taskDetailResponse
                                        .value.data!.task!.taskImage!.length;
                                i++) ...[
                              (taskDetailController.taskDetailResponse.value
                                              .data!.task!.taskImage![i].images!
                                              .split(".")
                                              .last ==
                                          ImageType.png.name.toString() ||
                                      taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data!
                                              .task!
                                              .taskImage![i]
                                              .images!
                                              .split(".")
                                              .last ==
                                          ImageType.jpg.name.toString() ||
                                      taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data!
                                              .task!
                                              .taskImage![i]
                                              .images!
                                              .split(".")
                                              .last ==
                                          ImageType.jpeg.name.toString())
                                  ? TooltipWidget(
                                      width: 45,
                                      imgUrl: taskDetailController
                                          .taskDetailResponse
                                          .value
                                          .data!
                                          .task!
                                          .taskImage![i]
                                          .images!,
                                      isImg: true,
                                      onClick: () {
                                        showZoomImgDialogWidget(
                                          context,
                                          taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data!
                                              .task!
                                              .taskImage![i]
                                              .images!,
                                        );
                                      },
                                    )
                                  : TooltipWidget(
                                      width: 45,
                                      imgUrl: taskDetailController
                                          .taskDetailResponse
                                          .value
                                          .data!
                                          .task!
                                          .taskImage![i]
                                          .images!,
                                      isImg: false,
                                      onClick: () async {
                                        print(taskDetailController
                                            .taskDetailResponse
                                            .value
                                            .data!
                                            .task!
                                            .taskImage![i]
                                            .images!
                                            .toString());
                                        final Uri url = Uri.parse(
                                            taskDetailController
                                                .taskDetailResponse
                                                .value
                                                .data!
                                                .task!
                                                .taskImage![i]
                                                .images!
                                                .toString());
                                        try {
                                          await launchUrl(url,
                                              mode: LaunchMode
                                                  .externalApplication);
                                        } catch (e) {
                                          print(
                                              'Could not launch URL: ${url.toString()}, Error: $e');
                                          CustomToast.instance
                                              .showMsg('Could not open link');
                                        }
                                      },
                                    )
                            ]
                          ],
                        )
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Container(
                    alignment: Alignment.topLeft,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      MyStrings.comments,
                      style: MyStyles.semiBold16
                          .copyWith(color: AppColor.titleText, height: 1.3),
                    ),
                  ),
                  Divider(
                    color: Colors.black.withOpacity(0.15),
                    height: 1,
                    thickness: 1,
                  ),
                  Expanded(
                      child: ListView.builder(
                          itemCount: taskDetailController
                              .taskDetailResponse.value.data!.comment!.length,
                          itemBuilder: (context, i) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              margin: const EdgeInsets.only(
                                bottom: 1,
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey.withOpacity(0.1),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundColor: AppColor.appPrimary
                                            .withOpacity(0.1),
                                        child: Text(
                                          (taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data!
                                                  .comment![i]
                                                  .user
                                                  ?.name?[0]
                                                  .toUpperCase() ??
                                              "U"),
                                          style: MyStyles.semiBold14.copyWith(
                                              color: AppColor.appPrimary),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    taskDetailController
                                                            .taskDetailResponse
                                                            .value
                                                            .data!
                                                            .comment![i]
                                                            .user
                                                            ?.name!
                                                            .capitalize ??
                                                        "",
                                                    style: MyStyles.semiBold14
                                                        .copyWith(
                                                            color: AppColor
                                                                .titleText),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  "•",
                                                  style: MyStyles.medium12
                                                      .copyWith(
                                                          color: AppColor
                                                              .greyLightText),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  DateFormat(
                                                          'dd MMM, yyyy hh:mm a')
                                                      .format(
                                                          taskDetailController
                                                              .taskDetailResponse
                                                              .value
                                                              .data!
                                                              .comment![i]
                                                              .dateTime!),
                                                  style: MyStyles.medium12
                                                      .copyWith(
                                                          color: AppColor
                                                              .greyLightText),
                                                ),
                                              ],
                                            ),
                                            if (taskDetailController
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .comment![i]
                                                        .user
                                                        ?.role !=
                                                    null &&
                                                taskDetailController
                                                    .taskDetailResponse
                                                    .value
                                                    .data!
                                                    .comment![i]
                                                    .user!
                                                    .role!
                                                    .isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 2),
                                                child: Text(
                                                  taskDetailController
                                                          .taskDetailResponse
                                                          .value
                                                          .data!
                                                          .comment![i]
                                                          .user
                                                          ?.role ??
                                                      "",
                                                  style: MyStyles.medium10
                                                      .copyWith(
                                                          color: AppColor
                                                              .appPrimary),
                                                ),
                                              ),
                                            if (taskDetailController
                                                .taskDetailResponse
                                                .value
                                                .data!
                                                .comment![i]
                                                .commentDescription!
                                                .isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 6),
                                                child: Text(
                                                  taskDetailController
                                                          .taskDetailResponse
                                                          .value
                                                          .data!
                                                          .comment![i]
                                                          .commentDescription!
                                                          .capitalize ??
                                                      "",
                                                  style: MyStyles.medium14
                                                      .copyWith(
                                                          color: AppColor
                                                              .titleText),
                                                ),
                                              ),
                                            if (taskDetailController
                                                .taskDetailResponse
                                                .value
                                                .data!
                                                .comment![i]
                                                .commentAttachment!
                                                .isNotEmpty) ...[
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 8),
                                                child: Text(
                                                  'Attachments',
                                                  style: MyStyles.semiBold12
                                                      .copyWith(
                                                    color: AppColor.greyText,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 6),
                                                child: Wrap(
                                                  spacing: 4,
                                                  runSpacing: 4,
                                                  children: [
                                                    for (int index = 0;
                                                        index <
                                                            taskDetailController
                                                                .taskDetailResponse
                                                                .value
                                                                .data!
                                                                .comment![i]
                                                                .commentAttachment!
                                                                .length;
                                                        index++)
                                                      if (taskDetailController
                                                              .taskDetailResponse
                                                              .value
                                                              .data!
                                                              .comment![i]
                                                              .commentAttachment![
                                                                  index]
                                                              .commentAttachment !=
                                                          null)
                                                        (taskDetailController
                                                                        .taskDetailResponse
                                                                        .value!
                                                                        .data!
                                                                        .comment![
                                                                            i]
                                                                        .commentAttachment![
                                                                            index]
                                                                        .commentAttachment!
                                                                        .split(
                                                                            ".")
                                                                        .last
                                                                        .toLowerCase() ==
                                                                    ImageType
                                                                        .png
                                                                        .name
                                                                        .toString() ||
                                                                taskDetailController
                                                                        .taskDetailResponse
                                                                        .value!
                                                                        .data!
                                                                        .comment![
                                                                            i]
                                                                        .commentAttachment![
                                                                            index]
                                                                        .commentAttachment!
                                                                        .split(
                                                                            ".")
                                                                        .last
                                                                        .toLowerCase() ==
                                                                    ImageType
                                                                        .jpg
                                                                        .name
                                                                        .toString() ||
                                                                taskDetailController
                                                                        .taskDetailResponse
                                                                        .value!
                                                                        .data!
                                                                        .comment![
                                                                            i]
                                                                        .commentAttachment![
                                                                            index]
                                                                        .commentAttachment!
                                                                        .split(
                                                                            ".")
                                                                        .last
                                                                        .toLowerCase() ==
                                                                    ImageType
                                                                        .jpeg
                                                                        .name
                                                                        .toString())
                                                            ? TooltipWidget(
                                                                width: 45,
                                                                imgUrl: taskDetailController
                                                                    .taskDetailResponse
                                                                    .value!
                                                                    .data!
                                                                    .comment![i]
                                                                    .commentAttachment![
                                                                        index]
                                                                    .commentAttachment!,
                                                                isImg: true,
                                                                onClick: () {
                                                                  showZoomImgDialogWidget(
                                                                    context,
                                                                    taskDetailController
                                                                        .taskDetailResponse
                                                                        .value!
                                                                        .data!
                                                                        .comment![
                                                                            i]
                                                                        .commentAttachment![
                                                                            index]
                                                                        .commentAttachment!,
                                                                  );
                                                                },
                                                              )
                                                            : TooltipWidget(
                                                                width: 45,
                                                                imgUrl: taskDetailController
                                                                    .taskDetailResponse
                                                                    .value!
                                                                    .data!
                                                                    .comment![i]
                                                                    .commentAttachment![
                                                                        index]
                                                                    .commentAttachment!,
                                                                isImg: false,
                                                                onClick:
                                                                    () async {
                                                                  final Uri url = Uri.parse(taskDetailController
                                                                      .taskDetailResponse
                                                                      .value!
                                                                      .data!
                                                                      .comment![
                                                                          i]
                                                                      .commentAttachment![
                                                                          index]
                                                                      .commentAttachment!);
                                                                  try {
                                                                    await launchUrl(
                                                                        url,
                                                                        mode: LaunchMode
                                                                            .externalApplication);
                                                                  } catch (e) {
                                                                    print(
                                                                        'Could not launch URL: ${url.toString()}, Error: $e');
                                                                    CustomToast
                                                                        .instance
                                                                        .showMsg(
                                                                            'Could not open link');
                                                                  }
                                                                },
                                                              ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          })),
                  // Container(
                  //   width: double.infinity,
                  //   padding: EdgeInsets.zero,
                  //   margin: const EdgeInsets.symmetric(vertical: 0),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     mainAxisAlignment: MainAxisAlignment.start,
                  //     children: [
                  //       Wrap(
                  //         children: [
                  //           for (int i = 0;
                  //               i <
                  //                   taskDetailController.taskDetailResponse
                  //                       .value.data!.comment!.length;
                  //               i++) ...[
                  //             ]
                  //         ],
                  //       )
                  //     ],
                  //   ),
                  // )
                ],
              ),
            );
          }),
          floatingActionButton: controller.isStrictlyPastDate(
                  controller.taskDetailResponse.value.data?.taskDate ?? "")
              ? null
              : (taskDetailController.taskDetailResponse.value.data != null &&
                      controller.taskDetailResponse.value.data?.task_type ==
                          'irregular' &&
                      Globals.userType != UserType.manager.name &&
                      taskDetailController.taskDetailResponse.value.data!.task!
                          .locationStatus! &&
                      taskDetailController
                              .taskDetailResponse.value.data!.status !=
                          TaskStatus.COMPLETED.name &&
                      (Globals.isPrimary))
                  ? FloatingActionButton(
                      heroTag: 'location',
                      backgroundColor: AppColor.appPrimary,
                      onPressed: () {
                        showDialog(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: Text(
                                  MyStrings.punchInYourLocation,
                                  style: MyStyles.medium16
                                      .copyWith(color: AppColor.titleText),
                                  textAlign: TextAlign.center,
                                ),
                                actions: [
                                  GestureDetector(
                                      onTap: () {
                                        Get.back();
                                        getCurrentLocation()
                                            .then((value) async {
                                          if (taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data!
                                                  .locationStatus ==
                                              false) {
                                            await taskDetailController
                                                .taskLocationCreate(
                                                    taskDetailController
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .task_id
                                                        .toString(),
                                                    value.latitude.toString(),
                                                    value.longitude.toString());
                                          } else {
                                            await taskDetailController
                                                .taskLocationUpdate(
                                                    taskDetailController
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .task_id
                                                        .toString(),
                                                    value.latitude.toString(),
                                                    value.longitude.toString());
                                          }
                                        });
                                      },
                                      child: Text(
                                        "Yes",
                                        style: MyStyles.semiBold14.copyWith(
                                            color: AppColor.appPrimary),
                                      )),
                                  const SizedBox(
                                    width: 20,
                                  ),
                                  GestureDetector(
                                      onTap: () {
                                        Get.back();
                                      },
                                      child: Text(
                                        "No",
                                        style: MyStyles.semiBold14.copyWith(
                                            color: AppColor.appPrimary),
                                      )),
                                ],
                              );
                            });
                      },
                      child: SvgPicture.asset(
                        MySvg.map,
                        color: AppColor.white,
                      ),
                    )
                  : (taskDetailController.taskDetailResponse.value.data !=
                              null &&
                          taskDetailController.taskDetailStatus.value !=
                              TaskStatus.COMPLETED.name)
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Add Comment FAB
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    TextEditingController commentControlelr =
                                        TextEditingController();

                                    TextEditingController
                                        descriptionController =
                                        TextEditingController();

                                    showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        isDismissible: false,
                                        builder: (contetx) {
                                          return Padding(
                                            padding: EdgeInsets.only(
                                                bottom: MediaQuery.of(context)
                                                        .viewInsets
                                                        .bottom +
                                                    30),
                                            child: GetBuilder<
                                                    TaskDetailController>(
                                                builder: (taskController) {
                                              return CustomComment(
                                                  loadding: taskDetailController
                                                      .loadComment.value,
                                                  imageFileList: taskController
                                                      .imageFileList,
                                                  descriptionController:
                                                      descriptionController,
                                                  pickImageTap: () async {
                                                    showBottomSheetImageFile(
                                                        context, '',
                                                        onTapCamera: () async {
                                                      Navigator.of(context)
                                                          .pop();
                                                      await taskController
                                                          .pickCamera();
                                                    }, onTapeFile: () async {
                                                      Navigator.of(context)
                                                          .pop();
                                                      await taskController
                                                          .selectImages();
                                                    });
                                                  },
                                                  removeImageTap: (index) {
                                                    taskController.imageFileList
                                                        .removeAt(index);
                                                  },
                                                  addCommentTap: () async {
                                                    if (descriptionController
                                                            .text.isEmpty &&
                                                        taskController
                                                            .imageFileList
                                                            .isEmpty) {
                                                      setState(() {});
                                                      CustomToast.instance
                                                          .showMsg(MyStrings
                                                              .pleaseAddAndDescription);
                                                    } else {
                                                      if (taskController
                                                          .loadComment.value) {
                                                        return;
                                                      }
                                                      await taskController.commentCreate(
                                                          taskController
                                                              .imageFileList,
                                                          commentControlelr
                                                              .text,
                                                          descriptionController
                                                              .text,
                                                          taskController
                                                              .taskDetailResponse
                                                              .value
                                                              .data!
                                                              .task_id
                                                              .toString(),
                                                          taskController
                                                              .taskDetailResponse
                                                              .value
                                                              .data
                                                              ?.task_schedule_id
                                                              .toString());
                                                    }
                                                  });
                                            }),
                                          );
                                        });
                                    taskDetailController.update();
                                  },
                                  borderRadius: BorderRadius.circular(28),
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment(0.707, -0.707),
                                        end: Alignment(-0.707, 0.707),
                                        colors: [
                                          Color(0xFFD946EF),
                                          Color(0xFFEC4899),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFD946EF)
                                              .withOpacity(0.4),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.comment_outlined,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Complete Task FAB
                              if (!taskDetailController.isCreatedByMe.value)
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext context) {
                                          return Dialog(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Container(
                                              padding: const EdgeInsets.all(24),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                color: Colors.white,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            16),
                                                    decoration: BoxDecoration(
                                                      gradient:
                                                          const LinearGradient(
                                                        begin: Alignment(
                                                            0.707, -0.707),
                                                        end: Alignment(
                                                            -0.707, 0.707),
                                                        colors: [
                                                          Color(0xFFD946EF),
                                                          Color(0xFFEC4899),
                                                        ],
                                                      ),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(
                                                      Icons
                                                          .check_circle_outline,
                                                      color: Colors.white,
                                                      size: 48,
                                                    ),
                                                  ),
                                                  // const SizedBox(height: 20),
                                                  // Text(
                                                  //   'Complete Task?',
                                                  //   style: MyStyles.semiBold18
                                                  //       .copyWith(
                                                  //     color: AppColor.titleText,
                                                  //   ),
                                                  // ),
                                                  const SizedBox(height: 12),
                                                  Text(
                                                    'Are you sure you want to mark this task as completed?',
                                                    style: MyStyles.normal16
                                                        .copyWith(
                                                      color: AppColor
                                                          .greyLightText,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: OutlinedButton(
                                                          onPressed: () {
                                                            Get.back();
                                                          },
                                                          style: OutlinedButton
                                                              .styleFrom(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        12),
                                                            side: BorderSide(
                                                              color: AppColor
                                                                  .greyLightText
                                                                  .withOpacity(
                                                                      0.3),
                                                            ),
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                            ),
                                                          ),
                                                          child: Text(
                                                            'No',
                                                            style: MyStyles
                                                                .semiBold14
                                                                .copyWith(
                                                              color: AppColor
                                                                  .titleText,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Expanded(
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            gradient:
                                                                const LinearGradient(
                                                              begin: Alignment(
                                                                  0.707,
                                                                  -0.707),
                                                              end: Alignment(
                                                                  -0.707,
                                                                  0.707),
                                                              colors: [
                                                                Color(
                                                                    0xFFD946EF),
                                                                Color(
                                                                    0xFFEC4899),
                                                              ],
                                                            ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                          ),
                                                          child: ElevatedButton(
                                                            onPressed: () {
                                                              Get.back();
                                                              taskDetailController
                                                                  .statusUpdate(
                                                                      int.parse(
                                                                        taskDetailController
                                                                            .taskDetailResponse
                                                                            .value
                                                                            .data!
                                                                            .task_id
                                                                            .toString(),
                                                                      ),
                                                                      taskDetailController
                                                                          .taskDetailResponse
                                                                          .value
                                                                          .data!
                                                                          .task_schedule_id
                                                                          .toString(),
                                                                      status: TaskStatus
                                                                          .COMPLETED
                                                                          .name);
                                                            },
                                                            style:
                                                                ElevatedButton
                                                                    .styleFrom(
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                              shadowColor: Colors
                                                                  .transparent,
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          12),
                                                              shape:
                                                                  RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12),
                                                              ),
                                                            ),
                                                            child: Text(
                                                              'Yes',
                                                              style: MyStyles
                                                                  .semiBold14
                                                                  .copyWith(
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(28),
                                    child: Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment(0.707, -0.707),
                                          end: Alignment(-0.707, 0.707),
                                          colors: [
                                            Color(0xFFD946EF),
                                            Color(0xFFEC4899),
                                          ],
                                        ),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFD946EF)
                                                .withOpacity(0.4),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 26,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        )
                      : null,
          bottomNavigationBar: null);
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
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
        return Colors.grey.shade600;
    }
  }

  IconData _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'png':
      case 'jpg':
      case 'jpeg':
      case 'gif':
      case 'webp':
        return Icons.image_outlined;
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'doc':
      case 'docx':
        return Icons.description_outlined;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart_outlined;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow_outlined;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.folder_zip_outlined;
      case 'txt':
        return Icons.text_snippet_outlined;
      case 'mp4':
      case 'avi':
      case 'mov':
        return Icons.video_file_outlined;
      case 'mp3':
      case 'wav':
        return Icons.audio_file_outlined;
      default:
        return Icons.attach_file_rounded;
    }
  }

  Color _getAssigneeStatusColor(String status) {
    switch (status) {
      case 'COMPLETED':
        return Colors.green.shade600;
      case 'ONGOING':
      case 'IN_PROGRESS':
        return Colors.orange.shade600;
      case 'NOT_STARTED':
        return Colors.blue.shade600;
      case 'OVERDUE':
      case 'DELAYED':
        return Colors.red.shade600;
      case 'CLOSED':
        return Colors.grey.shade600;
      default:
        return AppColor.appPrimary;
    }
  }

  @override
  void dispose() {
    super.dispose();
    // Reset page to 1 when leaving detail screen
    taskDetailController.page = 1;
    if (taskDetailController.isCreatedByMe.value) {
      taskDetailController.getTaskData(createdBy: Globals.userId.toString());
    } else {
      taskDetailController.getTaskData();
    }
  }
}
