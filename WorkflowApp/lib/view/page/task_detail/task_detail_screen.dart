import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/model/response/task_detail/task_detail_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:lottie/lottie.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/svg.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_assign_widget.dart';
import 'package:opsifi_flutter/view/widget/custom_comment_widget.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:opsifi_flutter/view/widget/showImageFileBottomSheetWidget.dart';
import 'package:opsifi_flutter/view/widget/showImagedialog.dart';
import 'package:opsifi_flutter/view/widget/submission_history_widget.dart';
import 'package:opsifi_flutter/view/widget/toolTipImageWidget.dart';
import 'package:opsifi_flutter/view/widget/workflow_details_bottom_sheet.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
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
  bool _showMore = false; // Add state variable for see more functionality

  void getRemainingTime(DateTime endDate) {
    final DateTime now = DateTime.now();
    if (now.isAfter(endDate)) {
      setState(() {
        _remainingTime = "Time is up!";
      });
    } else {
      final Duration difference = endDate.difference(now);
      final int totalHours = difference.inHours;
      final int days = totalHours ~/ 24;
      final int hours = totalHours % 24;
      final int minutes = difference.inMinutes % 60;
      final int seconds = difference.inSeconds % 60;

      String formattedTime = "";
      if (days > 0) {
        formattedTime += "${days}d ";
      }
      if (hours > 0 || days > 0) {
        formattedTime += "${hours}h ";
      }
      formattedTime += "${minutes}m ${seconds}s";

      setState(() {
        _remainingTime = formattedTime.trim();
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
      taskDetailController.statusCalled.value = false;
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
                    children:
                        //  (!Validator.isGlobalUserInAssigneesList(
                        //         taskDetailController.taskAssigneesList ?? [],
                        //         taskDetailController
                        //             .workflowTaskDetail.value?.data?.workflowSteps,
                        //         taskDetailController.taskDetailResponse.value.data
                        //                 ?.task?.taskAssigneeType ==
                        //             "workflow")) &&
                        taskDetailController.taskDetailResponse.value.data
                                    ?.task_assign?.user_id
                                    .toString() !=
                                Globals.userId.toString()
                            // taskDetailController.isCreatedByMe.value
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
                                    controller.taskDetailResponse.value.data !=
                                                null &&
                                            controller.taskDetailResponse.value
                                                    .data!.status !=
                                                null
                                        ? controller.taskDetailResponse.value
                                            .data!.status
                                            .toString()
                                        : "",
                                    style: MyStyles.semiBold12
                                        .copyWith(color: AppColor.white),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                // Sub Status and Approve Status in Row
                                if (controller.taskDetailResponse.value.data !=
                                    null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Sub Status
                                      if (controller.taskDetailResponse.value
                                              .data!.subStatus !=
                                          null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color:
                                                (controller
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
                                                            HomeOptions
                                                                .DELAYED.name ||
                                                        controller
                                                                .taskDetailResponse
                                                                .value
                                                                .data!
                                                                .subStatus ==
                                                            'NOT_APPROVED')
                                                    ? AppColor.red
                                                        .withOpacity(0.1)
                                                    : Colors.green
                                                        .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            controller.taskDetailResponse.value
                                                .data!.subStatus!,
                                            style: MyStyles.semiBold12.copyWith(
                                              color:
                                                  (controller
                                                                  .taskDetailResponse
                                                                  .value
                                                                  .data!
                                                                  .subStatus ==
                                                              HomeOptions
                                                                  .OVERDUE
                                                                  .name ||
                                                          controller
                                                                  .taskDetailResponse
                                                                  .value
                                                                  .data!
                                                                  .subStatus ==
                                                              HomeOptions
                                                                  .DELAYED
                                                                  .name ||
                                                          controller
                                                                  .taskDetailResponse
                                                                  .value
                                                                  .data!
                                                                  .subStatus ==
                                                              'NOT_APPROVED')
                                                      ? AppColor.red
                                                      : Colors.green,
                                            ),
                                          ),
                                        ),
                                      // Spacing between badges
                                      if (controller.taskDetailResponse.value
                                                  .data!.subStatus !=
                                              null &&
                                          controller
                                                  .taskDetailResponse
                                                  .value
                                                  .data!
                                                  .task_assign
                                                  ?.approve_status !=
                                              null)
                                        const SizedBox(width: 4),
                                      // Approve Status
                                      if (controller
                                              .taskDetailResponse
                                              .value
                                              .data!
                                              .task_assign
                                              ?.approve_status !=
                                          null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _getApproveStatusColor(
                                                    controller
                                                            .taskDetailResponse
                                                            .value
                                                            .data!
                                                            .task_assign!
                                                            .approve_status ??
                                                        '')
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _getApproveStatusIcon(controller
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .task_assign!
                                                        .approve_status ??
                                                    ''),
                                                size: 12,
                                                color: _getApproveStatusColor(
                                                    controller
                                                            .taskDetailResponse
                                                            .value
                                                            .data!
                                                            .task_assign!
                                                            .approve_status ??
                                                        ''),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                controller
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .task_assign!
                                                        .approve_status ??
                                                    '',
                                                style: MyStyles.semiBold12
                                                    .copyWith(
                                                  color: _getApproveStatusColor(
                                                      controller
                                                              .taskDetailResponse
                                                              .value
                                                              .data!
                                                              .task_assign!
                                                              .approve_status ??
                                                          ''),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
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
                                    controller.taskDetailResponse.value.data !=
                                            null
                                        ? controller.taskDetailStatus.value
                                            .toString()
                                        : "",
                                    style: MyStyles.semiBold12
                                        .copyWith(color: AppColor.white),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                // Sub Status and Approve Status in Row
                                if (controller.taskDetailResponse.value.data !=
                                    null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Sub Status
                                      Builder(
                                        builder: (context) {
                                          String subStatus = Validator()
                                              .checkTaskDetailSubStatus(
                                                  controller.taskDetailResponse
                                                      .value.data!.task_assign!,
                                                  controller
                                                      .taskDetailResponse
                                                      .value
                                                      .data!
                                                      .taskAssignUser!);
                                          if (subStatus.isEmpty)
                                            return const SizedBox.shrink();
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color:
                                                  (subStatus ==
                                                              HomeOptions
                                                                  .OVERDUE
                                                                  .name ||
                                                          subStatus ==
                                                              HomeOptions
                                                                  .DELAYED
                                                                  .name ||
                                                          subStatus == ' ')
                                                      ? AppColor.red
                                                          .withOpacity(0.1)
                                                      : Colors.green
                                                          .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              subStatus,
                                              style:
                                                  MyStyles.semiBold12.copyWith(
                                                color:
                                                    (subStatus ==
                                                                HomeOptions
                                                                    .OVERDUE
                                                                    .name ||
                                                            subStatus ==
                                                                HomeOptions
                                                                    .DELAYED
                                                                    .name ||
                                                            subStatus ==
                                                                'NOT_APPROVED')
                                                        ? AppColor.red
                                                        : Colors.green,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      // Spacing between badges
                                      if (Validator()
                                              .checkTaskDetailSubStatus(
                                                  controller.taskDetailResponse
                                                      .value.data!.task_assign!,
                                                  controller
                                                      .taskDetailResponse
                                                      .value
                                                      .data!
                                                      .taskAssignUser!)
                                              .isNotEmpty &&
                                          controller
                                                  .taskDetailResponse
                                                  .value
                                                  .data!
                                                  .task_assign
                                                  ?.approve_status !=
                                              null)
                                        const SizedBox(width: 4),
                                      // Approve Status
                                      if (controller
                                              .taskDetailResponse
                                              .value
                                              .data!
                                              .task_assign
                                              ?.approve_status !=
                                          null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _getApproveStatusColor(
                                                    controller
                                                            .taskDetailResponse
                                                            .value
                                                            .data!
                                                            .task_assign!
                                                            .approve_status ??
                                                        '')
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _getApproveStatusIcon(controller
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .task_assign!
                                                        .approve_status ??
                                                    ''),
                                                size: 12,
                                                color: _getApproveStatusColor(
                                                    controller
                                                            .taskDetailResponse
                                                            .value
                                                            .data!
                                                            .task_assign!
                                                            .approve_status ??
                                                        ''),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                controller
                                                        .taskDetailResponse
                                                        .value
                                                        .data!
                                                        .task_assign!
                                                        .approve_status ??
                                                    '',
                                                style: MyStyles.semiBold12
                                                    .copyWith(
                                                  color: _getApproveStatusColor(
                                                      controller
                                                              .taskDetailResponse
                                                              .value
                                                              .data!
                                                              .task_assign!
                                                              .approve_status ??
                                                          ''),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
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
              child: SingleChildScrollView(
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
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Task Title on left
                                Expanded(
                                  child: SelectableText(
                                    taskDetailController.taskDetailResponse
                                            .value.data!.task!.taskName ??
                                        "",
                                    style: MyStyles.semiBold18.copyWith(
                                        color: AppColor.titleText,
                                        height: 1.4,
                                        letterSpacing: -0.5),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // if (Globals.isPrimary)
                                InkWell(
                                  onTap: () {
                                    // Check if it's a workflow task
                                    if (taskDetailController
                                            .taskDetailResponse
                                            .value
                                            .data
                                            ?.task
                                            ?.taskAssigneeType ==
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
                                                            BorderRadius
                                                                .circular(16),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withOpacity(
                                                                    0.04),
                                                            blurRadius: 10,
                                                            offset:
                                                                const Offset(
                                                                    0, 2),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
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
                                                                    blurRadius:
                                                                        8,
                                                                    offset:
                                                                        const Offset(
                                                                            0,
                                                                            2),
                                                                  ),
                                                                ],
                                                              ),
                                                              child: Center(
                                                                child: Text(
                                                                  controller
                                                                          .taskAssigneesList[
                                                                              i]
                                                                              [
                                                                              'name']
                                                                          ?.toString()
                                                                          .substring(
                                                                              0,
                                                                              1)
                                                                          .toUpperCase() ??
                                                                      'U',
                                                                  style:
                                                                      const TextStyle(
                                                                    fontSize:
                                                                        16,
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
                                                                        if (controller.taskAssigneesList[i]['role'] !=
                                                                            null)
                                                                          TextSpan(
                                                                            text:
                                                                                ' (${controller.taskAssigneesList[i]['role']})',
                                                                            style:
                                                                                const TextStyle(
                                                                              fontSize: 11,
                                                                              fontWeight: FontWeight.w600,
                                                                              color: Color(0xFFD946EF),
                                                                            ),
                                                                          ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                      height:
                                                                          6),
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
                                                                              horizontal: 8,
                                                                              vertical: 4),
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            color:
                                                                                _getAssigneeStatusColor(controller.taskAssigneesList[i]['status'].toString()),
                                                                            borderRadius:
                                                                                BorderRadius.circular(6),
                                                                          ),
                                                                          child:
                                                                              Text(
                                                                            controller.taskAssigneesList[i]['status'].toString().replaceAll('_',
                                                                                ' '),
                                                                            style:
                                                                                const TextStyle(
                                                                              fontSize: 9,
                                                                              fontWeight: FontWeight.w700,
                                                                              color: Colors.white,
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
                                                                              left: 6),
                                                                          child:
                                                                              Row(
                                                                            mainAxisSize:
                                                                                MainAxisSize.min,
                                                                            children: [
                                                                              Icon(
                                                                                (controller.taskAssigneesList[i]['sub_status'] == HomeOptions.OVERDUE.name || controller.taskAssigneesList[i]['sub_status'] == HomeOptions.DELAYED.name || controller.taskAssigneesList[i]['sub_status'] == 'NOT_APPROVED') ? Icons.warning_rounded : Icons.check_circle_rounded,
                                                                                size: 12,
                                                                                color: (controller.taskAssigneesList[i]['sub_status'] == HomeOptions.OVERDUE.name || controller.taskAssigneesList[i]['sub_status'] == HomeOptions.DELAYED.name || controller.taskAssigneesList[i]['sub_status'] == 'NOT_APPROVED') ? Colors.red.shade600 : Colors.green.shade600,
                                                                              ),
                                                                              const SizedBox(width: 4),
                                                                              Text(
                                                                                controller.taskAssigneesList[i]['sub_status'].toString(),
                                                                                style: TextStyle(
                                                                                  fontSize: 11,
                                                                                  fontWeight: FontWeight.w600,
                                                                                  color: (controller.taskAssigneesList[i]['sub_status'] == HomeOptions.OVERDUE.name || controller.taskAssigneesList[i]['sub_status'] == HomeOptions.DELAYED.name || controller.taskAssigneesList[i]['sub_status'] == 'NOT_APPROVED') ? Colors.red.shade600 : Colors.green.shade600,
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                    ],
                                                                  ),
                                                                  // Checklist indicator - below status badges
                                                                  // Show if checklist exists OR if task creator wants to add (and task not completed/upcoming/inreview)
                                                                  if ((controller.taskAssigneesList[i]['checklist'] != null &&
                                                                          (controller.taskAssigneesList[i]['checklist'] as List)
                                                                              .isNotEmpty) ||
                                                                      (controller.taskDetailResponse.value.data?.task?.createdBy.toString() == Globals.userId.toString() &&
                                                                          controller.taskAssigneesList[i]['status'] !=
                                                                              TaskStatus
                                                                                  .COMPLETED.name &&
                                                                          controller.taskAssigneesList[i]['status'] !=
                                                                              'UPCOMING' &&
                                                                          controller.taskAssigneesList[i]['status'] !=
                                                                              'INREVIEW'))
                                                                    Padding(
                                                                      padding: const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              6),
                                                                      child:
                                                                          GestureDetector(
                                                                        onTap:
                                                                            () {
                                                                          showDialog(
                                                                            context:
                                                                                context,
                                                                            builder:
                                                                                (context) {
                                                                              final checklist = controller.taskAssigneesList[i]['checklist'] as List? ?? [];
                                                                              final assigneeUserId = controller.taskAssigneesList[i]['user_id'];
                                                                              final assigneeStatus = controller.taskAssigneesList[i]['status'];

                                                                              // Check if current user is task creator
                                                                              final isTaskCreator = controller.taskDetailResponse.value.data?.task?.createdBy.toString() == Globals.userId.toString();

                                                                              // Can modify if task creator and assignee hasn't completed, upcoming, or in review
                                                                              final canModify = isTaskCreator && assigneeStatus != TaskStatus.COMPLETED.name && assigneeStatus != 'UPCOMING' && assigneeStatus != 'INREVIEW';

                                                                              return AlertDialog(
                                                                                title: Row(
                                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                  children: [
                                                                                    Text(
                                                                                      'Checklist',
                                                                                      style: MyStyles.semiBold14.copyWith(color: AppColor.titleText),
                                                                                    ),
                                                                                    // Add button for task creator
                                                                                    if (canModify)
                                                                                      InkWell(
                                                                                        onTap: () {
                                                                                          Navigator.pop(context);
                                                                                          _showAddChecklistDialogForAssignee(context, assigneeUserId, i);
                                                                                        },
                                                                                        child: Container(
                                                                                          padding: const EdgeInsets.all(4),
                                                                                          decoration: BoxDecoration(
                                                                                            color: const Color(0xFF6366F1).withOpacity(0.1),
                                                                                            borderRadius: BorderRadius.circular(4),
                                                                                          ),
                                                                                          child: const Icon(
                                                                                            Icons.add,
                                                                                            size: 18,
                                                                                            color: Color(0xFF6366F1),
                                                                                          ),
                                                                                        ),
                                                                                      ),
                                                                                  ],
                                                                                ),
                                                                                content: Container(
                                                                                  width: double.maxFinite,
                                                                                  child: checklist.isEmpty
                                                                                      ? Padding(
                                                                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                                                                          child: Text(
                                                                                            'No checklist yet. Tap + to add.',
                                                                                            style: MyStyles.medium12.copyWith(
                                                                                              color: AppColor.greyText,
                                                                                            ),
                                                                                            textAlign: TextAlign.center,
                                                                                          ),
                                                                                        )
                                                                                      : ListView.builder(
                                                                                          shrinkWrap: true,
                                                                                          itemCount: checklist.length,
                                                                                          itemBuilder: (context, index) {
                                                                                            final item = checklist[index];
                                                                                            final isCompleted = item['completed'] ?? false;
                                                                                            return Container(
                                                                                              margin: const EdgeInsets.only(bottom: 6),
                                                                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                                                              decoration: BoxDecoration(
                                                                                                color: isCompleted ? Colors.green.shade50 : Colors.grey.shade50,
                                                                                                borderRadius: BorderRadius.circular(6),
                                                                                                border: Border.all(
                                                                                                  color: isCompleted ? Colors.green.shade200 : Colors.grey.shade300,
                                                                                                  width: 1,
                                                                                                ),
                                                                                              ),
                                                                                              child: Row(
                                                                                                children: [
                                                                                                  Icon(
                                                                                                    isCompleted ? Icons.check_circle : Icons.circle_outlined,
                                                                                                    size: 16,
                                                                                                    color: isCompleted ? Colors.green.shade600 : Colors.grey.shade400,
                                                                                                  ),
                                                                                                  const SizedBox(width: 8),
                                                                                                  Expanded(
                                                                                                    child: Text(
                                                                                                      item['name'] ?? '',
                                                                                                      style: MyStyles.medium12.copyWith(
                                                                                                        color: AppColor.titleText,
                                                                                                        decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                                                                                                      ),
                                                                                                    ),
                                                                                                  ),
                                                                                                  // Edit and delete buttons for task creator on incomplete items
                                                                                                  if (canModify && !isCompleted) ...[
                                                                                                    const SizedBox(width: 8),
                                                                                                    // Edit button
                                                                                                    InkWell(
                                                                                                      onTap: () {
                                                                                                        Navigator.pop(context);
                                                                                                        _showEditChecklistDialogForAssignee(context, item, assigneeUserId, i);
                                                                                                      },
                                                                                                      child: Container(
                                                                                                        padding: const EdgeInsets.all(4),
                                                                                                        child: Icon(
                                                                                                          Icons.edit_outlined,
                                                                                                          size: 16,
                                                                                                          color: const Color(0xFF6366F1).withOpacity(0.7),
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                    // Delete button
                                                                                                    InkWell(
                                                                                                      onTap: () {
                                                                                                        Navigator.pop(context);
                                                                                                        _showDeleteChecklistDialogForAssignee(context, item, assigneeUserId, i);
                                                                                                      },
                                                                                                      child: Container(
                                                                                                        padding: const EdgeInsets.all(4),
                                                                                                        child: Icon(
                                                                                                          Icons.delete_outline,
                                                                                                          size: 16,
                                                                                                          color: Colors.red.withOpacity(0.7),
                                                                                                        ),
                                                                                                      ),
                                                                                                    ),
                                                                                                  ],
                                                                                                ],
                                                                                              ),
                                                                                            );
                                                                                          },
                                                                                        ),
                                                                                ),
                                                                                actions: [
                                                                                  TextButton(
                                                                                    onPressed: () => Navigator.pop(context),
                                                                                    child: Text('Close', style: MyStyles.medium12.copyWith(color: AppColor.appPrimary)),
                                                                                  ),
                                                                                ],
                                                                              );
                                                                            },
                                                                          );
                                                                        },
                                                                        child:
                                                                            RichText(
                                                                          text:
                                                                              TextSpan(
                                                                            children: [
                                                                              TextSpan(
                                                                                text: 'Checklist: ',
                                                                                style: MyStyles.medium12.copyWith(
                                                                                  color: AppColor.appPrimary,
                                                                                  fontWeight: FontWeight.w600,
                                                                                ),
                                                                              ),
                                                                              TextSpan(
                                                                                text: controller.taskAssigneesList[i]['checklist'] != null && (controller.taskAssigneesList[i]['checklist'] as List).isNotEmpty ? '${(controller.taskAssigneesList[i]['checklist'] as List).where((item) => item['completed'] == true).length} of ${(controller.taskAssigneesList[i]['checklist'] as List).length} completed' : '0 of 0 completed',
                                                                                style: MyStyles.medium10.copyWith(
                                                                                  color: const Color(0xFF718096),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ),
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
                                                                onTap:
                                                                    () async {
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
                                                                child:
                                                                    Container(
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
                                                                        BorderRadius.circular(
                                                                            10),
                                                                    boxShadow: [
                                                                      BoxShadow(
                                                                        color: const Color(0xFFEF4444)
                                                                            .withOpacity(0.3),
                                                                        blurRadius:
                                                                            6,
                                                                        offset: const Offset(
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
                                                                          color:
                                                                              Colors.white,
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
                                                              Row(
                                                                children: [
                                                                  // Show Reopen button if isCreatedByMe is true and task status is COMPLETED and task_type is irregular
                                                                  if (controller
                                                                              .taskDetailResponse
                                                                              .value
                                                                              ?.data
                                                                              ?.task
                                                                              ?.createdBy
                                                                              .toString() ==
                                                                          Globals
                                                                              .userId
                                                                              .toString() &&
                                                                      controller.taskAssigneesList[i]
                                                                              [
                                                                              'status'] ==
                                                                          TaskStatus
                                                                              .COMPLETED
                                                                              .name &&
                                                                      controller
                                                                              .taskDetailResponse
                                                                              .value
                                                                              .data!
                                                                              .task_type ==
                                                                          TaskType
                                                                              .irregular
                                                                              .name)
                                                                    GestureDetector(
                                                                      onTap:
                                                                          () async {
                                                                        if (controller
                                                                            .loadReopenApi) {
                                                                          return;
                                                                        }

                                                                        // Show confirmation dialog
                                                                        showDialog(
                                                                          context:
                                                                              context,
                                                                          builder:
                                                                              (BuildContext context) {
                                                                            return Dialog(
                                                                              shape: RoundedRectangleBorder(
                                                                                borderRadius: BorderRadius.circular(20),
                                                                              ),
                                                                              child: Padding(
                                                                                padding: const EdgeInsets.all(24.0),
                                                                                child: Column(
                                                                                  mainAxisSize: MainAxisSize.min,
                                                                                  children: [
                                                                                    Container(
                                                                                      width: 80,
                                                                                      height: 80,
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
                                                                                      ),
                                                                                      child: const Icon(
                                                                                        Icons.refresh_rounded,
                                                                                        color: Colors.white,
                                                                                        size: 40,
                                                                                      ),
                                                                                    ),
                                                                                    const SizedBox(height: 24),
                                                                                    Text(
                                                                                      'Do you want to reopen this task for ${controller.taskAssigneesList[i]['name']?.toString() ?? 'this member'}?',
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
                                                                                              controller.setReopenIndex(i);
                                                                                              controller.taskReopen(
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
                                                                                                    Color(0xFFD946EF),
                                                                                                    Color(0xFFEC4899),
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
                                                                      child:
                                                                          Container(
                                                                        padding: const EdgeInsets
                                                                            .all(
                                                                            10),
                                                                        decoration:
                                                                            BoxDecoration(
                                                                          gradient:
                                                                              const LinearGradient(
                                                                            begin:
                                                                                Alignment(0.707, -0.707),
                                                                            end:
                                                                                Alignment(-0.707, 0.707),
                                                                            colors: [
                                                                              Color(0xFFD946EF),
                                                                              Color(0xFFEC4899),
                                                                            ],
                                                                          ),
                                                                          borderRadius:
                                                                              BorderRadius.circular(10),
                                                                          boxShadow: [
                                                                            BoxShadow(
                                                                              color: const Color(0xFFD946EF).withOpacity(0.3),
                                                                              blurRadius: 6,
                                                                              offset: const Offset(0, 2),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        child: (controller.loadReopenApi &&
                                                                                i == controller.reopenIndex)
                                                                            ? const SizedBox(
                                                                                height: 16,
                                                                                width: 16,
                                                                                child: CircularProgressIndicator(
                                                                                  color: Colors.white,
                                                                                  strokeWidth: 2,
                                                                                ),
                                                                              )
                                                                            : const Icon(
                                                                                Icons.refresh_rounded,
                                                                                color: Colors.white,
                                                                                size: 16,
                                                                              ),
                                                                      ),
                                                                    ),
                                                                  if (controller
                                                                          .isCreatedByMe
                                                                          .value &&
                                                                      controller.taskAssigneesList[i]
                                                                              [
                                                                              'status'] ==
                                                                          TaskStatus
                                                                              .COMPLETED
                                                                              .name &&
                                                                      controller
                                                                              .taskDetailResponse
                                                                              .value
                                                                              .data!
                                                                              .task_type ==
                                                                          TaskType
                                                                              .irregular
                                                                              .name)
                                                                    const SizedBox(
                                                                        width:
                                                                            8),
                                                                  Container(
                                                                      // padding:
                                                                      //     const EdgeInsets
                                                                      //         .all(
                                                                      //         10),
                                                                      // decoration:
                                                                      //     BoxDecoration(
                                                                      //   gradient:
                                                                      //       const LinearGradient(
                                                                      //     begin: Alignment(
                                                                      //         0.707,
                                                                      //         -0.707),
                                                                      //     end: Alignment(
                                                                      //         -0.707,
                                                                      //         0.707),
                                                                      //     colors: [
                                                                      //       Color(
                                                                      //           0xFF22C55E),
                                                                      //       Color(
                                                                      //           0xFF16A34A),
                                                                      //     ],
                                                                      //   ),
                                                                      //   borderRadius:
                                                                      //       BorderRadius.circular(
                                                                      //           10),
                                                                      // ),
                                                                      // child:
                                                                      //     const Icon(
                                                                      //   Icons
                                                                      //       .check_rounded,
                                                                      //   color: Colors
                                                                      //       .white,
                                                                      //   size: 16,
                                                                      // ),
                                                                      ),
                                                                ],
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
                          const SizedBox(height: 8),

                          // Description Label
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Description:',
                              style: MyStyles.semiBold12.copyWith(
                                color: AppColor.greyText,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Description - Show 4 lines initially with HTML rendering
                          Html(
                            data: preprocessHtmlForFlutter(
                              taskDetailController.taskDetailResponse.value
                                  .data!.task!.taskDescription,
                            ),
                            style: {
                              "*": Style(
                                fontSize: FontSize(14),
                                color: AppColor.titleText.withOpacity(0.8),
                                lineHeight: LineHeight(1.5),
                                maxLines: _showMore ? null : 4,
                                textOverflow:
                                    _showMore ? null : TextOverflow.ellipsis,
                              ),
                            },
                          ),
                          const SizedBox(height: 12),

                          // See More Button - Show when collapsed
                          if (!_showMore)
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _showMore = true;
                                });
                              },
                              child: Row(
                                children: [
                                  Text(
                                    'See More',
                                    style: MyStyles.semiBold14.copyWith(
                                      color: AppColor.appPrimary,
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_down,
                                    color: AppColor.appPrimary,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),

                          // Expandable Section - Show when _showMore is true
                          if (_showMore) ...[
                            const SizedBox(height: 16),

                            // Start Date Time
                            if (taskDetailController
                                    .taskDetailResponse.value.data!.task_type ==
                                TaskType.irregular.name) ...[
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Start Date Time: ',
                                      style: MyStyles.semiBold12.copyWith(
                                        color: AppColor.greyText,
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          '${DateFormat('dd MMM, yyyy').format(taskDetailController.taskDetailResponse.value.data!.task!.startDate!)}${taskDetailController.taskDetailResponse.value.data!.task!.fromTime != null ? " ${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskDetailController.taskDetailResponse.value.data!.task!.fromTime!))}" : ""}',
                                      style: MyStyles.semiBold12.copyWith(
                                        color: AppColor.titleText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),

                              // End Date Time
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'End Date Time: ',
                                      style: MyStyles.semiBold12.copyWith(
                                        color: AppColor.greyText,
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          '${DateFormat('dd MMM, yyyy').format(taskDetailController.taskDetailResponse.value.data!.task!.endDate!)}${taskDetailController.taskDetailResponse.value.data!.task!.toTime != null ? " ${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskDetailController.taskDetailResponse.value.data!.task!.toTime!))}" : ""}',
                                      style: MyStyles.semiBold12.copyWith(
                                        color: AppColor.titleText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                            ] else ...[
                              // For Regular tasks
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Date: ',
                                      style: MyStyles.semiBold12.copyWith(
                                        color: AppColor.greyText,
                                      ),
                                    ),
                                    TextSpan(
                                      text: DateFormat('dd MMM, yyyy').format(
                                          DateFormat("yyyy-MM-dd").parse(
                                              taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data!
                                                  .taskDate!)),
                                      style: MyStyles.semiBold12.copyWith(
                                        color: AppColor.titleText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Time Range
                              if (taskDetailController.taskDetailResponse.value
                                      .data!.task!.fromTime !=
                                  null) ...[
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Time: ',
                                        style: MyStyles.semiBold12.copyWith(
                                          color: AppColor.greyText,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskDetailController.taskDetailResponse.value.data!.task!.fromTime!))} - ${taskDetailController.taskDetailResponse.value.data!.task!.toTime != null ? DateFormat('hh:mm a').format(DateFormat('hh:mm').parse(taskDetailController.taskDetailResponse.value.data!.task!.toTime!)) : ""}',
                                        style: MyStyles.semiBold12.copyWith(
                                          color: AppColor.titleText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ],

                            // Remaining Time (for irregular and incomplete tasks)
                            if (taskDetailController.taskDetailResponse.value
                                        .data!.task_type ==
                                    TaskType.irregular.name &&
                                controller.taskDetailStatus.value !=
                                    TaskStatus.COMPLETED.name)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Text(
                                  "Remaining Time: ${_remainingTime.isEmpty ? '0 Hours' : _remainingTime}",
                                  style: MyStyles.semiBold12
                                      .copyWith(color: AppColor.titleText),
                                ),
                              ),

                            // Total Task Duration (for irregular tasks)
                            if (taskDetailController
                                    .taskDetailResponse.value.data!.task_type ==
                                TaskType.irregular.name)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Text(
                                  "Total Task Duration: ${Validator.getDurationDate(taskDetailController.taskDetailResponse.value.data!.task!.toTime!, taskDetailController.taskDetailResponse.value.data!.task!.fromTime!, DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(taskDetailController.taskDetailResponse.value.data!.taskDate!)), DateFormat('dd-MM-yyyy').format(taskDetailController.taskDetailResponse.value.data!.task!.endDate!))}",
                                  style: MyStyles.semiBold12
                                      .copyWith(color: AppColor.titleText),
                                ),
                              ),

                            // Task Reporter
                            if (taskDetailController.taskDetailResponse.value
                                    .data?.task?.createdByUser !=
                                null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.person_outline_rounded,
                                      size: 16,
                                      color: AppColor.appPrimary,
                                    ),
                                    const SizedBox(width: 6),
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                            text: 'Task Reporter: ',
                                            style: MyStyles.medium12.copyWith(
                                              color: AppColor.appPrimary,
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
                                            style: MyStyles.medium12.copyWith(
                                              color: AppColor.titleText,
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
                                              return role.isNotEmpty
                                                  ? ' ($role)'
                                                  : '';
                                            }(),
                                            style: MyStyles.medium12.copyWith(
                                              color: AppColor.appPrimary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // See Less Button - Show at bottom when expanded
                            const SizedBox(height: 12),
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _showMore = false;
                                });
                              },
                              child: Row(
                                children: [
                                  Text(
                                    'See Less',
                                    style: MyStyles.semiBold14.copyWith(
                                      color: AppColor.appPrimary,
                                    ),
                                  ),
                                  Icon(
                                    Icons.keyboard_arrow_up,
                                    color: AppColor.appPrimary,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),

                          // Modified/Completed By info
                          if (taskDetailController.taskDetailResponse.value
                                  .data!.task_assign!.update_user !=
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
                          if (taskDetailController.taskDetailResponse.value
                                  .data!.task_assign!.update_user !=
                              null)
                            const SizedBox(height: 16),

                          // Checklist Section (Collapsible) - Show for assigned user OR task creator
                          if (taskDetailController.taskDetailResponse.value.data?.task_assign !=
                                  null &&
                              (taskDetailController.taskDetailResponse.value.data!.task_assign!.checklist != null &&
                                      taskDetailController
                                          .taskDetailResponse
                                          .value
                                          .data!
                                          .task_assign!
                                          .checklist!
                                          .isNotEmpty ||
                                  // Show for task creator even if checklist is empty/null (to allow adding)
                                  // Only if task is not completed, upcoming, or in review
                                  (taskDetailController.taskDetailResponse.value.data?.task?.createdBy.toString() ==
                                          Globals.userId.toString() &&
                                      taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data
                                              ?.task_assign
                                              ?.status !=
                                          TaskStatus.COMPLETED.name &&
                                      taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data
                                              ?.task_assign
                                              ?.status !=
                                          'UPCOMING' &&
                                      taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data
                                              ?.task_assign
                                              ?.status !=
                                          'INREVIEW')) &&
                              // Show if user is assigned OR is the task creator
                              (taskDetailController.taskDetailResponse.value.data?.task_assign?.user_id.toString() ==
                                      Globals.userId.toString() ||
                                  taskDetailController.taskDetailResponse.value.data?.task?.createdBy.toString() == Globals.userId.toString()))
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 0),
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFF6366F1).withOpacity(0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color:
                                      const Color(0xFF6366F1).withOpacity(0.15),
                                  width: 1,
                                ),
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                  dividerColor: Colors.transparent,
                                ),
                                child: ExpansionTile(
                                  tilePadding:
                                      const EdgeInsets.symmetric(vertical: 0),
                                  childrenPadding:
                                      const EdgeInsets.only(top: 8),
                                  initiallyExpanded: true,
                                  dense: true,
                                  visualDensity: VisualDensity.compact,
                                  title: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text: 'Checklist: ',
                                                style:
                                                    MyStyles.medium13.copyWith(
                                                  color: AppColor.appPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              TextSpan(
                                                text: taskDetailController
                                                            .taskDetailResponse
                                                            .value
                                                            .data!
                                                            .task_assign!
                                                            .checklist !=
                                                        null
                                                    ? '${taskDetailController.taskDetailResponse.value.data!.task_assign!.checklist!.where((item) => item.completed ?? false).length} of ${taskDetailController.taskDetailResponse.value.data!.task_assign!.checklist!.length} completed'
                                                    : '0 of 0 completed',
                                                style:
                                                    MyStyles.medium12.copyWith(
                                                  color:
                                                      const Color(0xFF718096),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Add button - only show for task creator and if task not completed, closed, upcoming, or in review
                                      if (taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data
                                                  ?.task
                                                  ?.createdBy
                                                  .toString() ==
                                              Globals.userId.toString() &&
                                          taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data
                                                  ?.task_assign
                                                  ?.status !=
                                              'COMPLETED' &&
                                          taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data
                                                  ?.task_assign
                                                  ?.status !=
                                              'CLOSED' &&
                                          taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data
                                                  ?.task_assign
                                                  ?.status !=
                                              'UPCOMING' &&
                                          taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data
                                                  ?.task_assign
                                                  ?.status !=
                                              'INREVIEW')
                                        InkWell(
                                          onTap: () {
                                            _showAddChecklistDialog(context);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF6366F1)
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Icon(
                                              Icons.add,
                                              size: 18,
                                              color: Color(0xFF6366F1),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  children: (taskDetailController
                                                  .taskDetailResponse
                                                  .value
                                                  .data!
                                                  .task_assign!
                                                  .checklist ==
                                              null ||
                                          taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data!
                                              .task_assign!
                                              .checklist!
                                              .isEmpty)
                                      ? [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 12),
                                            child: Text(
                                              'No checklist yet. Tap + to add.',
                                              style: MyStyles.medium12.copyWith(
                                                color: AppColor.greyText,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          )
                                        ]
                                      : taskDetailController.taskDetailResponse
                                          .value.data!.task_assign!.checklist!
                                          .map((checklistItem) {
                                          final itemName =
                                              checklistItem.name ?? '';
                                          final isCompleted =
                                              checklistItem.completed ?? false;
                                          final taskAssignStatus =
                                              taskDetailController
                                                      .taskDetailResponse
                                                      .value
                                                      .data!
                                                      .task_assign!
                                                      .status ??
                                                  '';

                                          // Check if current user is the task creator
                                          final isTaskCreator =
                                              taskDetailController
                                                      .taskDetailResponse
                                                      .value
                                                      .data
                                                      ?.task
                                                      ?.createdBy
                                                      .toString() ==
                                                  Globals.userId.toString();

                                          // Check if current user is assigned to the task
                                          final isAssignedUser =
                                              taskDetailController
                                                      .taskDetailResponse
                                                      .value
                                                      .data
                                                      ?.task_assign
                                                      ?.user_id
                                                      .toString() ==
                                                  Globals.userId.toString();

                                          // Only allow editing if task_assign status is not completed, closed, upcoming, or in review
                                          final canEdit = taskAssignStatus !=
                                                  'COMPLETED' &&
                                              taskAssignStatus != 'CLOSED' &&
                                              taskAssignStatus != 'UPCOMING' &&
                                              taskAssignStatus != 'INREVIEW';

                                          // Task creator can edit/delete, assigned user can only toggle
                                          final canModify =
                                              isTaskCreator && canEdit;
                                          final canToggle =
                                              isAssignedUser && canEdit;

                                          return Container(
                                            margin: const EdgeInsets.only(
                                                bottom: 6),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isCompleted
                                                  ? Colors.green.shade50
                                                  : Colors.grey.shade50,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: isCompleted
                                                    ? Colors.green.shade200
                                                    : Colors.grey.shade300,
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Transform.scale(
                                                  scale: 0.85,
                                                  child: Checkbox(
                                                    value: isCompleted,
                                                    onChanged: canToggle
                                                        ? (bool? value) async {
                                                            if (value != null) {
                                                              final updatedChecklist =
                                                                  taskDetailController
                                                                      .taskDetailResponse
                                                                      .value
                                                                      .data!
                                                                      .task_assign!
                                                                      .checklist!
                                                                      .map(
                                                                          (item) {
                                                                return {
                                                                  'name':
                                                                      item.name,
                                                                  'completed': item
                                                                              .name ==
                                                                          itemName
                                                                      ? value
                                                                      : (item.completed ??
                                                                          false),
                                                                };
                                                              }).toList();

                                                              await taskDetailController
                                                                  .updateChecklist(
                                                                taskId: taskDetailController
                                                                        .taskDetailResponse
                                                                        .value
                                                                        .data
                                                                        ?.task_id ??
                                                                    '',
                                                                taskScheduleId: taskDetailController
                                                                        .taskDetailResponse
                                                                        .value
                                                                        .data
                                                                        ?.task_schedule_id
                                                                        .toString() ??
                                                                    '',
                                                                userId: int.tryParse(Globals
                                                                        .userId
                                                                        .toString()) ??
                                                                    0,
                                                                checklist:
                                                                    updatedChecklist,
                                                              );
                                                            }
                                                          }
                                                        : null,
                                                    activeColor:
                                                        Colors.green.shade600,
                                                    materialTapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    itemName,
                                                    style: MyStyles.medium12
                                                        .copyWith(
                                                      color: AppColor.titleText,
                                                      decoration: isCompleted
                                                          ? TextDecoration
                                                              .lineThrough
                                                          : TextDecoration.none,
                                                      decorationColor:
                                                          Colors.grey.shade600,
                                                    ),
                                                  ),
                                                ),
                                                if (isCompleted)
                                                  Icon(
                                                    Icons.check_circle,
                                                    color:
                                                        Colors.green.shade600,
                                                    size: 16,
                                                  ),
                                                // Edit and Delete buttons - only for task creator and not completed items
                                                if (canModify &&
                                                    !isCompleted) ...[
                                                  const SizedBox(width: 8),
                                                  // Edit button
                                                  InkWell(
                                                    onTap: () {
                                                      _showEditChecklistDialog(
                                                          context,
                                                          checklistItem);
                                                    },
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              4),
                                                      child: Icon(
                                                        Icons.edit_outlined,
                                                        size: 16,
                                                        color: const Color(
                                                                0xFF6366F1)
                                                            .withOpacity(0.7),
                                                      ),
                                                    ),
                                                  ),
                                                  // Delete button
                                                  InkWell(
                                                    onTap: () {
                                                      _showDeleteChecklistDialog(
                                                          context,
                                                          checklistItem);
                                                    },
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              4),
                                                      child: Icon(
                                                        Icons.delete_outline,
                                                        size: 16,
                                                        color: Colors.red
                                                            .withOpacity(0.7),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                ),
                              ),
                            ),
                          if (taskDetailController.taskDetailResponse.value.data
                                      ?.task_assign !=
                                  null &&
                              taskDetailController.taskDetailResponse.value
                                      .data!.task_assign!.checklist !=
                                  null &&
                              taskDetailController.taskDetailResponse.value
                                  .data!.task_assign!.checklist!.isNotEmpty)
                            const SizedBox(
                              height: 12,
                            ),

                          // Under Review Banner - Below Checklist
                          if (taskDetailController.isTaskInReview())
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF3B82F6),
                                    Color(0xFF2563EB),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF3B82F6)
                                        .withOpacity(0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.hourglass_empty_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Under Review',
                                          style: MyStyles.semiBold14.copyWith(
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Your task validation is being reviewed',
                                          style: MyStyles.medium12.copyWith(
                                            color:
                                                Colors.white.withOpacity(0.9),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Rejected Validation Banner - Below Checklist
                          if (taskDetailController.isTaskRejected())
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFEF4444),
                                    Color(0xFFDC2626),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFEF4444)
                                        .withOpacity(0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.cancel_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Validation Not Approved',
                                          style: MyStyles.semiBold14.copyWith(
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Please resubmit the not approved items',
                                          style: MyStyles.medium12.copyWith(
                                            color:
                                                Colors.white.withOpacity(0.9),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          if (taskDetailController.taskDetailResponse.value
                              .data!.task!.taskImage!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4, bottom: 4),
                              child: Text(
                                'Attachments',
                                style: MyStyles.semiBold12.copyWith(
                                  color: AppColor.greyText,
                                ),
                              ),
                            ),
                          Wrap(
                            spacing: 2,
                            runSpacing: 2,
                            children: [
                              for (int i = 0;
                                  i <
                                      taskDetailController.taskDetailResponse
                                          .value.data!.task!.taskImage!.length;
                                  i++) ...[
                                (taskDetailController
                                                .taskDetailResponse
                                                .value
                                                .data!
                                                .task!
                                                .taskImage![i]
                                                .images!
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
                    // Add Submission History Widget if approve_status is not null
                    if (taskDetailController.taskDetailResponse.value.data
                                ?.task_assign?.approve_status !=
                            null &&
                        taskDetailController.reviewData.value != null &&
                        taskDetailController.reviewData.value?['comment'] !=
                            null &&
                        (taskDetailController.reviewData.value?['comment']
                                as List)
                            .isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SubmissionHistoryWidget(
                          comments: List<Map<String, dynamic>>.from(
                              taskDetailController
                                      .reviewData.value?['comment'] ??
                                  []),
                        ),
                      ),
                    const SizedBox(
                      height: 12,
                    ),
                    Container(
                      alignment: Alignment.centerLeft,
                      padding:
                          const EdgeInsets.only(left: 16, right: 16, bottom: 4),
                      child: Text(
                        MyStrings.comments,
                        textAlign: TextAlign.left,
                        style: MyStyles.semiBold12
                            .copyWith(color: AppColor.greyText),
                      ),
                    ),
                    Divider(
                      color: Colors.black.withOpacity(0.15),
                      height: 1,
                      thickness: 1,
                    ),
                    ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor:
                                          AppColor.appPrimary.withOpacity(0.1),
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
                                                    .format(taskDetailController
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
                                              padding:
                                                  const EdgeInsets.only(top: 2),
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
                                              padding:
                                                  const EdgeInsets.only(top: 6),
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
                                                        color:
                                                            AppColor.titleText),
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
                                              padding:
                                                  const EdgeInsets.only(top: 8),
                                              child: Text(
                                                'Attachments',
                                                style: MyStyles.semiBold12
                                                    .copyWith(
                                                  color: AppColor.greyText,
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 6),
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
                                                                      .png.name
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
                                                                      .jpg.name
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
                                                                      .jpeg.name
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
                                                                    .comment![i]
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
                        }),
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
              ),
            );
          }),
          floatingActionButton: controller
                          .taskDetailResponse.value.data?.task_type !=
                      'irregular' &&
                  controller.isStrictlyPastDate(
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
                      false &&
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
                  : (taskDetailController.taskDetailResponse.value.data != null)
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Add Comment FAB
                              if (taskDetailController.taskDetailResponse.value
                                          .data?.task_assign?.status !=
                                      "UPCOMING" ||
                                  taskDetailController.taskDetailResponse.value
                                          .data?.task?.createdBy
                                          .toString() ==
                                      Globals.userId.toString())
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
                                                    loadding:
                                                        taskDetailController
                                                            .loadComment.value,
                                                    imageFileList:
                                                        taskController
                                                            .imageFileList,
                                                    descriptionController:
                                                        descriptionController,
                                                    pickImageTap: () async {
                                                      showBottomSheetImageFile(
                                                          context, '',
                                                          onTapCamera:
                                                              () async {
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
                                                      taskController
                                                          .imageFileList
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
                                                            .loadComment
                                                            .value) {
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

                              // Complete Task FAB or Resubmit FAB
                              if (taskDetailController.isTaskRejected())
                                // Show Resubmit button for rejected tasks
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      // Show resubmit dialog with only rejected items
                                      _showResubmitDialog(context);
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
                                          Icons.refresh_rounded,
                                          color: Colors.white,
                                          size: 26,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              else if (!taskDetailController.isTaskInReview() &&
                                  !taskDetailController.isTaskApproved() &&
                                  Validator.isGlobalUserInAssigneesList(
                                      taskDetailController.taskAssigneesList ??
                                          [],
                                      taskDetailController.workflowTaskDetail
                                          .value?.data?.workflowSteps,
                                      taskDetailController
                                              .taskDetailResponse
                                              .value
                                              .data
                                              ?.task
                                              ?.taskAssigneeType ==
                                          "workflow") &&
                                  taskDetailController.taskDetailResponse.value
                                          .data?.task_assign?.status !=
                                      "UPCOMING")
                                // Show Complete Task button for tasks not in review/approved
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      // Check if task needs validation
                                      if (taskDetailController
                                          .taskNeedsValidation()) {
                                        // Show validation form modal
                                        _showValidationDialog(context);
                                      } else {
                                        // Original flow - show confirmation dialog
                                        _showCompleteTaskConfirmation(context);
                                      }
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
      case 'UPCOMING':
        return Colors.yellow.shade700;
      case 'OVERDUE':
      case 'DELAYED':
        return Colors.red.shade600;
      case 'CLOSED':
        return Colors.grey.shade600;
      default:
        return AppColor.appPrimary;
    }
  }

  // Helper method to get color for approve_status
  Color _getApproveStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
        return Colors.green.shade600;
      case 'INREVIEW':
        return Colors.orange.shade600;
      case 'NOT_APPROVED':
        return Colors.red.shade600;
      default:
        return AppColor.appPrimary;
    }
  }

  // Helper method to get icon for approve_status
  IconData _getApproveStatusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
        return Icons.check_circle;
      case 'INREVIEW':
        return Icons.rate_review;
      case 'NOT_APPROVED':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  // Method to show add checklist dialog
  void _showAddChecklistDialog(BuildContext context) {
    final TextEditingController itemController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Add Checklist',
            style: MyStyles.semiBold16.copyWith(color: AppColor.titleText),
          ),
          content: TextField(
            controller: itemController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter checklist',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF6366F1), width: 2),
              ),
            ),
            maxLines: 2,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pop(context);
                _addChecklistItem(value.trim());
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: MyStyles.medium14.copyWith(color: AppColor.greyText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (itemController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  _addChecklistItem(itemController.text.trim());
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Add',
                style: MyStyles.semiBold14.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  // Method to show edit checklist dialog
  void _showEditChecklistDialog(BuildContext context, dynamic checklistItem) {
    final TextEditingController itemController =
        TextEditingController(text: checklistItem.name ?? '');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Edit Checklist',
            style: MyStyles.semiBold16.copyWith(color: AppColor.titleText),
          ),
          content: TextField(
            controller: itemController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter checklist',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF6366F1), width: 2),
              ),
            ),
            maxLines: 2,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pop(context);
                _editChecklistItem(checklistItem, value.trim());
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: MyStyles.medium14.copyWith(color: AppColor.greyText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (itemController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  _editChecklistItem(checklistItem, itemController.text.trim());
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Update',
                style: MyStyles.semiBold14.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  // Method to show delete checklist confirmation dialog
  void _showDeleteChecklistDialog(BuildContext context, dynamic checklistItem) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Delete Checklist',
            style: MyStyles.semiBold16.copyWith(color: AppColor.titleText),
          ),
          content: Text(
            'Are you sure you want to delete "${checklistItem.name}"?',
            style: MyStyles.medium14.copyWith(color: AppColor.titleText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: MyStyles.medium14.copyWith(color: AppColor.greyText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteChecklistItem(checklistItem);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Delete',
                style: MyStyles.semiBold14.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  // Method to add a new checklist
  Future<void> _addChecklistItem(String itemName) async {
    final currentChecklist = taskDetailController
            .taskDetailResponse.value.data!.task_assign!.checklist ??
        [];

    final updatedChecklist = [
      ...currentChecklist.map((item) => {
            'name': item.name,
            'completed': item.completed ?? false,
          }),
      {'name': itemName, 'completed': false},
    ];

    await taskDetailController.updateChecklist(
      taskId: taskDetailController.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: taskDetailController
              .taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(Globals.userId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }

  // Method to edit an existing checklist
  Future<void> _editChecklistItem(dynamic oldItem, String newItemName) async {
    final updatedChecklist = taskDetailController
        .taskDetailResponse.value.data!.task_assign!.checklist!
        .map((item) {
      if (item.name == oldItem.name) {
        return {
          'name': newItemName,
          'completed': item.completed ?? false,
        };
      }
      return {
        'name': item.name,
        'completed': item.completed ?? false,
      };
    }).toList();

    await taskDetailController.updateChecklist(
      taskId: taskDetailController.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: taskDetailController
              .taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(Globals.userId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }

  // Method to delete a checklist
  Future<void> _deleteChecklistItem(dynamic itemToDelete) async {
    final updatedChecklist = taskDetailController
        .taskDetailResponse.value.data!.task_assign!.checklist!
        .where((item) => item.name != itemToDelete.name)
        .map((item) => {
              'name': item.name,
              'completed': item.completed ?? false,
            })
        .toList();

    await taskDetailController.updateChecklist(
      taskId: taskDetailController.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: taskDetailController
              .taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(Globals.userId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }

  // Methods for assignee checklist management
  void _showAddChecklistDialogForAssignee(
      BuildContext context, dynamic assigneeUserId, int assigneeIndex) {
    final TextEditingController itemController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Add Checklist',
            style: MyStyles.semiBold16.copyWith(color: AppColor.titleText),
          ),
          content: TextField(
            controller: itemController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter checklist',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF6366F1), width: 2),
              ),
            ),
            maxLines: 2,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pop(context);
                _addChecklistItemForAssignee(value.trim(), assigneeUserId);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: MyStyles.medium14.copyWith(color: AppColor.greyText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (itemController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  _addChecklistItemForAssignee(
                      itemController.text.trim(), assigneeUserId);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Add',
                style: MyStyles.semiBold14.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEditChecklistDialogForAssignee(BuildContext context,
      dynamic checklistItem, dynamic assigneeUserId, int assigneeIndex) {
    final TextEditingController itemController =
        TextEditingController(text: checklistItem['name'] ?? '');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Edit Checklist',
            style: MyStyles.semiBold16.copyWith(color: AppColor.titleText),
          ),
          content: TextField(
            controller: itemController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter checklist',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF6366F1), width: 2),
              ),
            ),
            maxLines: 2,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pop(context);
                _editChecklistItemForAssignee(
                    checklistItem, value.trim(), assigneeUserId);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: MyStyles.medium14.copyWith(color: AppColor.greyText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (itemController.text.trim().isNotEmpty) {
                  Navigator.pop(context);
                  _editChecklistItemForAssignee(checklistItem,
                      itemController.text.trim(), assigneeUserId);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Update',
                style: MyStyles.semiBold14.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteChecklistDialogForAssignee(BuildContext context,
      dynamic checklistItem, dynamic assigneeUserId, int assigneeIndex) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Delete Checklist',
            style: MyStyles.semiBold16.copyWith(color: AppColor.titleText),
          ),
          content: Text(
            'Are you sure you want to delete "${checklistItem['name']}"?',
            style: MyStyles.medium14.copyWith(color: AppColor.titleText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: MyStyles.medium14.copyWith(color: AppColor.greyText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteChecklistItemForAssignee(checklistItem, assigneeUserId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Delete',
                style: MyStyles.semiBold14.copyWith(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addChecklistItemForAssignee(
      String itemName, dynamic assigneeUserId) async {
    final currentChecklist = taskDetailController.taskAssigneesList.firstWhere(
            (assignee) =>
                assignee['user_id'] == assigneeUserId)['checklist'] as List? ??
        [];

    final updatedChecklist = [
      ...currentChecklist.map((item) => {
            'name': item['name'],
            'completed': item['completed'] ?? false,
          }),
      {'name': itemName, 'completed': false},
    ];

    await taskDetailController.updateChecklist(
      taskId: taskDetailController.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: taskDetailController
              .taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(assigneeUserId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }

  Future<void> _editChecklistItemForAssignee(
      dynamic oldItem, String newItemName, dynamic assigneeUserId) async {
    final currentChecklist = taskDetailController.taskAssigneesList.firstWhere(
            (assignee) => assignee['user_id'] == assigneeUserId)['checklist']
        as List;

    final updatedChecklist = currentChecklist.map((item) {
      if (item['name'] == oldItem['name']) {
        return {
          'name': newItemName,
          'completed': item['completed'] ?? false,
        };
      }
      return {
        'name': item['name'],
        'completed': item['completed'] ?? false,
      };
    }).toList();

    await taskDetailController.updateChecklist(
      taskId: taskDetailController.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: taskDetailController
              .taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(assigneeUserId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }

  Future<void> _deleteChecklistItemForAssignee(
      dynamic itemToDelete, dynamic assigneeUserId) async {
    final currentChecklist = taskDetailController.taskAssigneesList.firstWhere(
            (assignee) => assignee['user_id'] == assigneeUserId)['checklist']
        as List;

    final updatedChecklist = currentChecklist
        .where((item) => item['name'] != itemToDelete['name'])
        .map((item) => {
              'name': item['name'],
              'completed': item['completed'] ?? false,
            })
        .toList();

    await taskDetailController.updateChecklist(
      taskId: taskDetailController.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: taskDetailController
              .taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(assigneeUserId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }

  // Show validation dialog for completing task with validations
  void _showValidationDialog(BuildContext context) {
    List<String> validationTypes = taskDetailController.getValidationTypes(
        taskDetailController.taskDetailResponse.value.data?.task?.validation);

    // State variables for validation form
    Map<String, File?> validationFiles = {};
    Map<String, String> validationErrors = {};

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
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
                            ),
                            child: const Icon(
                              Icons.task_alt_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Complete Task',
                              style: MyStyles.semiBold18.copyWith(
                                color: AppColor.titleText,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close),
                            style: IconButton.styleFrom(
                              foregroundColor: AppColor.greyText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Please provide required validation files:',
                        style: MyStyles.medium14.copyWith(
                          color: AppColor.greyText,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Dynamic validation fields
                      ...validationTypes.map((validationType) {
                        if (validationType == 'CHECKLIST') {
                          // Check if checklist is completed
                          bool allCompleted = taskDetailController
                              .areAllChecklistItemsCompleted();
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: allCompleted
                                  ? Colors.green.shade50
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: allCompleted
                                    ? Colors.green.shade200
                                    : Colors.red.shade200,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  allCompleted
                                      ? Icons.check_circle
                                      : Icons.warning_rounded,
                                  color: allCompleted
                                      ? Colors.green.shade600
                                      : Colors.red.shade600,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    allCompleted
                                        ? 'All checklist items completed ✓'
                                        : 'Complete all checklist items first',
                                    style: MyStyles.medium13.copyWith(
                                      color: allCompleted
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        // File upload fields (IMAGE, VIDEO, AUDIO, FILE)
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$validationType *',
                                style: MyStyles.semiBold14.copyWith(
                                  color: AppColor.titleText,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () async {
                                  FilePickerResult? result;

                                  if (validationType == 'IMAGE') {
                                    result =
                                        await FilePicker.platform.pickFiles(
                                      type: FileType.image,
                                    );
                                  } else if (validationType == 'VIDEO') {
                                    result =
                                        await FilePicker.platform.pickFiles(
                                      type: FileType.video,
                                    );
                                  } else if (validationType == 'AUDIO') {
                                    result =
                                        await FilePicker.platform.pickFiles(
                                      type: FileType.audio,
                                    );
                                  } else {
                                    result =
                                        await FilePicker.platform.pickFiles();
                                  }

                                  if (result != null &&
                                      result.files.single.path != null) {
                                    setState(() {
                                      validationFiles[validationType] =
                                          File(result!.files.single.path!);
                                      validationErrors.remove(validationType);
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: validationErrors
                                              .containsKey(validationType)
                                          ? Colors.red
                                          : AppColor.greyLightText
                                              .withOpacity(0.3),
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    color: validationFiles
                                                .containsKey(validationType) &&
                                            validationFiles[validationType] !=
                                                null
                                        ? Colors.green.shade50
                                        : Colors.grey.shade50,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        validationFiles.containsKey(
                                                    validationType) &&
                                                validationFiles[
                                                        validationType] !=
                                                    null
                                            ? Icons.check_circle
                                            : _getValidationIcon(
                                                validationType),
                                        color: validationFiles.containsKey(
                                                    validationType) &&
                                                validationFiles[
                                                        validationType] !=
                                                    null
                                            ? Colors.green
                                            : AppColor.greyText,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          validationFiles.containsKey(
                                                      validationType) &&
                                                  validationFiles[
                                                          validationType] !=
                                                      null
                                              ? validationFiles[validationType]!
                                                  .path
                                                  .split('/')
                                                  .last
                                              : 'Choose ${validationType.toLowerCase()}',
                                          style: MyStyles.medium13.copyWith(
                                            color: validationFiles.containsKey(
                                                        validationType) &&
                                                    validationFiles[
                                                            validationType] !=
                                                        null
                                                ? AppColor.titleText
                                                : AppColor.greyText,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Icon(
                                        Icons.upload_file,
                                        color: AppColor.greyText,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (validationErrors.containsKey(validationType))
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    validationErrors[validationType]!,
                                    style: MyStyles.medium12.copyWith(
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),

                      const SizedBox(height: 24),

                      // Submit Button
                      Obx(() {
                        return SizedBox(
                          width: double.infinity,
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
                            ),
                            child: ElevatedButton(
                              onPressed: taskDetailController.loadComment.value
                                  ? null
                                  : () async {
                                      // Validate all required fields
                                      bool isValid = true;
                                      Map<String, String> newErrors = {};

                                      for (String validationType
                                          in validationTypes) {
                                        if (validationType == 'CHECKLIST') {
                                          if (!taskDetailController
                                              .areAllChecklistItemsCompleted()) {
                                            isValid = false;
                                            CustomToast.instance.showMsg(
                                              'Please complete all checklist items',
                                              isSuccess: false,
                                            );
                                          }
                                        } else {
                                          if (!validationFiles.containsKey(
                                                  validationType) ||
                                              validationFiles[validationType] ==
                                                  null) {
                                            isValid = false;
                                            newErrors[validationType] =
                                                'This field is required';
                                          }
                                        }
                                      }

                                      if (!isValid) {
                                        setState(() {
                                          validationErrors = newErrors;
                                        });
                                        if (newErrors.isEmpty)
                                          return; // Only checklist error
                                        return;
                                      }

                                      // Add CHECKLIST to files map if validation requires it
                                      if (validationTypes
                                          .contains('CHECKLIST')) {
                                        validationFiles['CHECKLIST'] =
                                            null; // Marker for checklist
                                      }

                                      // Submit validation
                                      bool success = await taskDetailController
                                          .submitValidationWithFiles(
                                        validationFiles: validationFiles,
                                      );

                                      if (success) {
                                        Navigator.pop(dialogContext);
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                disabledBackgroundColor: Colors.grey.shade300,
                              ),
                              child: taskDetailController.loadComment.value
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : Text(
                                      'Submit for Review',
                                      style: MyStyles.semiBold14.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Show resubmit dialog for rejected validations
  void _showResubmitDialog(BuildContext context) async {
    // Fetch latest review details first
    Map<String, dynamic>? reviewData =
        await taskDetailController.getReviewDetails();

    if (reviewData == null) {
      CustomToast.instance
          .showMsg('Could not fetch review details', isSuccess: false);
      return;
    }

    // Parse comments from review data
    List<dynamic>? comments = reviewData['comment'];
    if (comments == null || comments.isEmpty) {
      CustomToast.instance
          .showMsg('No review comments found', isSuccess: false);
      return;
    }

    // Find the latest validation comment with parent_id (rejection comment)
    Comment? latestComment;
    List<Map<String, dynamic>> allValidationItems = [];

    for (var commentData in comments) {
      if (commentData['is_validation'] == 1 &&
          commentData['parent_id'] != null) {
        // This is a rejection/approval comment
        try {
          String? description = commentData['comment_description'];
          if (description != null) {
            List<dynamic> feedback = jsonDecode(description);
            for (var item in feedback) {
              allValidationItems.add(Map<String, dynamic>.from(item));
            }
            // Create Comment object for displaying reviewer remarks
            latestComment = Comment(
              commentTitle: commentData['comment_title'],
              commentDescription: description,
            );
          }
        } catch (e) {
          print('Error parsing comment: $e');
        }
        break; // Take the first rejection comment
      }
    }

    if (allValidationItems.isEmpty) {
      CustomToast.instance
          .showMsg('No review feedback found', isSuccess: false);
      return;
    }

    // Separate approved and rejected items
    List<Map<String, dynamic>> rejectedItems = allValidationItems
        .where((item) => item['status'] == 'REJECTED')
        .toList();

    // State variables for resubmit form
    Map<String, File?> resubmitFiles = {};
    Map<String, String> resubmitErrors = {};

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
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
                            ),
                            child: const Icon(
                              Icons.refresh_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Resubmit Task',
                              style: MyStyles.semiBold18.copyWith(
                                color: AppColor.titleText,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close),
                            style: IconButton.styleFrom(
                              foregroundColor: AppColor.greyText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Show reviewer remark
                      if (latestComment?.commentTitle != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.red.shade200,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.feedback_outlined,
                                    color: Colors.red.shade700,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Reviewer Remark:',
                                    style: MyStyles.semiBold12.copyWith(
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                latestComment!.commentTitle!,
                                style: MyStyles.medium12.copyWith(
                                  color: Colors.red.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),

                      Text(
                        'Review Status:',
                        style: MyStyles.semiBold14.copyWith(
                          color: AppColor.titleText,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Show all validation items (both approved and rejected)
                      ...allValidationItems.map((item) {
                        String validationType = item['name'];
                        String status = item['status'] ?? '';
                        bool isApproved = status == 'APPROVED';
                        bool isRejected = status == 'REJECTED';

                        if (validationType == 'CHECKLIST') {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isApproved
                                  ? Colors.green.shade50
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isApproved
                                    ? Colors.green.shade200
                                    : Colors.red.shade200,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isApproved
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color: isApproved
                                      ? Colors.green.shade600
                                      : Colors.red.shade600,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Checklist',
                                        style: MyStyles.semiBold12.copyWith(
                                          color: AppColor.titleText,
                                        ),
                                      ),
                                      Text(
                                        isApproved
                                            ? 'Approved'
                                            : 'Not Approved',
                                        style: MyStyles.medium12.copyWith(
                                          color: isApproved
                                              ? Colors.green.shade700
                                              : Colors.red.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        // File upload fields - show status for all, but only editable for rejected
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isApproved
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isApproved
                                  ? Colors.green.shade200
                                  : Colors.red.shade200,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isApproved
                                        ? Icons.check_circle
                                        : Icons.cancel,
                                    color: isApproved
                                        ? Colors.green.shade600
                                        : Colors.red.shade600,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          validationType == 'FILE'
                                              ? 'File Upload'
                                              : validationType
                                                  .toLowerCase()
                                                  .replaceFirst(
                                                      validationType[0],
                                                      validationType[0]
                                                          .toUpperCase()),
                                          style: MyStyles.semiBold12.copyWith(
                                            color: AppColor.titleText,
                                          ),
                                        ),
                                        Text(
                                          isApproved
                                              ? 'Approved'
                                              : 'Not Approved',
                                          style: MyStyles.medium12.copyWith(
                                            color: isApproved
                                                ? Colors.green.shade700
                                                : Colors.red.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              // Show originally uploaded file if approved
                              if (isApproved && item['value'] != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.attach_file,
                                        size: 16,
                                        color: Colors.green.shade600,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Originally uploaded',
                                          style: MyStyles.medium12.copyWith(
                                            color: Colors.green.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              // Only show upload button for rejected items
                              if (isRejected) ...[
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    FilePickerResult? result =
                                        await FilePicker.platform.pickFiles(
                                      type: FileType.any,
                                    );
                                    if (result != null) {
                                      setState(() {
                                        resubmitFiles[validationType] =
                                            File(result.files.single.path!);
                                        resubmitErrors[validationType] = '';
                                      });
                                    }
                                  },
                                  icon: Icon(
                                    _getValidationIcon(validationType),
                                    size: 18,
                                  ),
                                  label: Text(
                                    resubmitFiles[validationType] != null
                                        ? 'File selected: ${resubmitFiles[validationType]!.path.split('/').last}'
                                        : 'Upload New File',
                                    style: MyStyles.medium12,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFD946EF),
                                    side: const BorderSide(
                                        color: Color(0xFFD946EF)),
                                  ),
                                ),
                                if (resubmitErrors[validationType]
                                        ?.isNotEmpty ??
                                    false)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      resubmitErrors[validationType]!,
                                      style: MyStyles.medium12.copyWith(
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),

                      if (rejectedItems.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Please resubmit the not approved items above.',
                          style: MyStyles.medium12.copyWith(
                            color: AppColor.greyText,
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // Resubmit Button
                      Obx(() {
                        return SizedBox(
                          width: double.infinity,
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
                            ),
                            child: ElevatedButton(
                              onPressed: taskDetailController.loadComment.value
                                  ? null
                                  : () async {
                                      // Validate all rejected fields
                                      bool isValid = true;
                                      Map<String, String> newErrors = {};

                                      for (var item in rejectedItems) {
                                        String validationType = item['name'];

                                        if (validationType == 'CHECKLIST') {
                                          if (!taskDetailController
                                              .areAllChecklistItemsCompleted()) {
                                            isValid = false;
                                            CustomToast.instance.showMsg(
                                              'Please complete all checklist items',
                                              isSuccess: false,
                                            );
                                          }
                                        } else {
                                          if (!resubmitFiles.containsKey(
                                                  validationType) ||
                                              resubmitFiles[validationType] ==
                                                  null) {
                                            isValid = false;
                                            newErrors[validationType] =
                                                'This field is required';
                                          }
                                        }
                                      }

                                      if (!isValid) {
                                        setState(() {
                                          resubmitErrors = newErrors;
                                        });
                                        if (newErrors.isEmpty) return;
                                        return;
                                      }

                                      // Add CHECKLIST to files map if it was rejected
                                      if (rejectedItems.any((item) =>
                                          item['name'] == 'CHECKLIST')) {
                                        resubmitFiles['CHECKLIST'] = null;
                                      }

                                      // Resubmit validation with parent_id
                                      bool success = await taskDetailController
                                          .submitValidationWithFiles(
                                        validationFiles: resubmitFiles,
                                        parentId: latestComment?.commentId,
                                      );

                                      if (success) {
                                        Navigator.pop(dialogContext);
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                disabledBackgroundColor: Colors.grey.shade300,
                              ),
                              child: taskDetailController.loadComment.value
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : Text(
                                      'Resubmit for Review',
                                      style: MyStyles.semiBold14.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Helper to get icon for validation type
  IconData _getValidationIcon(String validationType) {
    switch (validationType) {
      case 'IMAGE':
        return Icons.image_outlined;
      case 'VIDEO':
        return Icons.videocam_outlined;
      case 'AUDIO':
        return Icons.audio_file_outlined;
      case 'FILE':
        return Icons.insert_drive_file_outlined;
      default:
        return Icons.attach_file;
    }
  }

  // Show original complete task confirmation (for tasks without validation)
  void _showCompleteTaskConfirmation(BuildContext context) {
    final checklist = taskDetailController
        .taskDetailResponse.value.data?.task_assign?.checklist;
    final hasChecklist = checklist != null && checklist.isNotEmpty;
    final incompleteCount = hasChecklist
        ? checklist.where((item) => !(item.completed ?? false)).length
        : 0;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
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
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Are you sure you want to mark this task as completed?',
                  style: MyStyles.normal16.copyWith(
                    color: AppColor.greyLightText,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (hasChecklist && incompleteCount > 0) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.red.shade200,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.warning_rounded,
                          color: Colors.red.shade600,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '$incompleteCount checklist remaining',
                            style: MyStyles.medium13.copyWith(
                              color: Colors.red.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Get.back();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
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
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Get.back();
                            taskDetailController.statusUpdate(
                              int.parse(
                                taskDetailController
                                    .taskDetailResponse.value.data!.task_id
                                    .toString(),
                              ),
                              taskDetailController.taskDetailResponse.value
                                  .data!.task_schedule_id
                                  .toString(),
                              status: TaskStatus.COMPLETED.name,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Yes',
                            style: MyStyles.semiBold14.copyWith(
                              color: Colors.white,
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
