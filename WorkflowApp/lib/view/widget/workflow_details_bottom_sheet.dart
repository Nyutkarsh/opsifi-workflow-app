import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/model/response/task_detail/workflow_task_detail_model.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WorkflowDetailsBottomSheet extends StatelessWidget {
  const WorkflowDetailsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final controller = Get.find<TaskDetailController>();

      if (controller.isLoadingWorkflow.value) {
        return Container(
          margin: const EdgeInsets.only(top: 80),
          width: double.infinity,
          height: MediaQuery.of(context).size.height - 80,
          decoration: const BoxDecoration(
            color: Color(0xFFFDF7F4),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      final workflowData = controller.workflowTaskDetail.value?.data;

      if (workflowData == null) {
        return Container(
          margin: const EdgeInsets.only(top: 80),
          width: double.infinity,
          height: MediaQuery.of(context).size.height - 80,
          decoration: const BoxDecoration(
            color: Color(0xFFFDF7F4),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: const Center(
            child: Text('No workflow data available'),
          ),
        );
      }

      return GetBuilder<TaskDetailController>(
        builder: (controller) {
          return Container(
            margin: const EdgeInsets.only(top: 80),
            width: double.infinity,
            height: MediaQuery.of(context).size.height - 80,
            decoration: const BoxDecoration(
              color: Color(0xFFFDF7F4),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                // Header with white background
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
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
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD946EF).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.account_tree_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Workflow Task For',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2D3748),
                              ),
                            ),
                            Text(
                              '${workflowData.workflow?.workflowName ?? "Workflow"} (${workflowData.workflow?.completedSteps ?? 0}/${workflowData.workflow?.totalSteps ?? 0})',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => Get.back(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFF718096),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 20),
                    children: [
                      // Steps List with arrows
                      ...workflowData.workflowSteps!
                          .asMap()
                          .entries
                          .map((entry) {
                        int index = entry.key;
                        WorkflowStep step = entry.value;
                        bool isLastStep =
                            index == workflowData.workflowSteps!.length - 1;
                        return Column(
                          children: [
                            _buildWorkflowStep(
                              step,
                              index + 1,
                              workflowData.workflowSteps!.length,
                            ),
                            if (!isLastStep) _buildStepConnector(),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  // Step connector with arrow
  Widget _buildStepConnector() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Container(
            width: 2,
            height: 8,
            color: const Color(0xFFE5E7EB),
          ),
          const Icon(
            Icons.arrow_downward_rounded,
            color: Color(0xFF9CA3AF),
            size: 16,
          ),
          Container(
            width: 2,
            height: 8,
            color: const Color(0xFFE5E7EB),
          ),
        ],
      ),
    );
  }

  // Get step color based on index and status
  Color _getStepColor(int stepIndex, bool isNotStarted) {
    if (isNotStarted) {
      return const Color(0xFFE5E7EB); // Gray for not started
    }

    // Color progression for active steps
    final colors = [
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFFF59E0B), // Yellow/Orange
      const Color(0xFFEC4899), // Pink
      const Color(0xFF10B981), // Green
      const Color(0xFF3B82F6), // Blue
    ];

    return colors[stepIndex % colors.length];
  }

  Widget _buildWorkflowStep(WorkflowStep step, int stepNumber, int totalSteps) {
    final isCompleted = step.assignedUser?.assignmentStatus == 'COMPLETED';
    final isOngoing = step.assignedUser?.assignmentStatus == 'ONGOING';
    final isUpcoming = step.assignedUser?.assignmentStatus == 'UPCOMING';
    // Use isAssigned to determine if step should be grayed out
    final isNotAssigned = step.assignedUser?.isAssigned == false;

    // Status badge text and color
    String statusText = 'NOT STARTED';
    Color badgeColor = const Color(0xFF6B7280);

    if (isCompleted) {
      statusText = 'COMPLETED';
      badgeColor = const Color(0xFF10B981);
    } else if (isOngoing) {
      statusText = 'ONGOING';
      badgeColor = const Color(0xFFF59E0B);
    } else if (isUpcoming) {
      statusText = 'UPCOMING';
      badgeColor = Colors.yellow.shade700;
    }

    // Get step color
    final stepColor = _getStepColor(stepNumber - 1, isNotAssigned);

    return GetBuilder<TaskDetailController>(
      builder: (controller) {
        return _buildWorkflowStepContent(
          step,
          stepNumber,
          totalSteps,
          isCompleted,
          isOngoing,
          isNotAssigned,
          statusText,
          badgeColor,
          stepColor,
          controller,
        );
      },
    );
  }

  Widget _buildWorkflowStepContent(
    WorkflowStep step,
    int stepNumber,
    int totalSteps,
    bool isCompleted,
    bool isOngoing,
    bool isNotAssigned,
    String statusText,
    Color badgeColor,
    Color stepColor,
    TaskDetailController controller,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isNotAssigned
              ? const Color(0xFFE5E7EB)
              : stepColor.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Colored left bar
          Container(
            width: 6,
            height: 95,
            decoration: BoxDecoration(
              color: stepColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isNotAssigned
                              ? const Color(0xFFF3F4F6)
                              : stepColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          step.workflowType == 'facility'
                              ? Icons.business_rounded
                              : Icons.people_rounded,
                          color: isNotAssigned
                              ? const Color(0xFF9CA3AF)
                              : stepColor,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.workflowType == 'facility'
                                  ? 'Facility'
                                  : 'Team',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isNotAssigned
                                    ? const Color(0xFF9CA3AF)
                                    : const Color(0xFF2D3748),
                              ),
                            ),
                            Text(
                              'Step $stepNumber of $totalSteps',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isNotAssigned
                                    ? const Color(0xFFD1D5DB)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // User info with avatar
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: isNotAssigned
                              ? LinearGradient(
                                  colors: [
                                    Colors.grey.shade300,
                                    Colors.grey.shade400,
                                  ],
                                )
                              : LinearGradient(
                                  colors: [
                                    stepColor,
                                    stepColor.withOpacity(0.7),
                                  ],
                                ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            (step.assignedUser?.userName ?? 'U')
                                .substring(0, 1)
                                .toUpperCase(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Show facility name if workflow type is facility
                            if (step.workflowType == 'facility' &&
                                step.facilityName != null)
                              Text(
                                step.facilityName!,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isNotAssigned
                                      ? const Color(0xFF9CA3AF)
                                      : const Color(0xFF2D3748),
                                ),
                              ),
                            // Show user name
                            Text(
                              step.assignedUser?.userName ?? 'N/A',
                              style: TextStyle(
                                fontSize:
                                    step.workflowType == 'facility' ? 12 : 14,
                                fontWeight: step.workflowType == 'facility'
                                    ? FontWeight.w500
                                    : FontWeight.w600,
                                color: isNotAssigned
                                    ? const Color(0xFF9CA3AF)
                                    : step.workflowType == 'facility'
                                        ? const Color(0xFF6B7280)
                                        : const Color(0xFF2D3748),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                // Role badge
                                if (step.assignedUser?.userTypeName != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isNotAssigned
                                          ? const Color(0xFFF3F4F6)
                                          : const Color(0xFF3B82F6),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      step.assignedUser!.userTypeName!
                                          .toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w700,
                                        color: isNotAssigned
                                            ? const Color(0xFF9CA3AF)
                                            : Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                // Status badge - only show if isAssigned is true
                                if (step.assignedUser?.isAssigned == true)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeColor,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      statusText,
                                      style: const TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            // Facility and Department - below status badges
                            if (step.assignedUser?.storeData != null ||
                                step.assignedUser?.departmentData != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Facility
                                    if (step.assignedUser?.storeData != null)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 4),
                                        child: RichText(
                                          text: TextSpan(
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF64748B),
                                            ),
                                            children: [
                                              const TextSpan(
                                                text: 'Facility: ',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              TextSpan(
                                                text: step.assignedUser!
                                                        .storeData!.storeName ??
                                                    'N/A',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF1E293B),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    // Department
                                    if (step.assignedUser?.departmentData !=
                                        null)
                                      RichText(
                                        text: TextSpan(
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF64748B),
                                          ),
                                          children: [
                                            const TextSpan(
                                              text: 'Department: ',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            TextSpan(
                                              text: step.assignedUser!
                                                      .departmentData!.name ??
                                                  'N/A',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF1E293B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            // Checklist - below status badges
                            // Show if checklist exists OR if task creator wants to add (and step not completed/upcoming)
                            if ((step.assignedUser?.checklist != null &&
                                    step.assignedUser!.checklist!.isNotEmpty) ||
                                (controller.taskDetailResponse.value?.data?.task
                                            ?.createdBy
                                            .toString() ==
                                        Globals.userId.toString() &&
                                    step.assignedUser?.assignmentStatus !=
                                        'COMPLETED' &&
                                    step.assignedUser?.assignmentStatus !=
                                        'UPCOMING'))
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: Get.context!,
                                      builder: (context) {
                                        final checklist =
                                            step.assignedUser?.checklist ?? [];
                                        final assigneeUserId =
                                            step.assignedUser?.userId;
                                        final assigneeStatus =
                                            step.assignedUser?.assignmentStatus;
                                        final completed = checklist
                                            .where((item) =>
                                                item['completed'] == true)
                                            .length;

                                        // Check if current user is task creator
                                        final isTaskCreator = controller
                                                .taskDetailResponse
                                                .value
                                                ?.data
                                                ?.task
                                                ?.createdBy
                                                .toString() ==
                                            Globals.userId.toString();

                                        // Can modify if task creator and step hasn't completed or upcoming
                                        final canModify = isTaskCreator &&
                                            assigneeStatus != 'COMPLETED' &&
                                            assigneeStatus != 'UPCOMING';

                                        return AlertDialog(
                                          title: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Checklist',
                                                style: MyStyles.semiBold14
                                                    .copyWith(
                                                        color:
                                                            AppColor.titleText),
                                              ),
                                              // Add button for task creator
                                              if (canModify)
                                                InkWell(
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                    _showAddChecklistDialogForWorkflow(
                                                        context,
                                                        assigneeUserId,
                                                        step.stepNumber,
                                                        controller);
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(4),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                              0xFF6366F1)
                                                          .withOpacity(0.1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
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
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 12),
                                                    child: Text(
                                                      'No checklist yet. Tap + to add.',
                                                      style: MyStyles.medium12
                                                          .copyWith(
                                                        color:
                                                            AppColor.greyText,
                                                      ),
                                                      textAlign:
                                                          TextAlign.center,
                                                    ),
                                                  )
                                                : ListView.builder(
                                                    shrinkWrap: true,
                                                    itemCount: checklist.length,
                                                    itemBuilder:
                                                        (context, index) {
                                                      final item =
                                                          checklist[index];
                                                      final isCompleted =
                                                          item['completed'] ??
                                                              false;
                                                      return Container(
                                                        margin: const EdgeInsets
                                                            .only(bottom: 6),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 8,
                                                                vertical: 6),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: isCompleted
                                                              ? Colors
                                                                  .green.shade50
                                                              : Colors
                                                                  .grey.shade50,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6),
                                                          border: Border.all(
                                                            color: isCompleted
                                                                ? Colors.green
                                                                    .shade200
                                                                : Colors.grey
                                                                    .shade300,
                                                            width: 1,
                                                          ),
                                                        ),
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                              isCompleted
                                                                  ? Icons
                                                                      .check_circle
                                                                  : Icons
                                                                      .circle_outlined,
                                                              size: 16,
                                                              color: isCompleted
                                                                  ? Colors.green
                                                                      .shade600
                                                                  : Colors.grey
                                                                      .shade400,
                                                            ),
                                                            const SizedBox(
                                                                width: 8),
                                                            Expanded(
                                                              child: Text(
                                                                item['name'] ??
                                                                    '',
                                                                style: MyStyles
                                                                    .medium12
                                                                    .copyWith(
                                                                  color: AppColor
                                                                      .titleText,
                                                                  decoration: isCompleted
                                                                      ? TextDecoration
                                                                          .lineThrough
                                                                      : TextDecoration
                                                                          .none,
                                                                ),
                                                              ),
                                                            ),
                                                            // Edit and delete buttons for task creator on incomplete items
                                                            if (canModify &&
                                                                !isCompleted) ...[
                                                              const SizedBox(
                                                                  width: 8),
                                                              // Edit button
                                                              InkWell(
                                                                onTap: () {
                                                                  Navigator.pop(
                                                                      context);
                                                                  _showEditChecklistDialogForWorkflow(
                                                                      context,
                                                                      item,
                                                                      assigneeUserId,
                                                                      step.stepNumber,
                                                                      controller);
                                                                },
                                                                child:
                                                                    Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          4),
                                                                  child: Icon(
                                                                    Icons
                                                                        .edit_outlined,
                                                                    size: 16,
                                                                    color: const Color(
                                                                            0xFF6366F1)
                                                                        .withOpacity(
                                                                            0.7),
                                                                  ),
                                                                ),
                                                              ),
                                                              // Delete button
                                                              InkWell(
                                                                onTap: () {
                                                                  Navigator.pop(
                                                                      context);
                                                                  _showDeleteChecklistDialogForWorkflow(
                                                                      context,
                                                                      item,
                                                                      assigneeUserId,
                                                                      step.stepNumber,
                                                                      controller);
                                                                },
                                                                child:
                                                                    Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          4),
                                                                  child: Icon(
                                                                    Icons
                                                                        .delete_outline,
                                                                    size: 16,
                                                                    color: Colors
                                                                        .red
                                                                        .withOpacity(
                                                                            0.7),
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
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: Text('Close',
                                                  style: MyStyles.medium12
                                                      .copyWith(
                                                          color: AppColor
                                                              .appPrimary)),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Checklist: ',
                                          style: MyStyles.medium12.copyWith(
                                            color: const Color(0xFF4F46E5),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        TextSpan(
                                          text: step.assignedUser?.checklist !=
                                                      null &&
                                                  step.assignedUser!.checklist!
                                                      .isNotEmpty
                                              ? '${step.assignedUser!.checklist!.where((item) => item['completed'] == true).length} of ${step.assignedUser!.checklist!.length} completed'
                                              : '0 of 0 completed',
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
                      // Add Reopen button for completed steps when isCreatedByMe - COMMENTED OUT
                      // if (isCompleted &&
                      //     controller.taskDetailResponse.value?.data?.task
                      //             ?.createdBy
                      //             .toString() ==
                      //         Globals.userId.toString() &&
                      //     step.assignedUser?.userId != null)
                      //   GestureDetector(
                      //     onTap: () async {
                      //       if (controller.loadReopenApi) {
                      //         return;
                      //       }
                      //
                      //       // Show confirmation dialog
                      //       showDialog(
                      //         context: Get.context!,
                      //         builder: (BuildContext context) {
                      //           return Dialog(
                      //             shape: RoundedRectangleBorder(
                      //               borderRadius: BorderRadius.circular(20),
                      //             ),
                      //             child: Padding(
                      //               padding: const EdgeInsets.all(24.0),
                      //               child: Column(
                      //                 mainAxisSize: MainAxisSize.min,
                      //                 children: [
                      //                   Container(
                      //                     width: 80,
                      //                     height: 80,
                      //                     decoration: BoxDecoration(
                      //                       gradient: const LinearGradient(
                      //                         begin: Alignment(0.707, -0.707),
                      //                         end: Alignment(-0.707, 0.707),
                      //                         colors: [
                      //                           Color(0xFFD946EF),
                      //                           Color(0xFFEC4899),
                      //                         ],
                      //                       ),
                      //                       shape: BoxShape.circle,
                      //                     ),
                      //                     child: const Icon(
                      //                       Icons.refresh_rounded,
                      //                       color: Colors.white,
                      //                       size: 40,
                      //                     ),
                      //                   ),
                      //                   const SizedBox(height: 24),
                      //                   Text(
                      //                     'Do you want to reopen Step $stepNumber for ${step.assignedUser?.userName ?? 'this user'}?',
                      //                     style: MyStyles.medium14.copyWith(
                      //                       color: AppColor.titleText,
                      //                     ),
                      //                     textAlign: TextAlign.center,
                      //                   ),
                      //                   const SizedBox(height: 8),
                      //                   Text(
                      //                     'This will remove assignees from all subsequent steps.',
                      //                     style: MyStyles.medium12.copyWith(
                      //                       color: AppColor.greyText,
                      //                     ),
                      //                     textAlign: TextAlign.center,
                      //                   ),
                      //                   const SizedBox(height: 24),
                      //                   Row(
                      //                     children: [
                      //                       Expanded(
                      //                         child: OutlinedButton(
                      //                           onPressed: () {
                      //                             Get.back();
                      //                           },
                      //                           style: OutlinedButton.styleFrom(
                      //                             padding: const EdgeInsets
                      //                                 .symmetric(vertical: 14),
                      //                             side: BorderSide(
                      //                               color: AppColor
                      //                                   .greyLightText
                      //                                   .withOpacity(0.3),
                      //                             ),
                      //                             shape: RoundedRectangleBorder(
                      //                               borderRadius:
                      //                                   BorderRadius.circular(
                      //                                       12),
                      //                             ),
                      //                           ),
                      //                           child: Text(
                      //                             'No',
                      //                             style: MyStyles.semiBold14
                      //                                 .copyWith(
                      //                               color: AppColor.titleText,
                      //                             ),
                      //                           ),
                      //                         ),
                      //                       ),
                      //                       const SizedBox(width: 12),
                      //                       Expanded(
                      //                         child: ElevatedButton(
                      //                           onPressed: () {
                      //                             Get.back();
                      //                             controller.taskWorkflowReopen(
                      //                               stepNumber,
                      //                               step.assignedUser!.userId!,
                      //                               step.assignedUser!
                      //                                       .userName ??
                      //                                   'User',
                      //                             );
                      //                           },
                      //                           style: ElevatedButton.styleFrom(
                      //                             padding: const EdgeInsets
                      //                                 .symmetric(vertical: 14),
                      //                             backgroundColor:
                      //                                 Colors.transparent,
                      //                             shadowColor:
                      //                                 Colors.transparent,
                      //                             shape: RoundedRectangleBorder(
                      //                               borderRadius:
                      //                                   BorderRadius.circular(
                      //                                       12),
                      //                             ),
                      //                           ).copyWith(
                      //                             backgroundColor:
                      //                                 MaterialStateProperty.all(
                      //                                     Colors.transparent),
                      //                           ),
                      //                           child: Ink(
                      //                             decoration: BoxDecoration(
                      //                               gradient:
                      //                                   const LinearGradient(
                      //                                 begin: Alignment(
                      //                                     0.707, -0.707),
                      //                                 end: Alignment(
                      //                                     -0.707, 0.707),
                      //                                 colors: [
                      //                                   Color(0xFFD946EF),
                      //                                   Color(0xFFEC4899),
                      //                                 ],
                      //                               ),
                      //                               borderRadius:
                      //                                   BorderRadius.circular(
                      //                                       12),
                      //                             ),
                      //                             child: Container(
                      //                               alignment: Alignment.center,
                      //                               padding: const EdgeInsets
                      //                                   .symmetric(
                      //                                   vertical: 14),
                      //                               child: Text(
                      //                                 'Yes',
                      //                                 style: MyStyles.semiBold14
                      //                                     .copyWith(
                      //                                   color: Colors.white,
                      //                                 ),
                      //                               ),
                      //                             ),
                      //                           ),
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ],
                      //               ),
                      //             ),
                      //           );
                      //         },
                      //       );
                      //     },
                      //     child: Container(
                      //       margin: const EdgeInsets.only(left: 8),
                      //       padding: const EdgeInsets.all(8),
                      //       decoration: BoxDecoration(
                      //         gradient: const LinearGradient(
                      //           begin: Alignment(0.707, -0.707),
                      //           end: Alignment(-0.707, 0.707),
                      //           colors: [
                      //             Color(0xFFD946EF),
                      //             Color(0xFFEC4899),
                      //           ],
                      //         ),
                      //         borderRadius: BorderRadius.circular(8),
                      //         boxShadow: [
                      //           BoxShadow(
                      //             color:
                      //                 const Color(0xFFD946EF).withOpacity(0.3),
                      //             blurRadius: 6,
                      //             offset: const Offset(0, 2),
                      //           ),
                      //         ],
                      //       ),
                      //       child: controller.loadReopenApi
                      //           ? const SizedBox(
                      //               height: 16,
                      //               width: 16,
                      //               child: CircularProgressIndicator(
                      //                 color: Colors.white,
                      //                 strokeWidth: 2,
                      //               ),
                      //             )
                      //           : const Icon(
                      //               Icons.refresh_rounded,
                      //               color: Colors.white,
                      //               size: 16,
                      //             ),
                      //     ),
                      //   ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for checklist dialogs
  void _showAddChecklistDialogForWorkflow(
      BuildContext context,
      dynamic assigneeUserId,
      int? stepNumber,
      TaskDetailController controller) {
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
                _addChecklistItemForWorkflow(
                    value.trim(), assigneeUserId, controller);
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
                  _addChecklistItemForWorkflow(
                      itemController.text.trim(), assigneeUserId, controller);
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

  void _showEditChecklistDialogForWorkflow(
      BuildContext context,
      dynamic checklistItem,
      dynamic assigneeUserId,
      int? stepNumber,
      TaskDetailController controller) {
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
                _editChecklistItemForWorkflow(
                    checklistItem, value.trim(), assigneeUserId, controller);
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
                  _editChecklistItemForWorkflow(checklistItem,
                      itemController.text.trim(), assigneeUserId, controller);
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

  void _showDeleteChecklistDialogForWorkflow(
      BuildContext context,
      dynamic checklistItem,
      dynamic assigneeUserId,
      int? stepNumber,
      TaskDetailController controller) {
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
                _deleteChecklistItemForWorkflow(
                    checklistItem, assigneeUserId, controller);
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

  Future<void> _addChecklistItemForWorkflow(String itemName,
      dynamic assigneeUserId, TaskDetailController controller) async {
    // Find the workflow step for this assignee
    final workflowSteps =
        controller.workflowTaskDetail.value?.data?.workflowSteps ?? [];
    final step = workflowSteps.cast<WorkflowStep?>().firstWhere(
        (s) => s?.assignedUser?.userId.toString() == assigneeUserId.toString(),
        orElse: () => null);

    final currentChecklist = step?.assignedUser?.checklist ?? [];

    final updatedChecklist = [
      ...currentChecklist.map((item) => {
            'name': item['name'],
            'completed': item['completed'] ?? false,
          }),
      {'name': itemName, 'completed': false},
    ];

    await controller.updateChecklist(
      taskId: controller.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: controller.taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(assigneeUserId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }

  Future<void> _editChecklistItemForWorkflow(
      dynamic oldItem,
      String newItemName,
      dynamic assigneeUserId,
      TaskDetailController controller) async {
    // Find the workflow step for this assignee
    final workflowSteps =
        controller.workflowTaskDetail.value?.data?.workflowSteps ?? [];
    final step = workflowSteps.cast<WorkflowStep?>().firstWhere(
        (s) => s?.assignedUser?.userId.toString() == assigneeUserId.toString(),
        orElse: () => null);

    final currentChecklist = step?.assignedUser?.checklist ?? [];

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

    await controller.updateChecklist(
      taskId: controller.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: controller.taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(assigneeUserId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }

  Future<void> _deleteChecklistItemForWorkflow(dynamic itemToDelete,
      dynamic assigneeUserId, TaskDetailController controller) async {
    // Find the workflow step for this assignee
    final workflowSteps =
        controller.workflowTaskDetail.value?.data?.workflowSteps ?? [];
    final step = workflowSteps.cast<WorkflowStep?>().firstWhere(
        (s) => s?.assignedUser?.userId.toString() == assigneeUserId.toString(),
        orElse: () => null);

    final currentChecklist = step?.assignedUser?.checklist ?? [];

    final updatedChecklist = currentChecklist
        .where((item) => item['name'] != itemToDelete['name'])
        .map((item) => {
              'name': item['name'],
              'completed': item['completed'] ?? false,
            })
        .toList();

    await controller.updateChecklist(
      taskId: controller.taskDetailResponse.value.data?.task_id ?? '',
      taskScheduleId: controller.taskDetailResponse.value.data?.task_schedule_id
              .toString() ??
          '',
      userId: int.tryParse(assigneeUserId.toString()) ?? 0,
      checklist: updatedChecklist,
    );
  }
}
