import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:opsifi_flutter/controller/task_request/task_request_controller.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/task_list_item.dart';
import 'package:opsifi_flutter/model/response/task_detail/task_model.dart';

class TaskRequestListScreen extends StatefulWidget {
  const TaskRequestListScreen({super.key});

  @override
  State<TaskRequestListScreen> createState() => _TaskRequestListScreenState();
}

class _TaskRequestListScreenState extends State<TaskRequestListScreen> {
  final TaskRequestController controller = Get.put(TaskRequestController());

  // Approve status filter
  String selectedApproveStatusFilter = "ALL";

  @override
  void initState() {
    super.initState();
    controller.getTaskRequestList();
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
          'Tasks To Approve',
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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Approve Status Filter Chips
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildApproveStatusChip('ALL', 'All', Icons.list_rounded),
                  _buildApproveStatusChip(
                      'NOT_APPROVED', 'Not Approved', Icons.cancel),
                  _buildApproveStatusChip(
                      'APPROVED', 'Approved', Icons.check_circle),
                ],
              ),
            ),
            // Task List
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return Center(
                    child: Lottie.asset(
                      'assets/Loading.json',
                      width: 120,
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  );
                }

                if (controller.taskRequestList.isEmpty) {
                  return _buildEmptyState();
                }

                // Merge both task lists from response
                List<TasksItem> allTasks = [];

                // Add regular tasks
                if (controller.taskRequestListResponse.value?.data
                        ?.regularTasksList !=
                    null) {
                  allTasks.addAll(controller
                      .taskRequestListResponse.value!.data!.regularTasksList!);
                }

                // Add irregular tasks
                if (controller.taskRequestListResponse.value?.data
                        ?.irregularTasksList !=
                    null) {
                  allTasks.addAll(controller.taskRequestListResponse.value!
                      .data!.irregularTasksList!);
                }

                return RefreshIndicator(
                  color: const Color(0xFF7C3AED),
                  onRefresh: () async {
                    await controller.getTaskRequestList(
                      approveStatus: selectedApproveStatusFilter,
                    );
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    itemCount: allTasks.length,
                    itemBuilder: (context, index) {
                      final task = allTasks[index];
                      final isRoutine = controller.taskRequestListResponse.value
                              ?.data?.regularTasksList
                              ?.contains(task) ??
                          false;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12, top: 8),
                        child: TaskListItem(
                          task: task,
                          isRoutine: isRoutine,
                          showStatus: true,
                          isRequestedTask:
                              true, // Enable task request navigation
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
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.rate_review_outlined,
            size: 80,
            color: const Color(0xFF9CA3AF),
          ),
          const SizedBox(height: 16),
          Text(
            'No pending requests',
            style: MyStyles.semiBold18.copyWith(
              color: const Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'There are no tasks awaiting your review.',
            style: MyStyles.medium14.copyWith(
              color: const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Build approve status filter chip
  Widget _buildApproveStatusChip(String status, String label, IconData icon) {
    bool isSelected = selectedApproveStatusFilter == status;
    Color chipColor;

    switch (status) {
      case 'APPROVED':
        chipColor = const Color(0xFF10B981);
        break;
      case 'NOT_APPROVED':
        chipColor = Colors.red;
        break;
      default:
        chipColor = const Color(0xFF7C3AED);
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              selectedApproveStatusFilter = status;
            });
            controller.getTaskRequestList(
              approveStatus: selectedApproveStatusFilter,
            );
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
}
