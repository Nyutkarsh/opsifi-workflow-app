import 'package:bkd_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:bkd_flutter/model/response/task_detail/workflow_task_detail_model.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WorkflowDetailsBottomSheet extends StatelessWidget {
  const WorkflowDetailsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskDetailController>(
      builder: (controller) {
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  children: [
                    // Steps List with arrows
                    ...workflowData.workflowSteps!.asMap().entries.map((entry) {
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
    }

    // Get step color
    final stepColor = _getStepColor(stepNumber - 1, isNotAssigned);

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
                          ],
                        ),
                      ),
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
}
