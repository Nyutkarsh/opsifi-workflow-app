import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:lottie/lottie.dart';
import 'package:opsifi_flutter/controller/task_request/task_request_controller.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/submission_history_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class TaskRequestDetailScreen extends StatefulWidget {
  final String? taskScheduleId;

  const TaskRequestDetailScreen({
    super.key,
    this.taskScheduleId,
  });

  @override
  State<TaskRequestDetailScreen> createState() =>
      _TaskRequestDetailScreenState();
}

class _TaskRequestDetailScreenState extends State<TaskRequestDetailScreen> {
  final TaskRequestController controller = Get.find<TaskRequestController>();

  // State for validation review
  Map<int, String> validationStatuses =
      {}; // index -> 'APPROVED' | 'NOT_APPROVED' | 'PENDING'
  List<Map<String, dynamic>> currentValidationData = [];

  String get taskScheduleId {
    return widget.taskScheduleId ?? Get.arguments?['task_schedule_id'] ?? '';
  }

  int get assignedUserId {
    return Get.arguments?['assigned_user_id'] ?? 0;
  }

  @override
  void initState() {
    super.initState();
    // Use post-frame callback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getTaskRequestDetail(taskScheduleId, assignedUserId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Review Submissions',
          style: MyStyles.semiBold18.copyWith(
            color: const Color(0xFF2D3748),
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios,
            color: const Color(0xFF2D3748),
            size: 20,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value == true) {
          return Center(
            child: Lottie.asset(
              'assets/Loading.json',
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
          );
        }

        if (controller.currentTaskDetail.value == null) {
          return Center(
            child: Text(
              'Task not found',
              style: MyStyles.medium16.copyWith(
                color: const Color(0xFF6B7280),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTaskDetailsSection(),
              const SizedBox(height: 24),
              _buildValidationReviewSection(),
              const SizedBox(height: 24),
              // Use SubmissionHistoryWidget instead of old implementation
              SubmissionHistoryWidget(
                comments:
                    controller.currentTaskDetail.value?['comment'] as List? ??
                        [],
                title: 'Submission History',
              ),
              const SizedBox(height: 100), // Space for bottom buttons
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        if (controller.isLoading.value ||
            controller.currentTaskDetail.value == null) {
          return const SizedBox.shrink();
        }

        // Check approve_status from task_assign
        final taskDetail = controller.currentTaskDetail.value!;
        final taskAssign = taskDetail['task_assign'];
        final approveStatus =
            taskAssign?['approve_status']?.toString().toUpperCase();

        // Only show approve/not approve buttons if approve_status is INREVIEW
        if (approveStatus == 'APPROVED') {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_allItemsReviewed())
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_rounded,
                        color: const Color(0xFFF59E0B),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Please review all items before submitting',
                          style: MyStyles.medium12.copyWith(
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (_allItemsReviewed()) {
                          _showFinalReviewDialog(false);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _allItemsReviewed()
                              ? Colors.red
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.close,
                              color: _allItemsReviewed()
                                  ? Colors.white
                                  : Colors.grey.shade600,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Not Approve',
                              style: MyStyles.semiBold16.copyWith(
                                color: _allItemsReviewed()
                                    ? Colors.white
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (_allItemsReviewed()) {
                          _showFinalReviewDialog(true);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _allItemsReviewed()
                              ? const Color(0xFF10B981)
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check,
                              color: _allItemsReviewed()
                                  ? Colors.white
                                  : Colors.grey.shade600,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Approve Task',
                              style: MyStyles.semiBold16.copyWith(
                                color: _allItemsReviewed()
                                    ? Colors.white
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTaskDetailsSection() {
    final taskDetail = controller.currentTaskDetail.value!;
    final task = taskDetail['task'];
    final taskAssign = taskDetail['task_assign'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF7C3AED).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header - Task name on left, badges on right
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Task Name on the left
              Expanded(
                child: Text(
                  task['task_name'] ?? 'Untitled Task',
                  style: MyStyles.semiBold16.copyWith(
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Badges on the right
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // First row: Task Type and Approve Status
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Task Type Badge with Gradient
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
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
                              color: const Color(0xFF6C63FF).withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          _getTaskTypeText(taskDetail['task_type']),
                          style: MyStyles.medium10.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      // Approve Status Badge (if exists)
                      if (taskAssign != null &&
                          taskAssign['approve_status'] != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getApproveStatusColor(
                                taskAssign['approve_status']),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _getApproveStatusText(taskAssign['approve_status']),
                            style:
                                MyStyles.medium10.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                  // Second row: Current Status Badge
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTaskStatusColor(taskAssign['status']),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      taskAssign['status'] ?? 'IN REVIEW',
                      style: MyStyles.medium10.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Date and time
          Row(
            children: [
              Icon(Icons.calendar_today,
                  size: 16, color: const Color(0xFF6B7280)),
              const SizedBox(width: 6),
              Text(
                _formatDate(taskDetail['task_date']),
                style:
                    MyStyles.medium12.copyWith(color: const Color(0xFF374151)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: const Color(0xFF6B7280)),
              const SizedBox(width: 6),
              Text(
                '${_formatTime(task['from_time'])} - ${_formatTime(task['to_time'])}',
                style:
                    MyStyles.medium12.copyWith(color: const Color(0xFF374151)),
              ),
            ],
          ),

          // Description with HTML rendering
          if (task['task_description'] != null) ...[
            const SizedBox(height: 12),
            Html(
              data: preprocessHtmlForFlutter(task['task_description']),
              style: {
                "*": Style(
                  fontSize: FontSize(14),
                  color: const Color(0xFF374151),
                ),
              },
            ),
          ],

          // Task Reporter
          if (task['created_by_user'] != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person, size: 16, color: const Color(0xFF6B7280)),
                const SizedBox(width: 6),
                Text(
                  'Task Reporter: ',
                  style: MyStyles.medium12
                      .copyWith(color: const Color(0xFF6B7280)),
                ),
                Text(
                  '${task['created_by_user']['name']} (${task['created_by_user']['role']})',
                  style: MyStyles.semiBold12
                      .copyWith(color: const Color(0xFF374151)),
                ),
              ],
            ),
          ],

          // Checklist
          if (taskAssign['checklist'] != null &&
              (taskAssign['checklist'] as List).isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(color: Colors.grey.shade200),
            const SizedBox(height: 8),
            Text(
              'Task Checklist',
              style: MyStyles.semiBold14.copyWith(
                color: const Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            ...((taskAssign['checklist'] as List).map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(
                        (item['completed'] == true)
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        size: 18,
                        color: (item['completed'] == true)
                            ? const Color(0xFF10B981)
                            : const Color(0xFF9CA3AF),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item['name'],
                          style: MyStyles.medium12.copyWith(
                            color: const Color(0xFF374151),
                          ),
                        ),
                      ),
                    ],
                  ),
                ))),
          ],
        ],
      ),
    );
  }

  Widget _buildValidationReviewSection() {
    final taskDetail = controller.currentTaskDetail.value!;
    final task = taskDetail['task'] ?? {};
    final comments = taskDetail['comment'] as List? ?? [];

    // Parse validation requirements from task validation field
    List<Map<String, dynamic>> validationRequirements = [];

    try {
      var validationData = task['validation'] ?? taskDetail['validation'];

      if (validationData != null) {
        // Check if it's already a List or if it's a JSON string
        if (validationData is List) {
          validationRequirements =
              List<Map<String, dynamic>>.from(validationData);
        } else if (validationData is String &&
            validationData.isNotEmpty &&
            validationData != '[]') {
          var parsed = json.decode(validationData);
          if (parsed is List) {
            validationRequirements = List<Map<String, dynamic>>.from(parsed);
          }
        }
      }
    } catch (e) {
      print('Error parsing validation: $e');
    }

    // If no validation requirements found, don't show this section
    if (validationRequirements.isEmpty) {
      return const SizedBox.shrink();
    }

    // Get ALL validation comments and find the latest status for each item
    final validationComments =
        comments.where((c) => c['is_validation'] == 1).toList();

    // Sort comments by creation date (newest first)
    validationComments.sort((a, b) {
      DateTime dateA = DateTime.parse(a['created_at'] ?? '1970-01-01');
      DateTime dateB = DateTime.parse(b['created_at'] ?? '1970-01-01');
      return dateB.compareTo(dateA);
    });

    // Get the latest status for each validation item using smart logic
    Map<String, Map<String, dynamic>> latestItemStatuses = {};
    Map<String, dynamic>? latestSubmission;
    Map<String, dynamic>? latestReview; // reviewer's child comment

    // Process comments to find the latest status for each item
    for (var comment in validationComments) {
      try {
        String descStr = comment['comment_description'] ?? '[]';
        var parsed = json.decode(descStr);
        if (parsed is List) {
          var items = List<Map<String, dynamic>>.from(parsed);

          for (var item in items) {
            String itemName = item['name'] ?? '';
            if (itemName.isNotEmpty) {
              // Only update if we don't have a status yet (since we're going newest first)
              if (!latestItemStatuses.containsKey(itemName)) {
                latestItemStatuses[itemName] = {
                  'status': item['status'] ?? 'PENDING',
                  'value': item['value'] ?? '',
                  'comment_id': comment['comment_id'],
                  'comment_title': comment['comment_title'],
                  'created_at': comment['created_at'],
                };
              }
            }
          }

          if (latestSubmission == null && comment['parent_id'] == null) {
            latestSubmission = comment;
          }
          if (latestReview == null && comment['parent_id'] != null) {
            latestReview = comment;
          }
        }
      } catch (e) {
        print('Error parsing validation comment: $e');
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Review Items Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.fact_check,
                  color: Color(0xFF7C3AED),
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Review Items',
                style: MyStyles.semiBold16.copyWith(
                  color: const Color(0xFF374151),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${validationRequirements.length} ${validationRequirements.length == 1 ? 'Item' : 'Items'}',
                  style: MyStyles.medium10.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),

          if (latestSubmission != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Text(
                        'Submitted By: ${latestSubmission['user']?['name'] ?? 'Unknown'}',
                        style:
                            MyStyles.medium12.copyWith(color: Colors.grey[600]),
                      ),
                      Text(
                        ' (${latestSubmission['user']?['role'] ?? 'USER'})',
                        style:
                            MyStyles.medium10.copyWith(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Text(
                        'Last Submission: ${_formatDate(latestSubmission['created_at'])}',
                        style:
                            MyStyles.medium12.copyWith(color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (latestReview != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_user,
                        size: 16, color: Colors.blue[600]),
                    const SizedBox(width: 8),
                    Text(
                      'Reviewed By: ${latestReview['user']?['name'] ?? 'Unknown'}',
                      style:
                          MyStyles.medium12.copyWith(color: Colors.blue[700]),
                    ),
                    Text(
                      ' (${latestReview['user']?['role'] ?? 'ADMIN'})',
                      style:
                          MyStyles.medium10.copyWith(color: Colors.blue[500]),
                    ),
                  ],
                ),
              ),
            ],
          ],

          const SizedBox(height: 16),

          // Smart Validation Items List - showing current status with approval logic
          ...validationRequirements.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> requirement = entry.value;
            String itemName = requirement['name'] ?? 'Unknown';

            // Get the latest status for this item
            var itemStatus = latestItemStatuses[itemName];

            return _buildSmartValidationItem(requirement, itemStatus, index);
          }).toList(),

          // Show approval summary if all items are approved
          if (latestItemStatuses.isNotEmpty &&
              latestItemStatuses.values
                  .every((status) => status['status'] == 'APPROVED')) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'All approvals done. This task is successfully completed.',
                      style: MyStyles.semiBold12
                          .copyWith(color: Colors.green.shade700),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSmartValidationItem(Map<String, dynamic> requirement,
      Map<String, dynamic>? itemStatus, int index) {
    final itemName = requirement['name'] ?? 'Unknown';
    final currentStatus = itemStatus?['status'] ?? 'PENDING';
    final hasSubmission = itemStatus != null;

    // Determine the overall status color
    Color statusColor;

    switch (currentStatus.toUpperCase()) {
      case 'APPROVED':
        statusColor = Colors.green;
        break;
      case 'REJECTED':
        statusColor = Colors.red;
        break;
      case 'INREVIEW':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info box at TOP if this was rejected and user resubmitted
          if (currentStatus.toUpperCase() == 'REJECTED') ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.10),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'User has resubmitted the File as previous submission was rejected.',
                      style: MyStyles.medium12.copyWith(
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Item Header with Status
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _getValidationItemIconColor(itemName).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  _getValidationIcon(itemName),
                  size: 16,
                  color: _getValidationItemIconColor(itemName),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _getValidationItemDisplayName(itemName),
                style: MyStyles.medium14.copyWith(
                  color: const Color(0xFF374151),
                ),
              ),
              const Spacer(),
              if (currentStatus.toUpperCase() == 'APPROVED')
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle,
                          size: 12, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'APPROVED',
                        style: MyStyles.medium10.copyWith(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                )
              else if (hasSubmission)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.pending_outlined,
                          size: 12, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'To Approve',
                        style: MyStyles.medium10.copyWith(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          // Show reviewer's decision if made
          if (validationStatuses[index] != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: validationStatuses[index] == 'APPROVED'
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Reviewer: ${validationStatuses[index]?.toUpperCase() ?? 'PENDING'}',
                style: MyStyles.medium10.copyWith(
                  color: validationStatuses[index] == 'APPROVED'
                      ? Colors.green
                      : Colors.red,
                  fontSize: 10,
                ),
              ),
            ),
          ],

          // Show submission details (file) first
          if (hasSubmission && itemStatus['value'] != null) ...[
            const SizedBox(height: 8),
            if ((itemName == 'FILE' ||
                    itemName == 'IMAGE' ||
                    itemName == 'VIDEO' ||
                    itemName == 'AUDIO') &&
                itemStatus['value'] != 'COMPLETED') ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getFileTypeIcon(itemStatus['value']),
                      color: _getFileTypeColor(itemStatus['value']),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getFileTypeName(itemStatus['value']),
                            style: MyStyles.medium12.copyWith(
                              color: const Color(0xFF374151),
                            ),
                          ),
                          Text(
                            'Tap to view file',
                            style: MyStyles.medium10.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openFile(itemStatus['value']),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      color: Colors.blue,
                    ),
                  ],
                ),
              ),
            ] else if (itemName == 'CHECKLIST') ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.task_alt,
                      color: Colors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Checklist completed',
                      style: MyStyles.medium12.copyWith(
                        color: const Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],

          // Approve / Not Approve buttons appear after file
          if (hasSubmission &&
              validationStatuses[index] == null &&
              currentStatus.toUpperCase() != 'APPROVED') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                // Not Approve Button
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        validationStatuses[index] = 'REJECTED';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red, width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.close, color: Colors.red, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Not Approve',
                            style:
                                MyStyles.medium12.copyWith(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Approve Button
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        validationStatuses[index] = 'APPROVED';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green, width: 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check,
                              color: Colors.green, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            'Approve',
                            style:
                                MyStyles.medium12.copyWith(color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewHistorySection() {
    final taskDetail = controller.currentTaskDetail.value!;
    final comments = taskDetail['comment'] as List? ?? [];

    // Filter validation comments for history
    final historyComments =
        comments.where((c) => c['is_validation'] == 1).toList();

    if (historyComments.isEmpty) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: Colors.grey[600], size: 18),
                const SizedBox(width: 8),
                Text(
                  'Submission History',
                  style: MyStyles.semiBold14.copyWith(
                    color: const Color(0xFF374151),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Previous submissions and reviews will appear here',
              style: MyStyles.medium12.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    // Get hierarchical comments structure
    final hierarchicalComments = _getHierarchicalComments(historyComments);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, color: const Color(0xFF7C3AED), size: 18),
              const SizedBox(width: 8),
              Text(
                'Submission History',
                style: MyStyles.semiBold14.copyWith(
                  color: const Color(0xFF374151),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${historyComments.length} ${historyComments.length == 1 ? 'Submission' : 'Submissions'}',
                  style: MyStyles.medium10.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hierarchical History Timeline
          ...hierarchicalComments.map((hierarchicalComment) {
            return _buildHierarchicalHistoryItem(hierarchicalComment);
          }).toList(),
        ],
      ),
    );
  }

  // Helper method to organize comments hierarchically
  List<Map<String, dynamic>> _getHierarchicalComments(List<dynamic> comments) {
    List<Map<String, dynamic>> parentComments = [];
    Map<String, List<Map<String, dynamic>>> childCommentsMap = {};

    // Separate parent and child comments
    for (var comment in comments) {
      if (comment['parent_id'] == null) {
        parentComments.add(Map<String, dynamic>.from(comment));
      } else {
        String parentId = comment['parent_id'];
        if (!childCommentsMap.containsKey(parentId)) {
          childCommentsMap[parentId] = [];
        }
        childCommentsMap[parentId]!.add(Map<String, dynamic>.from(comment));
      }
    }

    // Sort parent comments by date (newest first)
    parentComments.sort((a, b) {
      DateTime dateA = DateTime.parse(a['created_at'] ?? '1970-01-01');
      DateTime dateB = DateTime.parse(b['created_at'] ?? '1970-01-01');
      return dateB.compareTo(dateA);
    });

    // Build hierarchical structure
    List<Map<String, dynamic>> hierarchicalComments = [];

    for (int i = 0; i < parentComments.length; i++) {
      var parentComment = parentComments[i];
      bool isLastParent = i == parentComments.length - 1;

      // Add parent comment
      hierarchicalComments.add({
        'comment': parentComment,
        'isChild': false,
        'level': 0,
        'isLast': false,
        'hasChildren':
            childCommentsMap.containsKey(parentComment['comment_id']),
      });

      // Add child comments if they exist
      if (childCommentsMap.containsKey(parentComment['comment_id'])) {
        var childComments = childCommentsMap[parentComment['comment_id']]!;
        // Sort child comments by date (oldest first for chronological order)
        childComments.sort((a, b) {
          DateTime dateA = DateTime.parse(a['created_at'] ?? '1970-01-01');
          DateTime dateB = DateTime.parse(b['created_at'] ?? '1970-01-01');
          return dateA.compareTo(dateB);
        });

        for (int j = 0; j < childComments.length; j++) {
          bool isLastChild = j == childComments.length - 1;
          hierarchicalComments.add({
            'comment': childComments[j],
            'isChild': true,
            'level': 1,
            'isLast': isLastChild && isLastParent,
            'parentId': parentComment['comment_id'],
          });
        }
      } else {
        // Update last parent if no children
        hierarchicalComments.last['isLast'] = isLastParent;
      }
    }

    return hierarchicalComments;
  }

  Widget _buildHierarchicalHistoryItem(
      Map<String, dynamic> hierarchicalComment) {
    final comment = hierarchicalComment['comment'] as Map<String, dynamic>;
    final isChild = hierarchicalComment['isChild'] as bool;
    final level = hierarchicalComment['level'] as int;
    final isLast = hierarchicalComment['isLast'] as bool;

    final user = comment['user'] ?? {};
    final userName = user['name'] ?? 'Unknown';
    final userRole = user['role'] ?? 'USER';
    final createdAt = comment['created_at'] ?? '';
    final commentTitle = comment['comment_title'] ?? 'Submission';

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator with hierarchy
          Column(
            children: [
              // Show connection line for child comments
              if (isChild) ...[
                Container(
                  width: 2,
                  height: 15,
                  color: Colors.grey.shade300,
                ),
                Container(
                  width: 12,
                  height: 2,
                  color: Colors.grey.shade300,
                ),
              ],
              Container(
                width: isChild ? 6 : 8,
                height: isChild ? 6 : 8,
                margin: EdgeInsets.only(left: isChild ? 6 : 0),
                decoration: BoxDecoration(
                  color: isChild
                      ? const Color(0xFF10B981)
                      : const Color(0xFF7C3AED),
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 40,
                  color: Colors.grey.shade300,
                  margin: const EdgeInsets.only(top: 4),
                ),
            ],
          ),
          const SizedBox(width: 12),

          // Content with proper indentation
          Expanded(
            child: Container(
              margin: EdgeInsets.only(left: level * 16.0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isChild ? Colors.green.shade50 : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isChild ? Colors.green.shade200 : Colors.grey.shade200,
                  width: isChild ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      // Show reply indicator for child comments
                      if (isChild) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'REVIEW',
                            style: MyStyles.medium10.copyWith(
                              color: Colors.white,
                              fontSize: 8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: (isChild
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF7C3AED))
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          isChild
                              ? (userRole == 'ADMIN' || userRole == 'MANAGER'
                                  ? Icons.admin_panel_settings
                                  : Icons.rate_review)
                              : Icons.assignment_turned_in,
                          size: 14,
                          color: isChild
                              ? const Color(0xFF10B981)
                              : const Color(0xFF7C3AED),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        userName,
                        style: MyStyles.semiBold12.copyWith(
                          color: const Color(0xFF374151),
                          fontSize: isChild ? 11 : 12,
                        ),
                      ),
                      Text(
                        ' ($userRole)',
                        style: MyStyles.medium10.copyWith(
                          color: Colors.grey[600],
                          fontSize: isChild ? 9 : 10,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatDate(createdAt),
                        style: MyStyles.medium10.copyWith(
                          color: Colors.grey[500],
                          fontSize: isChild ? 9 : 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Comment title
                  Text(
                    commentTitle,
                    style: MyStyles.medium12.copyWith(
                      color: const Color(0xFF374151),
                      fontSize: isChild ? 11 : 12,
                    ),
                  ),

                  // Show validation items with status
                  if (comment['comment_description'] != null) ...[
                    const SizedBox(height: 8),
                    _buildValidationItemsDisplay(
                        comment['comment_description'], isChild),
                  ],

                  // Add parent-child connection indicator for review comments
                  if (isChild) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF10B981).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.reply,
                            size: 12,
                            color: const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Review feedback for submission',
                            style: MyStyles.medium10.copyWith(
                              color: const Color(0xFF10B981),
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Method to display validation items with their status
  Widget _buildValidationItemsDisplay(String commentDescription, bool isChild) {
    try {
      var items = json.decode(commentDescription) as List;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...items.map((item) {
            String itemName = item['name'] ?? '';
            String itemStatus = item['status'] ?? '';
            String itemValue = item['value'] ?? '';

            Color statusColor;
            IconData statusIcon;

            switch (itemStatus.toUpperCase()) {
              case 'APPROVED':
                statusColor = const Color(0xFF10B981);
                statusIcon = Icons.check_circle;
                break;
              case 'REJECTED':
                statusColor = Colors.red;
                statusIcon = Icons.cancel;
                break;
              case 'INREVIEW':
                statusColor = const Color(0xFFF59E0B);
                statusIcon = Icons.pending;
                break;
              default:
                statusColor = Colors.grey;
                statusIcon = Icons.help_outline;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: statusColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    statusIcon,
                    color: statusColor,
                    size: isChild ? 14 : 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          itemName == 'FILE'
                              ? 'File Upload'
                              : itemName == 'CHECKLIST'
                                  ? 'Checklist'
                                  : itemName,
                          style: MyStyles.semiBold12.copyWith(
                            color: Colors.black87,
                            fontSize: isChild ? 10 : 11,
                          ),
                        ),
                        if (itemValue != 'COMPLETED' &&
                            itemValue.isNotEmpty &&
                            itemName == 'FILE') ...[
                          const SizedBox(height: 2),
                          Text(
                            _getFileTypeName(itemValue),
                            style: MyStyles.medium10.copyWith(
                              color: Colors.black54,
                              fontSize: isChild ? 8 : 9,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      _getStatusText(itemStatus),
                      style: MyStyles.medium10.copyWith(
                        color: Colors.white,
                        fontSize: isChild ? 7 : 8,
                      ),
                    ),
                  ),
                  if (itemName == 'FILE' &&
                      itemValue.isNotEmpty &&
                      itemValue != 'COMPLETED') ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _openFile(itemValue),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Icon(
                          Icons.open_in_new,
                          color: Colors.blue,
                          size: isChild ? 12 : 14,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        ],
      );
    } catch (e) {
      // Fallback for simple text descriptions
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'Submission details',
          style: MyStyles.medium10.copyWith(
            color: Colors.blue,
            fontSize: isChild ? 9 : 10,
          ),
        ),
      );
    }
  }

  Widget _buildHistoryItem(Map<String, dynamic> comment, bool isLast) {
    final user = comment['user'] ?? {};
    final userName = user['name'] ?? 'Unknown';
    final userRole = user['role'] ?? 'USER';
    final createdAt = comment['created_at'] ?? '';
    final commentTitle = comment['comment_title'] ?? 'Submission';

    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF7C3AED),
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 40,
                  color: Colors.grey.shade300,
                  margin: const EdgeInsets.only(top: 4),
                ),
            ],
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C3AED).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          userRole == 'MANAGER'
                              ? Icons.person
                              : Icons.assignment_turned_in,
                          size: 14,
                          color: const Color(0xFF7C3AED),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        userName,
                        style: MyStyles.semiBold12.copyWith(
                          color: const Color(0xFF374151),
                        ),
                      ),
                      Text(
                        ' ($userRole)',
                        style: MyStyles.medium10.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatDate(createdAt),
                        style: MyStyles.medium10.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Comment title
                  Text(
                    commentTitle,
                    style: MyStyles.medium12.copyWith(
                      color: const Color(0xFF374151),
                    ),
                  ),

                  // Show submission items count if available
                  if (comment['comment_description'] != null) ...[
                    const SizedBox(height: 6),
                    Builder(
                      builder: (context) {
                        try {
                          var items = json
                              .decode(comment['comment_description']) as List;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${items.length} items submitted',
                              style: MyStyles.medium10
                                  .copyWith(color: Colors.blue),
                            ),
                          );
                        } catch (e) {
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return dateStr;
    }
  }

  void _showFinalReviewDialog(bool isApprove) {
    final TextEditingController remarksController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color:
                            (isApprove ? const Color(0xFF10B981) : Colors.red)
                                .withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isApprove ? Icons.check_circle : Icons.cancel,
                        color: isApprove ? const Color(0xFF10B981) : Colors.red,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${isApprove ? 'Approve' : 'Not Approve'} Task Review',
                        style: MyStyles.semiBold16.copyWith(
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  'Are you sure you want to ${isApprove ? 'approve' : 'not approve'} this task?',
                  style: MyStyles.medium14.copyWith(
                    color: const Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 16),

                // Remarks field
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remarks (Optional)',
                      style: MyStyles.semiBold12.copyWith(
                        color: const Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: remarksController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: isApprove
                            ? 'Add any additional comments or feedback...'
                            : 'Please provide reason for not approving...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                    // const SizedBox(height: 8),
                    // Text(
                    //   'Your remarks will be visible to the task user',
                    //   style: MyStyles.medium10.copyWith(
                    //     color: const Color(0xFF9CA3AF),
                    //   ),
                    // ),
                  ],
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: MyStyles.medium14.copyWith(
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _handleFinalReview(isApprove, remarksController.text);
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor:
                              isApprove ? const Color(0xFF10B981) : Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isApprove ? 'Approve' : 'Not Approve',
                          style: MyStyles.semiBold14.copyWith(
                            color: Colors.white,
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

  void _handleFinalReview(bool isApprove, String remarks) async {
    try {
      final taskDetail = controller.currentTaskDetail.value;
      if (taskDetail == null) return;

      final task = taskDetail['task'] ?? {};
      final taskAssign = taskDetail['task_assign'] ?? {};

      // Get IDs from top level of taskDetail, not from inside task object
      final taskId = taskDetail['task_id']?.toString() ?? '';
      final scheduleId =
          taskDetail['task_schedule_id']?.toString() ?? taskScheduleId;
      // Get user_id from task_assign (the user who submitted the task)
      final submittedUserId = taskAssign['user_id']?.toString() ?? '';
      final comments = taskDetail['comment'] as List? ?? [];

      print('');
      print('🔍 DEBUG: Task IDs');
      print('  taskId: $taskId');
      print('  scheduleId: $scheduleId');
      print('  submittedUserId (task_assign.user_id): $submittedUserId');
      print('');

      // Show loading
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Parse validation requirements
      List<Map<String, dynamic>> validationRequirements = [];
      try {
        var validationData = task['validation'] ?? taskDetail['validation'];

        if (validationData != null) {
          // Check if it's already a List or if it's a JSON string
          if (validationData is List) {
            validationRequirements =
                List<Map<String, dynamic>>.from(validationData);
          } else if (validationData is String &&
              validationData.isNotEmpty &&
              validationData != '[]') {
            var parsed = json.decode(validationData);
            if (parsed is List) {
              validationRequirements = List<Map<String, dynamic>>.from(parsed);
            }
          }
        }
      } catch (e) {
        print('Error parsing validation: $e');
      }

      // Get latest submission comment for parent_id
      final validationComments =
          comments.where((c) => c['is_validation'] == 1).toList();
      validationComments.sort((a, b) {
        DateTime dateA = DateTime.parse(a['created_at'] ?? '1970-01-01');
        DateTime dateB = DateTime.parse(b['created_at'] ?? '1970-01-01');
        return dateB.compareTo(dateA);
      });

      String parentCommentId = '';
      Map<String, Map<String, dynamic>> latestItemStatuses = {};

      if (validationComments.isNotEmpty) {
        parentCommentId = validationComments.first['comment_id'] ?? '';

        // Build map of latest item statuses
        for (var comment in validationComments) {
          try {
            String descStr = comment['comment_description'] ?? '[]';
            var parsed = json.decode(descStr);
            if (parsed is List) {
              var items = List<Map<String, dynamic>>.from(parsed);
              for (var item in items) {
                String itemName = item['name'] ?? '';
                if (itemName.isNotEmpty &&
                    !latestItemStatuses.containsKey(itemName)) {
                  latestItemStatuses[itemName] = {
                    'status': item['status'] ?? 'PENDING',
                    'value': item['value'] ?? '',
                  };
                }
              }
            }
          } catch (e) {
            print('Error parsing comment: $e');
          }
        }
      }

      // Build validation data with reviewer decisions
      List<Map<String, dynamic>> validationData = [];
      for (int i = 0; i < validationRequirements.length; i++) {
        String itemName = validationRequirements[i]['name'] ?? '';
        var itemStatus = latestItemStatuses[itemName];

        // Use reviewer's decision if available, otherwise use submitted status
        String finalStatus = 'PENDING';
        String itemValue = '';

        if (validationStatuses[i] != null) {
          // Reviewer made a decision
          finalStatus =
              validationStatuses[i] == 'APPROVED' ? 'APPROVED' : 'REJECTED';
        } else if (itemStatus != null) {
          // Use submitted status
          finalStatus = itemStatus['status'] ?? 'PENDING';
        }

        if (itemStatus != null) {
          itemValue = itemStatus['value'] ?? '';
        }

        validationData.add({
          'name': itemName,
          'status': finalStatus,
          'value': itemValue,
        });
      }

      // API Call #1: Create review comment with validation statuses
      final commentTitle = isApprove
          ? (remarks.isNotEmpty ? 'Approved - $remarks' : 'Approved')
          : (remarks.isNotEmpty ? 'Not Approved - $remarks' : 'Not Approved');

      print('🔄 Step 1: Calling createReviewComment API...');
      bool commentSuccess = await controller.createReviewComment(
        taskScheduleId: scheduleId,
        taskId: taskId,
        commentTitle: commentTitle,
        validationData: validationData,
        parentCommentId: parentCommentId,
      );

      print('✅ Step 1 completed: commentSuccess = $commentSuccess');

      if (!commentSuccess) {
        print('❌ Comment API failed, closing loading and showing error');
        Get.back(); // Close loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to submit review',
              style: MyStyles.medium14.copyWith(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // API Call #2: Update task status
      print('🔄 Step 2: Calling updateTaskStatus API...');
      bool statusSuccess = await controller.updateTaskStatus(
        taskScheduleId: scheduleId,
        taskId: taskId,
        userId: submittedUserId,
        status: isApprove ? 'COMPLETED' : 'INREVIEW',
        subStatus: isApprove ? 'APPROVED' : 'NOT_APPROVED',
      );

      print('✅ Step 2 completed: statusSuccess = $statusSuccess');
      print('🔄 Step 3: Closing loading dialog...');
      Get.back(); // Close loading

      if (statusSuccess) {
        print('✅ Status update successful, refreshing list...');
        // Refresh the task list to show updated status
        await controller.getTaskRequestList();
        print('✅ List refreshed successfully');

        // Show success message
        print('✅ Showing success message and navigating back...');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Task ${isApprove ? 'approved' : 'not approved'} successfully',
              style: MyStyles.medium14.copyWith(color: Colors.white),
            ),
            backgroundColor:
                isApprove ? const Color(0xFF10B981) : const Color(0xFF10B981),
          ),
        );

        // Go back to list with refreshed data
        Get.back();
        print('✅ Navigation complete');
      } else {
        print('⚠️ Status update failed, showing warning message');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Review submitted but status update failed',
              style: MyStyles.medium14.copyWith(color: Colors.white),
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e, stackTrace) {
      print('❌❌❌ EXCEPTION in _handleFinalReview ❌❌❌');
      print('Error: $e');
      print('Stack trace: $stackTrace');
      print('❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌');
      Get.back(); // Close loading if open
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'An error occurred: $e',
            style: MyStyles.medium14.copyWith(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  bool _allItemsReviewed() {
    final taskDetail = controller.currentTaskDetail.value;
    if (taskDetail == null) return false;

    // Get validation requirements count
    final task = taskDetail['task'] ?? {};
    final comments = taskDetail['comment'] as List? ?? [];
    List<Map<String, dynamic>> validationRequirements = [];

    try {
      var validationData = task['validation'] ?? taskDetail['validation'];

      if (validationData != null) {
        // Check if it's already a List or if it's a JSON string
        if (validationData is List) {
          validationRequirements =
              List<Map<String, dynamic>>.from(validationData);
        } else if (validationData is String &&
            validationData.isNotEmpty &&
            validationData != '[]') {
          var parsed = json.decode(validationData);
          if (parsed is List) {
            validationRequirements = List<Map<String, dynamic>>.from(parsed);
          }
        }
      }
    } catch (e) {
      print('Error parsing validation: $e');
    }

    if (validationRequirements.isEmpty) return true;

    // Get validation comments
    final validationComments =
        comments.where((c) => c['is_validation'] == 1).toList();

    if (validationComments.isEmpty) return false; // No submissions yet

    // Sort comments by creation date (newest first)
    validationComments.sort((a, b) {
      DateTime dateA = DateTime.parse(a['created_at'] ?? '1970-01-01');
      DateTime dateB = DateTime.parse(b['created_at'] ?? '1970-01-01');
      return dateB.compareTo(dateA);
    });

    // Get the latest status for each validation item
    Map<String, Map<String, dynamic>> latestItemStatuses = {};
    for (var comment in validationComments) {
      try {
        String descStr = comment['comment_description'] ?? '[]';
        var parsed = json.decode(descStr);
        if (parsed is List) {
          var items = List<Map<String, dynamic>>.from(parsed);
          for (var item in items) {
            String itemName = item['name'] ?? '';
            if (itemName.isNotEmpty) {
              // Only update if we don't have a status yet (newest first)
              if (!latestItemStatuses.containsKey(itemName)) {
                latestItemStatuses[itemName] = {
                  'status': item['status'] ?? 'PENDING',
                  'value': item['value'] ?? '',
                };
              }
            }
          }
        }
      } catch (e) {
        print('Error parsing validation comment: $e');
      }
    }

    // Check each requirement to see if it needs reviewer action
    for (int i = 0; i < validationRequirements.length; i++) {
      String itemName = validationRequirements[i]['name'] ?? '';
      Map<String, dynamic>? itemStatus = latestItemStatuses[itemName];

      // Skip if not submitted
      if (itemStatus == null) continue;

      String currentStatus = itemStatus['status'] ?? 'PENDING';

      // If already APPROVED, no need for reviewer action
      if (currentStatus.toUpperCase() == 'APPROVED') continue;

      // For other statuses (INREVIEW, NOT APPROVED), check if reviewer has made a decision
      String reviewStatus = validationStatuses[i] ?? 'PENDING';
      if (reviewStatus == 'PENDING') {
        return false; // This item needs reviewer action
      }
    }

    // All items that need review have been reviewed
    return true;
  }

  Color _getValidationItemColor(String status) {
    switch (status) {
      case 'APPROVED':
        return const Color(0xFF10B981);
      case 'REJECTED':
        return Colors.red;
      default:
        return const Color(0xFFF59E0B);
    }
  }

  IconData _getValidationIcon(String type) {
    switch (type) {
      case 'IMAGE':
        return Icons.image_outlined;
      case 'VIDEO':
        return Icons.videocam_outlined;
      case 'AUDIO':
        return Icons.audiotrack_outlined;
      case 'FILE':
        return Icons.insert_drive_file_outlined;
      case 'CHECKLIST':
        return Icons.checklist_outlined;
      default:
        return Icons.attach_file;
    }
  }

  String _getValidationItemDisplayName(String type) {
    switch (type) {
      case 'IMAGE':
        return 'Image File';
      case 'VIDEO':
        return 'Video File';
      case 'AUDIO':
        return 'Audio File';
      case 'FILE':
        return 'File Upload';
      case 'CHECKLIST':
        return 'Checklist';
      default:
        return type;
    }
  }

  Color _getValidationItemIconColor(String type) {
    switch (type) {
      case 'IMAGE':
        return const Color(0xFF10B981); // Green
      case 'VIDEO':
        return const Color(0xFF7C3AED); // Purple
      case 'AUDIO':
        return const Color(0xFFF59E0B); // Orange
      case 'FILE':
        return const Color(0xFF3B82F6); // Blue
      case 'CHECKLIST':
        return const Color(0xFF059669); // Teal
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'APPROVED':
        return Icons.check_circle;
      case 'REJECTED':
        return Icons.cancel;
      default:
        return Icons.hourglass_empty;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'APPROVED':
        return 'Approved';
      case 'REJECTED':
        return 'Not Approved';
      default:
        return 'Pending Review';
    }
  }

  String _formatTime(String? timeStr) {
    if (timeStr == null) return '';
    try {
      final time = DateFormat('HH:mm:ss').parse(timeStr);
      return DateFormat('hh:mm a').format(time);
    } catch (e) {
      return timeStr;
    }
  }

  bool _isImageFile(String filePath) {
    final lower = filePath.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.bmp');
  }

  void _openFile(String filePath) {
    if (filePath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File path not found')),
      );
      return;
    }
    final fileUrl = '${EndPoints.taskRequestFileBaseUrl}/$filePath';
    if (_isImageFile(filePath)) {
      _showImageDialog(fileUrl);
    } else {
      _openInBrowser(fileUrl);
    }
  }

  Future<void> _openInBrowser(String fileUrl) async {
    try {
      final uri = Uri.parse(fileUrl);
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening file: $e')),
        );
      }
    }
  }

  void _showImageDialog(String imageUrl) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            // Image with pinch-to-zoom
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 5.0,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: double.infinity,
                      height: 300,
                      color: Colors.black,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: double.infinity,
                    height: 200,
                    color: Colors.grey.shade900,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.broken_image,
                            color: Colors.white54, size: 48),
                        SizedBox(height: 8),
                        Text('Failed to load image',
                            style: TextStyle(color: Colors.white54)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Close button
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ),
            ),
            // Open in browser button
            Positioned(
              top: 8,
              left: 8,
              child: GestureDetector(
                onTap: () => _openInBrowser(imageUrl),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.open_in_browser,
                          color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text('Open in browser',
                          style: TextStyle(color: Colors.white, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFileTypeIcon(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return Icons.image;
      case 'mp4':
      case 'avi':
      case 'mov':
        return Icons.video_file;
      case 'mp3':
      case 'wav':
      case 'aac':
        return Icons.audio_file;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileTypeColor(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return const Color(0xFFDC2626);
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return const Color(0xFF10B981);
      case 'mp4':
      case 'avi':
      case 'mov':
        return const Color(0xFF7C3AED);
      case 'mp3':
      case 'wav':
      case 'aac':
        return const Color(0xFFF59E0B);
      case 'doc':
      case 'docx':
        return const Color(0xFF3B82F6);
      case 'xls':
      case 'xlsx':
        return const Color(0xFF059669);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _getFileTypeName(String filePath) {
    final extension = filePath.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return 'PDF Document';
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return 'Image File';
      case 'mp4':
      case 'avi':
      case 'mov':
        return 'Video File';
      case 'mp3':
      case 'wav':
      case 'aac':
        return 'Audio File';
      case 'doc':
      case 'docx':
        return 'Word Document';
      case 'xls':
      case 'xlsx':
        return 'Excel Spreadsheet';
      default:
        return 'File Attachment';
    }
  }

  // Removed _getTaskTypeColor - now using gradient in the UI

  Color _getApproveStatusColor(String? status) {
    switch (status?.toUpperCase()) {
      case 'APPROVED':
        return const Color(0xFF10B981); // Green
      case 'NOT_APPROVED':
      case 'NOTAPPROVED':
      case 'REJECTED':
        return const Color(0xFFEF4444); // Red
      case 'INREVIEW':
      case 'IN_REVIEW':
        return const Color(0xFFF59E0B); // Orange
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }

  String _getApproveStatusText(String? status) {
    switch (status?.toUpperCase()) {
      case 'APPROVED':
        return 'APPROVED';
      case 'NOT_APPROVED':
      case 'NOTAPPROVED':
        return 'NOT APPROVED';
      case 'REJECTED':
        return 'REJECTED';
      case 'INREVIEW':
      case 'IN_REVIEW':
        return 'IN REVIEW';
      default:
        return status?.toUpperCase() ?? 'PENDING';
    }
  }

  String _getTaskTypeText(String? taskType) {
    switch (taskType?.toLowerCase()) {
      case 'regular':
        return 'ROUTINE';
      case 'irregular':
        return 'UNROUTINE';
      default:
        return taskType?.toUpperCase() ?? 'UNKNOWN';
    }
  }

  Color _getTaskStatusColor(String? status) {
    switch (status?.toUpperCase()) {
      case 'COMPLETED':
      case 'DONE':
        return const Color(0xFF10B981); // Green
      case 'IN_PROGRESS':
      case 'INPROGRESS':
      case 'PROGRESS':
        return const Color(0xFF3B82F6); // Blue
      case 'PENDING':
      case 'WAITING':
        return const Color(0xFFF59E0B); // Orange
      case 'INREVIEW':
      case 'IN_REVIEW':
      case 'REVIEW':
        return const Color(0xFF7C3AED); // Purple
      case 'REJECTED':
      case 'CANCELLED':
        return const Color(0xFFEF4444); // Red
      case 'ON_HOLD':
      case 'HOLD':
        return const Color(0xFF8B5CF6); // Purple variant
      default:
        return const Color(0xFF6B7280); // Gray for unknown
    }
  }
}
