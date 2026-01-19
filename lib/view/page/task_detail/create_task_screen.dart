import 'package:bkd_flutter/controller/create_task/create_task_controller.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/custom_elevated_button.dart';
import 'package:bkd_flutter/view/widget/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen>
    with SingleTickerProviderStateMixin {
  final CreateTaskController controller =
      Get.isRegistered<CreateTaskController>()
          ? Get.find<CreateTaskController>()
          : Get.put(CreateTaskController(), permanent: true);
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();
    controller.managerList();
    controller.groupList();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: const Color(0xFF2D3748),
            size: 18,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Create New Task',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2D3748),
                letterSpacing: 0.3,
              ),
            ),
            Text(
              'Fill in the details below',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF718096),
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
        centerTitle: false,
        toolbarHeight: 70,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFE2E8F0).withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Task Assignee Type - User or Workflow
                  _buildSectionTitle('Task Assignee Type'),
                  const SizedBox(height: 10),
                  Obx(() => Row(
                        children: [
                          Expanded(
                            child: _buildRadioOption(
                              'User',
                              controller.assigneeType.value == 'User',
                              () {
                                controller.assigneeType.value = 'User';
                              },
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildRadioOption(
                              'Workflow',
                              controller.assigneeType.value == 'Workflow',
                              () {
                                controller.assigneeType.value = 'Workflow';
                                controller.taskType.value = 'UN-ROUTINE';
                                controller.isRepeatableTask.value = false;
                                controller.getWorkflowList();
                              },
                            ),
                          ),
                        ],
                      )),
                  const SizedBox(height: 15),

                  // Workflow Dropdown - Show only when Workflow is selected
                  Obx(() {
                    if (controller.assigneeType.value == 'Workflow') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Workflow'),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FAFC),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Obx(() {
                              if (controller.isLoadingWorkflows.value) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  AppColor.appPrimary),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Loading workflows...',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(0xFF718096),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final workflows = controller
                                      .workflowList.value?.data?.data
                                      ?.where((w) => w.status == 1)
                                      .toList() ??
                                  [];

                              if (workflows.isEmpty) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Text(
                                    'No workflows available',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: const Color(0xFFA0AEC0),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                );
                              }

                              return DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: controller.selectedWorkflow.value?.id,
                                  hint: Text(
                                    'Select Workflow',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: const Color(0xFFA0AEC0),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  isExpanded: true,
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColor.appPrimary,
                                  ),
                                  items: workflows.map((workflow) {
                                    return DropdownMenuItem<int>(
                                      value: workflow.id,
                                      child: Text(
                                        workflow.workflowName ?? 'Unnamed',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF2D3748),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    controller.selectedWorkflow.value =
                                        workflows.firstWhere(
                                      (w) => w.id == value,
                                    );
                                  },
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 15),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Team Member - Hide when Workflow is selected
                  Obx(() {
                    if (controller.assigneeType.value != 'Workflow') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Team Member'),
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () => _showManagerMultiSelectDialog(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7FAFC),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Obx(() {
                                      if (controller
                                          .isLoadingTeamMembers.value) {
                                        return Row(
                                          children: [
                                            SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(
                                                  AppColor.appPrimary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              'Loading team members...',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: const Color(0xFF718096),
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        );
                                      }
                                      if (controller.selectedManagers.isEmpty) {
                                        return Text(
                                          'Select Team Members',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: const Color(0xFFA0AEC0),
                                            fontWeight: FontWeight.w400,
                                          ),
                                        );
                                      }
                                      return Text(
                                        '${controller.selectedManagers.length} member(s) selected',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(0xFF2D3748),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      );
                                    }),
                                  ),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColor.appPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Obx(() {
                            if (controller.selectedManagers.isNotEmpty) {
                              return Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children:
                                    controller.selectedManagers.map((manager) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color:
                                          AppColor.appPrimary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColor.appPrimary
                                            .withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          manager.name ??
                                              manager.username ??
                                              'Unknown',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.appPrimary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        GestureDetector(
                                          onTap: () {
                                            controller.selectedManagers
                                                .remove(manager);
                                          },
                                          child: Icon(
                                            Icons.close,
                                            size: 14,
                                            color: AppColor.appPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                          const SizedBox(height: 15),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Group - Hide when Workflow is selected
                  Obx(() {
                    if (controller.assigneeType.value != 'Workflow') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Group'),
                          const SizedBox(height: 10),
                          GestureDetector(
                            onTap: () => _showGroupMultiSelectDialog(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7FAFC),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Obx(() {
                                      if (controller.isLoadingGroups.value) {
                                        return Row(
                                          children: [
                                            SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                        Color>(
                                                  AppColor.appPrimary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              'Loading groups...',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: const Color(0xFF718096),
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        );
                                      }
                                      if (controller.selectedGroups.isEmpty) {
                                        return Text(
                                          'Select Groups',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: const Color(0xFFA0AEC0),
                                            fontWeight: FontWeight.w400,
                                          ),
                                        );
                                      }
                                      return Text(
                                        '${controller.selectedGroups.length} group(s) selected',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(0xFF2D3748),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      );
                                    }),
                                  ),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColor.appPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Obx(() {
                            if (controller.selectedGroups.isNotEmpty) {
                              return Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children:
                                    controller.selectedGroups.map((group) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color:
                                          AppColor.appPrimary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColor.appPrimary
                                            .withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          group.groupName ?? 'Unknown',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.appPrimary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        GestureDetector(
                                          onTap: () {
                                            controller.selectedGroups
                                                .remove(group);
                                          },
                                          child: Icon(
                                            Icons.close,
                                            size: 14,
                                            color: AppColor.appPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                          const SizedBox(height: 15),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Title
                  _buildSectionTitle('Title'),
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: controller.titleController,
                    hint: 'Enter Title',
                  ),
                  const SizedBox(height: 15),

                  // Description
                  _buildSectionTitle('Description'),
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: controller.descriptionController,
                    hint: 'Enter Description',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 15),

                  // Make this task a Routine Task Checkbox - Hide when Workflow is selected
                  Obx(() {
                    if (controller.assigneeType.value != 'Workflow') {
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Make this task a Routine Task',
                          style: MyStyles.medium14,
                        ),
                        value: controller.taskType.value == 'ROUTINE',
                        onChanged: (value) => controller.taskType.value =
                            value ?? false ? 'ROUTINE' : 'UN-ROUTINE',
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppColor.appPrimary,
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                  Obx(() => controller.assigneeType.value != 'Workflow'
                      ? const SizedBox(height: 15)
                      : const SizedBox.shrink()),

                  // Interval - Only show when routine task is checked
                  Obx(() {
                    if (controller.taskType.value == 'ROUTINE') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Interval'),
                          const SizedBox(height: 10),
                          _buildDropdown(
                            'Select Interval',
                            controller.intervals,
                            controller.selectedInterval.value.isEmpty
                                ? null
                                : controller.selectedInterval.value,
                            (value) =>
                                controller.selectedInterval.value = value ?? '',
                          ),
                          const SizedBox(height: 16),

                          // Monthly dates selection - Show when interval is Monthly
                          if (controller.selectedInterval.value == 'Monthly')
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Select dates of month'),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF7FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: controller.monthlyDateOptions
                                            .map((date) {
                                          return Obx(() {
                                            bool isSelected = controller
                                                .selectedMonthlyDates
                                                .contains(date);
                                            return InkWell(
                                              onTap: () {
                                                if (isSelected) {
                                                  controller
                                                      .selectedMonthlyDates
                                                      .remove(date);
                                                } else {
                                                  controller
                                                      .selectedMonthlyDates
                                                      .add(date);
                                                }
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Container(
                                                width: 45,
                                                height: 45,
                                                decoration: BoxDecoration(
                                                  gradient: isSelected
                                                      ? const LinearGradient(
                                                          begin: Alignment(
                                                              0.707, -0.707),
                                                          end: Alignment(
                                                              -0.707, 0.707),
                                                          colors: [
                                                            Color(0xFFD946EF),
                                                            Color(0xFFEC4899),
                                                          ],
                                                        )
                                                      : null,
                                                  color: isSelected
                                                      ? null
                                                      : Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? const Color(
                                                            0xFFD946EF)
                                                        : const Color(
                                                            0xFFE2E8F0),
                                                    width: isSelected ? 2 : 1,
                                                  ),
                                                  boxShadow: isSelected
                                                      ? [
                                                          BoxShadow(
                                                            color: const Color(
                                                                    0xFFD946EF)
                                                                .withOpacity(
                                                                    0.3),
                                                            blurRadius: 8,
                                                            offset:
                                                                const Offset(
                                                                    0, 3),
                                                          ),
                                                        ]
                                                      : null,
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    date.toString(),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : const Color(
                                                              0xFF2D3748),
                                                      fontWeight: isSelected
                                                          ? FontWeight.w700
                                                          : FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          });
                                        }).toList(),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Task will run monthly on selected date(s). "Every Last Date" option will run on the last day of each month.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: const Color(0xFF718096),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),

                          // Yearly dates input - Show when interval is Yearly
                          if (controller.selectedInterval.value == 'Yearly')
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Yearly Dates'),
                                const SizedBox(height: 8),
                                _buildTextField(
                                  controller: controller.yearlyDatesController,
                                  hint:
                                      'Enter dates as DD-MM (e.g., 01-01, 25-12, 15-08)',
                                  maxLines: 2,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Format: DD-MM (Day-Month). Enter comma-separated dates. Example: 01-01, 25-12 (Jan 1st, Dec 25th)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: const Color(0xFF718096),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),

                          // Custom interval input - Show when interval is Custom
                          if (controller.selectedInterval.value == 'Custom')
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Interval Custom'),
                                const SizedBox(height: 8),
                                _buildTextField(
                                  controller:
                                      controller.customIntervalController,
                                  hint: 'Enter Interval Custom',
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),

                          const SizedBox(height: 4),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Start Date & End Date Row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle('Start Date'),
                            const SizedBox(height: 10),
                            _buildDateField(
                              controller: controller.startDateController,
                              onTap: () => controller.pickStartDate(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle('End Date'),
                            const SizedBox(height: 10),
                            _buildDateField(
                              controller: controller.endDateController,
                              onTap: () => controller.pickEndDate(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // Task repeatable within a day checkbox - Only show when routine task is checked and not in Workflow mode
                  Obx(() {
                    if (controller.taskType.value == 'ROUTINE' &&
                        controller.assigneeType.value != 'Workflow') {
                      return Column(
                        children: [
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Task repeatable within a day',
                              style: TextStyle(
                                fontSize: 14,
                                color: const Color(0xFF2D3748),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            value: controller.isRepeatableTask.value,
                            onChanged: (value) {
                              controller.isRepeatableTask.value =
                                  value ?? false;
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: AppColor.appPrimary,
                          ),
                          const SizedBox(height: 15),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Start Time & Submit Time Row - Only show when NOT repeatable or not routine
                  Obx(() {
                    if (controller.taskType.value != 'ROUTINE' ||
                        !controller.isRepeatableTask.value) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionTitle('Start Time'),
                                    const SizedBox(height: 10),
                                    _buildTimeField(
                                      controller:
                                          controller.startTimeController,
                                      onTap: () =>
                                          controller.pickStartTime(context),
                                      hint: 'HH:MM AM',
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildSectionTitle('Submit Time'),
                                    const SizedBox(height: 10),
                                    _buildTimeField(
                                      controller:
                                          controller.expectedTimeController,
                                      onTap: () =>
                                          controller.pickExpectedTime(context),
                                      hint: 'HH:MM AM',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Multiple Time Slots Section - Only show when repeatable task is checked
                  Obx(() {
                    if (controller.taskType.value == 'ROUTINE' &&
                        controller.isRepeatableTask.value) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Multiple Time Slots',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: const Color(0xFF2D3748),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Add multiple start and submit times for this task',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: const Color(0xFF718096),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Time slots list
                                Obx(() => ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: controller.timeSlots.length,
                                      itemBuilder: (context, index) {
                                        return Container(
                                          margin:
                                              const EdgeInsets.only(bottom: 16),
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          'Start Time #${index + 1}',
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: const Color(
                                                                0xFF2D3748),
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 8),
                                                        _buildTimeField(
                                                          controller: controller
                                                                      .timeSlots[
                                                                  index]
                                                              ['startTime']!,
                                                          onTap: () =>
                                                              controller
                                                                  .pickTimeSlot(
                                                                      context,
                                                                      index,
                                                                      true),
                                                          hint: 'HH:MM AM',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 15),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          'Submit Time #${index + 1}',
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: const Color(
                                                                0xFF2D3748),
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 8),
                                                        _buildTimeField(
                                                          controller: controller
                                                                  .timeSlots[
                                                              index]['endTime']!,
                                                          onTap: () =>
                                                              controller
                                                                  .pickTimeSlot(
                                                                      context,
                                                                      index,
                                                                      false),
                                                          hint: 'HH:MM AM',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              if (controller.timeSlots.length >
                                                  1)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 8),
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: TextButton.icon(
                                                      onPressed: () =>
                                                          controller
                                                              .removeTimeSlot(
                                                                  index),
                                                      icon: const Icon(
                                                        Icons
                                                            .remove_circle_outline,
                                                        size: 18,
                                                        color: Colors.red,
                                                      ),
                                                      label: const Text(
                                                        'Remove',
                                                        style: TextStyle(
                                                          color: Colors.red,
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                      style:
                                                          TextButton.styleFrom(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                          vertical: 4,
                                                        ),
                                                        backgroundColor: Colors
                                                            .red
                                                            .withOpacity(0.1),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        );
                                      },
                                    )),
                                // Add Time Slot Button
                                Container(
                                  width: double.infinity,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment(0.707, -0.707), // 135deg
                                      end: Alignment(-0.707, 0.707),
                                      colors: [
                                        Color(0xFFD946EF), // hsl(280, 87%, 65%)
                                        Color(0xFFEC4899), // hsl(340, 75%, 55%)
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFD946EF)
                                            .withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () => controller.addTimeSlot(),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: const [
                                            Icon(
                                              Icons.add,
                                              size: 18,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              'Add Time Slot',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Priority
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Priority'),
                      const SizedBox(height: 10),
                      Obx(() => _buildDropdown(
                            'Low',
                            controller.priorities,
                            controller.selectedPriority.value,
                            (value) => controller.selectedPriority.value =
                                value ?? 'Low',
                          )),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // Attachment
                  _buildSectionTitle('Attachment'),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => controller.pickAttachments(),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColor.greyLightText),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.greyLightText.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              'Choose files',
                              style: MyStyles.medium14,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Obx(() => Text(
                                controller.attachmentFiles.isEmpty
                                    ? 'No file chosen'
                                    : '${controller.attachmentFiles.length} file(s) selected',
                                style: MyStyles.medium14.copyWith(
                                  color: AppColor.greyText,
                                ),
                              )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Create Task Button
                  Obx(() => Container(
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: controller.isLoading.value
                              ? null
                              : const LinearGradient(
                                  begin: Alignment(0.707, -0.707), // 135deg
                                  end: Alignment(-0.707, 0.707),
                                  colors: [
                                    Color(0xFFD946EF), // hsl(280, 87%, 65%)
                                    Color(0xFFEC4899), // hsl(340, 75%, 55%)
                                  ],
                                ),
                          color: controller.isLoading.value
                              ? const Color(0xFFE2E8F0)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: controller.isLoading.value
                              ? null
                              : [
                                  BoxShadow(
                                    color: const Color(0xFFD946EF)
                                        .withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: controller.isLoading.value
                                ? null
                                : controller.createTask,
                            child: Container(
                              width: double.infinity,
                              height: 52,
                              alignment: Alignment.center,
                              child: controller.isLoading.value
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Color(0xFF94A3B8),
                                        ),
                                      ),
                                    )
                                  : Text(
                                      "Create Task",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      )),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        color: const Color(0xFF2D3748),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildRadioOption(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppColor.appPrimary.withOpacity(0.1),
                    AppColor.appPrimary.withOpacity(0.05),
                  ],
                )
              : null,
          border: Border.all(
            color: isSelected ? AppColor.appPrimary : const Color(0xFFE2E8F0),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColor.appPrimary
                      : const Color(0xFFE2E8F0),
                  width: 2,
                ),
                color: isSelected ? AppColor.appPrimary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.circle,
                      size: 10,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected
                      ? AppColor.appPrimary
                      : const Color(0xFF2D3748),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: 0.1,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF2D3748),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFFA0AEC0),
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: const Color(0xFFF7FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColor.appPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String hint,
    List<Map<String, dynamic>> items,
    String? value,
    Function(String?) onChanged,
  ) {
    // Extract labels for validation and display
    List<String> labels = items.map((item) => item['label'] as String).toList();

    return DropdownButtonFormField<String>(
      value: labels.contains(value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFFA0AEC0),
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: const Color(0xFFF7FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColor.appPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item['label'] as String,
          child: Text(
            item['label'] as String,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF2D3748),
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF2D3748),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFFA0AEC0),
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: const Color(0xFFF7FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColor.appPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        suffixIcon: Icon(Icons.calendar_today, color: AppColor.appPrimary),
      ),
    );
  }

  Widget _buildTimeField({
    required TextEditingController controller,
    required VoidCallback onTap,
    String hint = '',
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF2D3748),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFFA0AEC0),
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: const Color(0xFFF7FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColor.appPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        suffixIcon: Icon(Icons.access_time, color: AppColor.appPrimary),
      ),
    );
  }

  Widget _buildUserDropdown(
    String hint,
    List items,
    String? value,
    Function(String?) onChanged,
  ) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.greyLightText),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          'No users available',
          style: MyStyles.medium14.copyWith(color: AppColor.greyText),
        ),
      );
    }

    return DropdownButtonFormField<String>(
      value: items.any((item) => item.userId == value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: MyStyles.medium14.copyWith(color: AppColor.greyText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: AppColor.greyLightText),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: AppColor.greyLightText),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: AppColor.appPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
      ),
      items: items.map<DropdownMenuItem<String>>((item) {
        return DropdownMenuItem<String>(
          value: item.userId,
          child: Text(
            item.name ?? item.username ?? 'Unknown',
            style: MyStyles.medium14,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildGroupDropdown(
    String hint,
    List items,
    String? value,
    Function(String?) onChanged,
  ) {
    if (items.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColor.greyLightText),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          'No groups available',
          style: MyStyles.medium14.copyWith(color: AppColor.greyText),
        ),
      );
    }

    return DropdownButtonFormField<String>(
      value: items.any((item) => item.id.toString() == value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: MyStyles.medium14.copyWith(color: AppColor.greyText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: AppColor.greyLightText),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: AppColor.greyLightText),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: BorderSide(color: AppColor.appPrimary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
      ),
      items: items.map<DropdownMenuItem<String>>((item) {
        return DropdownMenuItem<String>(
          value: item.id.toString(),
          child: Text(
            item.groupName ?? 'Unknown',
            style: MyStyles.medium14,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  // Manager Multi-Select Dialog
  void _showManagerMultiSelectDialog() {
    // Combine both manager and user lists for team members
    final managers = controller.managerList.value?.data?.data ?? [];
    final users = controller.userList.value?.data?.data ?? [];
    final allTeamMembers = [...managers, ...users];

    if (allTeamMembers.isEmpty) {
      CustomToast.instance.showMsg('No team members available');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.7,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColor.appPrimary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.group_outlined,
                        color: AppColor.appPrimary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select Team Members',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2D3748),
                            ),
                          ),
                          Obx(() => Text(
                                '${controller.selectedManagers.length}/${allTeamMembers.length} selected',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF718096),
                                ),
                              )),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close,
                        color: const Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search team members...',
                      hintStyle: TextStyle(
                        color: const Color(0xFFA0AEC0),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      icon: Icon(
                        Icons.search,
                        color: const Color(0xFF718096),
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Manager List
                Expanded(
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      return ListView.separated(
                        itemCount: allTeamMembers.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final manager = allTeamMembers[index];
                          final isSelected = controller.selectedManagers
                              .any((m) => m.userId == manager.userId);
                          return Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColor.appPrimary.withOpacity(0.05)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.appPrimary.withOpacity(0.3)
                                    : const Color(0xFFE2E8F0),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor: AppColor.appPrimary,
                                radius: 20,
                                child: Text(
                                  (manager.name ?? manager.username ?? 'U')[0]
                                      .toUpperCase(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              title: Text(
                                manager.name ?? manager.username ?? 'Unknown',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D3748),
                                ),
                              ),
                              subtitle: Text(
                                manager.role ?? 'No role assigned',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(0xFF718096),
                                ),
                              ),
                              trailing: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColor.appPrimary
                                        : const Color(0xFFE2E8F0),
                                    width: 2,
                                  ),
                                  color: isSelected
                                      ? AppColor.appPrimary
                                      : Colors.transparent,
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    controller.selectedManagers.removeWhere(
                                        (m) => m.userId == manager.userId);
                                  } else {
                                    controller.selectedManagers.add(manager);
                                  }
                                });
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          controller.selectedManagers.clear();
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: const Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF718096),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Obx(() => ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.appPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Done (${controller.selectedManagers.length})',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          )),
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

  // Group Multi-Select Dialog
  void _showGroupMultiSelectDialog() {
    final groups = controller.groupList.value?.data?.groups ?? [];
    if (groups.isEmpty) {
      CustomToast.instance.showMsg('No groups available');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.7,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColor.appPrimary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.group_work_outlined,
                        color: AppColor.appPrimary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select Groups',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2D3748),
                            ),
                          ),
                          Obx(() => Text(
                                '${controller.selectedGroups.length}/${groups.length} selected',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF718096),
                                ),
                              )),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close,
                        color: const Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Search Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search groups...',
                      hintStyle: TextStyle(
                        color: const Color(0xFFA0AEC0),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      icon: Icon(
                        Icons.search,
                        color: const Color(0xFF718096),
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Group List
                Expanded(
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      return ListView.separated(
                        itemCount: groups.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final group = groups[index];
                          final isSelected = controller.selectedGroups
                              .any((g) => g.id == group.id);
                          return Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColor.appPrimary.withOpacity(0.05)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColor.appPrimary.withOpacity(0.3)
                                    : const Color(0xFFE2E8F0),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor: Colors.orange.shade400,
                                radius: 20,
                                child: Text(
                                  (group.groupName ?? 'G')[0].toUpperCase(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              title: Text(
                                group.groupName ?? 'Unknown',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D3748),
                                ),
                              ),
                              trailing: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColor.appPrimary
                                        : const Color(0xFFE2E8F0),
                                    width: 2,
                                  ),
                                  color: isSelected
                                      ? AppColor.appPrimary
                                      : Colors.transparent,
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    controller.selectedGroups
                                        .removeWhere((g) => g.id == group.id);
                                  } else {
                                    controller.selectedGroups.add(group);
                                  }
                                });
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          controller.selectedGroups.clear();
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: const Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF718096),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Obx(() => ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.appPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Done (${controller.selectedGroups.length})',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          )),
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
}
