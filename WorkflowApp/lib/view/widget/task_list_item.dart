import 'package:opsifi_flutter/model/response/task_detail/task_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/status_colors.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Reusable task list item widget that displays a task card
/// with all relevant information including status, time, and description
class TaskListItem extends StatelessWidget {
  final TasksItem task;
  final bool isRoutine;
  final bool showStatus;
  final bool isRequestedTask;

  const TaskListItem({
    super.key,
    required this.task,
    required this.isRoutine,
    this.showStatus = true,
    this.isRequestedTask = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isRequestedTask) {
          // Navigate to Task Request Detail Screen for review
          Get.toNamed(
            AppRoutes.taskRequestDetailScreen,
            arguments: {
              "task_schedule_id": task.task_schedule_id,
              "id": task.id,
              "task_date": task.task_date,
              "taskType": task.task_type,
              "assigned_user_id": task.task_assign?.user_id ??
                  task.taskAssignUser?.first.userId ??
                  0,
            },
          );
        } else {
          // Navigate to regular Task Detail Screen
          Get.toNamed(
            AppRoutes.taskDetailScreen,
            arguments: {
              "id": task.id,
              "task_date": task.task_date,
              "task_schedule_id": task.task_schedule_id,
              "taskType": task.task_type,
            },
          );
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main Card
          Container(
            margin: const EdgeInsets.only(top: 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.withOpacity(0.1),
                  width: 0.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          task.task?.taskName ?? "",
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D3748),
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Task Description
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      stripHtmlTags(task.task?.taskDescription),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF718096),
                        height: 1.3,
                      ),
                    ),
                  ),
                  // Time and Status Information
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAFC),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: !isRoutine
                        ? _buildIrregularTimeInfo()
                        : _buildRegularTimeInfo(),
                  ),
                ],
              ),
            ),
          ),
          // White bump at top right corner
          Positioned(
            top: -14,
            right: 0,
            child: Container(
              padding: const EdgeInsets.only(top: 8, left: 8, right: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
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
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  isRoutine ? "Routine" : "Un-Routine",
                  style: MyStyles.medium12.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build time information section for irregular tasks
  Widget _buildIrregularTimeInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "From",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('dd MMM, yyyy').format(
                        DateFormat('yyyy-MM-dd').parse(task.task_date!)),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                  if (task.task!.fromTime != null)
                    Text(
                      DateFormat('hh:mm a').format(
                          DateFormat('HH:mm:ss').parse(task.task!.fromTime!)),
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
                  const Text(
                    "To",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    task.end_time != null
                        ? DateFormat('dd MMM, yyyy').format(
                            DateFormat('yyyy-MM-dd').parse(task.end_time!))
                        : "Not set",
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                  if (task.task!.toTime != null)
                    Text(
                      DateFormat('hh:mm a').format(
                          DateFormat('HH:mm:ss').parse(task.task!.toTime!)),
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
            const Expanded(child: SizedBox()),
            // Priority Badge
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: _getPriorityColor(),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getPriorityIcon(),
                    size: 10,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _getPriorityLabel(),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
            if (showStatus) const SizedBox(width: 8),
            if (showStatus)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isRequestedTask
                      ? _getApproveStatusColor()
                      : _getStatusColor(),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isRequestedTask
                      ? _getApproveStatusText()
                      : Validator().checkTaskDetailStatus(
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

  /// Build time information section for regular tasks
  Widget _buildRegularTimeInfo() {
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
                    ? DateFormat('hh:mm a').format(
                        DateFormat('HH:mm:ss').parse(task.task!.fromTime!))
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
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(child: SizedBox()),
            // Priority Badge
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: _getPriorityColor(),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getPriorityIcon(),
                    size: 10,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _getPriorityLabel(),
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
            if (showStatus) const SizedBox(width: 8),
            if (showStatus)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isRequestedTask
                      ? _getApproveStatusColor()
                      : _getStatusColor(),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isRequestedTask
                      ? _getApproveStatusText()
                      : Validator().checkTaskDetailStatus(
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

  /// Build individual time info item with icon, label, and value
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
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF718096),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Get the appropriate status color for the task
  /// Checks sub_status first (OVERDUE/DELAYED take priority), then normal status
  Color _getStatusColor() {
    // Check sub_status first - if OVERDUE or DELAYED, always show red
    String subStatus = Validator()
        .checkTaskDetailSubStatus(task.task_assign, task.taskAssignUser!);
    if (subStatus == 'OVERDUE' || subStatus == 'DELAYED') {
      return StatusColors.overdue;
    }

    // Otherwise, use normal status color logic
    String status = Validator()
        .checkTaskDetailStatus(task.task_assign, task.taskAssignUser!);
    return StatusColors.getStatusColor(status);
  }

  /// Get priority label based on priority value
  String _getPriorityLabel() {
    if (task.task?.priority == null) return 'Low';

    switch (task.task!.priority.toString()) {
      case '1':
        return 'Low';
      case '2':
        return 'Medium';
      case '3':
        return 'High';
      case '4':
        return 'Highest';
      default:
        return 'Low';
    }
  }

  /// Get priority color based on priority value
  Color _getPriorityColor() {
    if (task.task?.priority == null)
      return const Color(0xFF10B981); // Green for Low

    switch (task.task!.priority.toString()) {
      case '1':
        return const Color(0xFF10B981); // Green for Low
      case '2':
        return const Color(0xFF3B82F6); // Blue for Medium
      case '3':
        return const Color(0xFFF59E0B); // Orange for High
      case '4':
        return const Color(0xFFEF4444); // Red for Highest
      default:
        return const Color(0xFF10B981);
    }
  }

  /// Get priority icon based on priority value
  IconData _getPriorityIcon() {
    if (task.task?.priority == null) return Icons.flag_outlined;

    switch (task.task!.priority.toString()) {
      case '1':
        return Icons.flag_outlined;
      case '2':
        return Icons.flag;
      case '3':
        return Icons.priority_high;
      case '4':
        return Icons.warning;
      default:
        return Icons.flag_outlined;
    }
  }

  /// Get approve status text for task request items
  String _getApproveStatusText() {
    String? approveStatus =
        task.task_assign?.approve_status?.toString().toUpperCase();

    if (approveStatus == null || approveStatus.isEmpty) {
      return 'PENDING';
    }

    switch (approveStatus) {
      case 'APPROVED':
        return 'APPROVED';
      case 'NOT_APPROVED':
        return 'NOT APPROVED';
      case 'INREVIEW':
        return 'IN REVIEW';
      default:
        return approveStatus;
    }
  }

  /// Get approve status color for task request items
  Color _getApproveStatusColor() {
    String? approveStatus =
        task.task_assign?.approve_status?.toString().toUpperCase();

    if (approveStatus == null || approveStatus.isEmpty) {
      return Colors.grey;
    }

    switch (approveStatus) {
      case 'APPROVED':
        return const Color(0xFF10B981); // Green
      case 'NOT_APPROVED':
        return Colors.red; // Red
      case 'INREVIEW':
        return Colors.purple; // Purple for in review
      default:
        return Colors.grey;
    }
  }
}
