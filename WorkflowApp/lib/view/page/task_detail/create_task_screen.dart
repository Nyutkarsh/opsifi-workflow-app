import 'package:opsifi_flutter/controller/create_task/create_task_controller.dart';
import 'package:opsifi_flutter/model/response/user/user_list_response_model.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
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
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF2D3748),
            size: 18,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Create New Task',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D3748),
                letterSpacing: 0.3,
              ),
            ),
            const Text(
              'Fill in the details below',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF718096),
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

                                // Clear workflow selection when switching to User
                                controller.selectedWorkflow.value = null;
                                controller.workflowManual.clear();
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

                                // Clear all interval-related selections
                                controller.selectedInterval.value = '';
                                controller.selectedWeekDay.value = '';
                                controller.selectedMonthlyDates.clear();
                                controller.yearlyDatesController.clear();
                                controller.customIntervalController.clear();
                                controller.completeInDaysController.text = '0';

                                // Clear user/group selections
                                controller.selectedManagers.clear();
                                controller.selectedUsers.clear();
                                controller.selectedGroups.clear();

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
                                      const Text(
                                        'Loading workflows...',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF718096),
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
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  child: Text(
                                    'No workflows available',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFFA0AEC0),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                );
                              }

                              return DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: controller.selectedWorkflow.value?.id,
                                  hint: const Text(
                                    'Select Workflow',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFFA0AEC0),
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
                                    // Initialize workflow manual with steps
                                    controller.initializeWorkflowManual();
                                  },
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 15),

                          // Workflow Steps with Editable Checklists
                          Obx(() {
                            if (controller.workflowManual.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            final totalSteps = controller.workflowManual.length;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Workflow Steps'),
                                const SizedBox(height: 12),
                                ...controller.workflowManual
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  final stepIndex = entry.key;
                                  final step = entry.value;
                                  final stepNumber =
                                      step['step'] ?? (stepIndex + 1);
                                  final workflowType =
                                      step['workflow_type'] ?? '';
                                  final teamName = step['team_name'];
                                  final facilityName = step['facility_name'];
                                  final checklist = step['checklist']
                                          as List<Map<String, dynamic>>? ??
                                      [];

                                  // Card with purple left border design
                                  // Card with purple left border design
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.08),
                                          blurRadius: 12,
                                          offset: const Offset(0, 3),
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        // Purple left border
                                        Container(
                                          width: 6,
                                          decoration: BoxDecoration(
                                            color: AppColor.appPrimary,
                                            borderRadius:
                                                const BorderRadius.only(
                                              topLeft: Radius.circular(12),
                                              bottomLeft: Radius.circular(12),
                                            ),
                                          ),
                                        ),
                                        // Content
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Step Title at the top (if provided)
                                              if (step['step_title'] != null &&
                                                  (step['step_title'] as String)
                                                      .isNotEmpty) ...[
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          16, 14, 16, 8),
                                                  child: Text(
                                                    step['step_title'],
                                                    style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Color(0xFF2D3748),
                                                    ),
                                                  ),
                                                ),
                                                // Separator line
                                                Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 16),
                                                  height: 1,
                                                  color:
                                                      const Color(0xFFE2E8F0),
                                                ),
                                                const SizedBox(height: 12),
                                              ] else
                                                const SizedBox(height: 14),

                                              // Header Section with Name (Role) and Edit button
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 0, 14, 8),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: RichText(
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        text: TextSpan(
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: Color(
                                                                0xFF2D3748),
                                                          ),
                                                          children: [
                                                            TextSpan(
                                                              text: workflowType ==
                                                                      'teams'
                                                                  ? teamName ??
                                                                      'Team Member'
                                                                  : facilityName ??
                                                                      'Facility',
                                                            ),
                                                            TextSpan(
                                                              text: workflowType ==
                                                                      'teams'
                                                                  ? ' (EMPLOYEE)'
                                                                  : ' (FACILITY)',
                                                              style: TextStyle(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: AppColor
                                                                    .appPrimary,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    InkWell(
                                                      onTap: () =>
                                                          _showEditWorkflowStepDialog(
                                                        stepIndex,
                                                        workflowType,
                                                        workflowType == 'teams'
                                                            ? step['team_id']
                                                            : step[
                                                                'facility_id'],
                                                        workflowType == 'teams'
                                                            ? teamName
                                                            : facilityName,
                                                        currentStepTitle:
                                                            step['step_title'],
                                                        currentStoreId:
                                                            step['store_id'],
                                                        currentDepartmentId:
                                                            step[
                                                                'department_id'],
                                                      ),
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(4),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors
                                                              .blue.shade50,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6),
                                                        ),
                                                        child: Icon(
                                                          Icons.edit_outlined,
                                                          size: 18,
                                                          color: Colors
                                                              .blue.shade600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // Facility and Department info (for teams workflow)
                                              if (workflowType == 'teams' &&
                                                  (step['store_id'] != null ||
                                                      step['department_id'] !=
                                                          null))
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          16, 0, 16, 8),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      if (step['store_id'] !=
                                                              null &&
                                                          step['store_name'] !=
                                                              null)
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  bottom: 4),
                                                          child: RichText(
                                                            text: TextSpan(
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 13,
                                                                color: Color(
                                                                    0xFF718096),
                                                              ),
                                                              children: [
                                                                const TextSpan(
                                                                  text:
                                                                      'Facility: ',
                                                                ),
                                                                TextSpan(
                                                                  text: step[
                                                                      'store_name'],
                                                                  style:
                                                                      const TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: Color(
                                                                        0xFF2D3748),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      if (step['department_id'] !=
                                                              null &&
                                                          step['department_name'] !=
                                                              null)
                                                        RichText(
                                                          text: TextSpan(
                                                            style:
                                                                const TextStyle(
                                                              fontSize: 13,
                                                              color: Color(
                                                                  0xFF718096),
                                                            ),
                                                            children: [
                                                              const TextSpan(
                                                                text:
                                                                    'Department: ',
                                                              ),
                                                              TextSpan(
                                                                text: step[
                                                                    'department_name'],
                                                                style:
                                                                    const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Color(
                                                                      0xFF2D3748),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),

                                              // Step Counter
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        16, 0, 16, 12),
                                                child: Text(
                                                  'Step $stepNumber of $totalSteps',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF718096),
                                                  ),
                                                ),
                                              ),

                                              // Checklist Section
                                              Container(
                                                decoration: const BoxDecoration(
                                                  border: Border(
                                                    top: BorderSide(
                                                      color: Color(0xFFE2E8F0),
                                                      width: 1,
                                                    ),
                                                  ),
                                                ),
                                                child: Theme(
                                                  data: Theme.of(context)
                                                      .copyWith(
                                                    dividerColor:
                                                        Colors.transparent,
                                                  ),
                                                  child: ExpansionTile(
                                                    tilePadding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                      horizontal: 16,
                                                      vertical: 4,
                                                    ),
                                                    childrenPadding:
                                                        const EdgeInsets
                                                            .fromLTRB(
                                                            16, 0, 16, 12),
                                                    initiallyExpanded: true,
                                                    leading: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              6),
                                                      decoration: BoxDecoration(
                                                        color: AppColor
                                                            .appPrimary
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: Icon(
                                                        Icons.checklist_rounded,
                                                        size: 18,
                                                        color:
                                                            AppColor.appPrimary,
                                                      ),
                                                    ),
                                                    title: Text(
                                                      'Checklist: ${checklist.length}',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color:
                                                            AppColor.appPrimary,
                                                      ),
                                                    ),
                                                    trailing: InkWell(
                                                      onTap: () =>
                                                          _showAddChecklistDialog(
                                                              stepIndex),
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(4),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: AppColor
                                                              .appPrimary
                                                              .withOpacity(0.1),
                                                          shape:
                                                              BoxShape.circle,
                                                        ),
                                                        child: Icon(
                                                          Icons.add,
                                                          size: 18,
                                                          color: AppColor
                                                              .appPrimary,
                                                        ),
                                                      ),
                                                    ),
                                                    children: [
                                                      if (checklist.isEmpty)
                                                        const Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  top: 8),
                                                          child: Text(
                                                            'No checklist added yet',
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: Color(
                                                                  0xFFA0AEC0),
                                                              fontStyle:
                                                                  FontStyle
                                                                      .italic,
                                                            ),
                                                          ),
                                                        )
                                                      else
                                                        ...checklist
                                                            .asMap()
                                                            .entries
                                                            .map(
                                                                (checklistEntry) {
                                                          final itemIndex =
                                                              checklistEntry
                                                                  .key;
                                                          final item =
                                                              checklistEntry
                                                                  .value;
                                                          final itemName =
                                                              item['name'] ??
                                                                  '';

                                                          return Container(
                                                            margin:
                                                                const EdgeInsets
                                                                    .only(
                                                                    bottom: 8),
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 12,
                                                              vertical: 10,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: const Color(
                                                                  0xFFFAFAFA),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                            ),
                                                            child: Row(
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    itemName,
                                                                    style:
                                                                        const TextStyle(
                                                                      fontSize:
                                                                          13,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      color: Color(
                                                                          0xFF2D3748),
                                                                    ),
                                                                  ),
                                                                ),
                                                                InkWell(
                                                                  onTap: () =>
                                                                      _showEditChecklistDialog(
                                                                    stepIndex,
                                                                    itemIndex,
                                                                    itemName,
                                                                  ),
                                                                  child:
                                                                      Padding(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            4),
                                                                    child: Icon(
                                                                      Icons
                                                                          .edit_outlined,
                                                                      size: 16,
                                                                      color: Colors
                                                                          .blue
                                                                          .shade600,
                                                                    ),
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 8),
                                                                InkWell(
                                                                  onTap: () =>
                                                                      _showDeleteChecklistDialog(
                                                                    stepIndex,
                                                                    itemIndex,
                                                                  ),
                                                                  child:
                                                                      Padding(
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
                                                                          .shade600,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        }),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Right side border accent
                                        Container(
                                          width: 2,
                                          decoration: BoxDecoration(
                                            color: AppColor.appPrimary
                                                .withOpacity(0.15),
                                            borderRadius:
                                                const BorderRadius.only(
                                              topRight: Radius.circular(12),
                                              bottomRight: Radius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                const SizedBox(height: 5),
                              ],
                            );
                          }),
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

                  // Share Comment Checkbox
                  Obx(() => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: controller.shareComment.value,
                              onChanged: (value) {
                                controller.shareComment.value = value ?? true;
                              },
                              activeColor: AppColor.appPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Allow team members to see comments of each other on this task',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: const Color(0xFF2D3748),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 15),

                  // Checklist Section - Only show when NOT Workflow
                  Obx(() {
                    if (controller.assigneeType.value != 'Workflow') {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildSectionTitle('Checklist (Optional)'),
                              TextButton.icon(
                                onPressed: () => controller.addChecklistItem(),
                                icon: Icon(Icons.add_circle_outline,
                                    size: 16, color: AppColor.appPrimary),
                                label: Text(
                                  'Add Item',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.appPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Obx(() => controller.checklistControllers.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF7FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.checklist_rounded,
                                          color: const Color(0xFFA0AEC0),
                                          size: 20),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'No checklist added. Click "Add Item" to create checklist.',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: const Color(0xFFA0AEC0),
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  children: List.generate(
                                    controller.checklistControllers.length,
                                    (index) => Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF7FAFC),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: AppColor.appPrimary
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Center(
                                              child: Text(
                                                '${index + 1}',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColor.appPrimary,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextFormField(
                                              controller: controller
                                                  .checklistControllers[index],
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF2D3748),
                                                fontWeight: FontWeight.w500,
                                              ),
                                              decoration: InputDecoration(
                                                hintText: 'Enter checklist',
                                                hintStyle: const TextStyle(
                                                  fontSize: 13,
                                                  color: Color(0xFFA0AEC0),
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                border: InputBorder.none,
                                                contentPadding: EdgeInsets.zero,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () => controller
                                                .removeChecklistItem(index),
                                            icon: Icon(Icons.delete_outline,
                                                color: Colors.red.shade400,
                                                size: 20),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )),
                          const SizedBox(height: 15),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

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

                          // Weekly days selection - Show when interval is Weekly
                          if (controller.selectedInterval.value == 'Weekly')
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Week Day'),
                                const SizedBox(height: 10),
                                _buildDropdown(
                                  'Select...',
                                  controller.daysOfWeek,
                                  controller.selectedWeekDay.value.isEmpty
                                      ? null
                                      : controller.selectedWeekDay.value,
                                  (value) => controller.selectedWeekDay.value =
                                      value ?? '',
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),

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

                          // Complete in days field - Show for both Monthly and Yearly intervals
                          if (controller.selectedInterval.value == 'Monthly' ||
                              controller.selectedInterval.value == 'Yearly')
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle('Complete in days'),
                                const SizedBox(height: 10),
                                _buildTextField(
                                  controller:
                                      controller.completeInDaysController,
                                  hint: '0',
                                  keyboardType: TextInputType.number,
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
                            Obx(() => _buildDateField(
                                  controller: controller.startDateController,
                                  onTap: () =>
                                      controller.pickStartDate(context),
                                  enabled:
                                      !(controller.selectedInterval.value ==
                                              'Weekly' ||
                                          controller.selectedInterval.value ==
                                              'Monthly' ||
                                          controller.selectedInterval.value ==
                                              'Yearly'),
                                )),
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
                            child: const Text(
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

                  // Enable Task Approval Checkbox
                  Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Enable Task Approval',
                          style: TextStyle(
                            fontSize: 15,
                            color: const Color(0xFF2D3748),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                        value: controller.enableTaskApproval.value,
                        onChanged: (value) {
                          controller.enableTaskApproval.value = value ?? false;
                          if (!controller.enableTaskApproval.value) {
                            controller.selectedApprovers.clear();
                            controller.selectedValidations.clear();
                          }
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppColor.appPrimary,
                      )),

                  // Approval Section - Show when enabled
                  Obx(() {
                    if (controller.enableTaskApproval.value) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FAFC),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColor.appPrimary.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColor.appPrimary
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.playlist_add_check,
                                        size: 20,
                                        color: AppColor.appPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Select Approvers and Required Inputs before completing the task',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(0xFF2D3748),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // Select Approvers
                                _buildSectionTitle('Select Approvers'),
                                const SizedBox(height: 10),
                                GestureDetector(
                                  onTap: () => _showApproverMultiSelectDialog(),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                          color: const Color(0xFFE2E8F0)),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Obx(() {
                                            if (controller
                                                .selectedApprovers.isEmpty) {
                                              return Text(
                                                'Select Approvals',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color:
                                                      const Color(0xFFA0AEC0),
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              );
                                            }
                                            return Text(
                                              '${controller.selectedApprovers.length} approver(s) selected',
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
                                  if (controller.selectedApprovers.isNotEmpty) {
                                    return Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: controller.selectedApprovers
                                          .map((approver) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColor.appPrimary
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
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
                                                approver.name ??
                                                    approver.username ??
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
                                                  controller.selectedApprovers
                                                      .remove(approver);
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
                                const SizedBox(height: 20),

                                // Validation Checkboxes
                                Text(
                                  'Required Inputs',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: const Color(0xFF718096),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    _buildValidationCheckbox(
                                        'IMAGE', Icons.image),
                                    _buildValidationCheckbox(
                                        'VIDEO', Icons.videocam),
                                    _buildValidationCheckbox(
                                        'AUDIO', Icons.audiotrack),
                                    _buildValidationCheckbox(
                                        'FILE', Icons.insert_drive_file),
                                    _buildValidationCheckbox(
                                        'CHECKLIST', Icons.checklist),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Upload Progress Display - Show when files are being uploaded
                  Obx(() {
                    if (controller.isUploadingFiles.value &&
                        controller.uploadProgressText.isNotEmpty) {
                      return Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FAFC),
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          AppColor.appPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        controller.uploadProgressText,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColor.appPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Create Task Button
                  Obx(() => Container(
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: (controller.isLoading.value ||
                                  controller.isUploadingFiles.value)
                              ? null
                              : const LinearGradient(
                                  begin: Alignment(0.707, -0.707), // 135deg
                                  end: Alignment(-0.707, 0.707),
                                  colors: [
                                    Color(0xFFD946EF), // hsl(280, 87%, 65%)
                                    Color(0xFFEC4899), // hsl(340, 75%, 55%)
                                  ],
                                ),
                          color: (controller.isLoading.value ||
                                  controller.isUploadingFiles.value)
                              ? const Color(0xFFE2E8F0)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: (controller.isLoading.value ||
                                  controller.isUploadingFiles.value)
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
                            onTap: (controller.isLoading.value ||
                                    controller.isUploadingFiles.value)
                                ? null
                                : controller.createTask,
                            child: Container(
                              width: double.infinity,
                              height: 52,
                              alignment: Alignment.center,
                              child: (controller.isLoading.value ||
                                      controller.isUploadingFiles.value)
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
      style: const TextStyle(
        fontSize: 15,
        color: Color(0xFF2D3748),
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
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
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
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      style: TextStyle(
        fontSize: 14,
        color: enabled ? const Color(0xFF2D3748) : const Color(0xFFA0AEC0),
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintStyle: const TextStyle(
          fontSize: 14,
          color: Color(0xFFA0AEC0),
          fontWeight: FontWeight.w400,
        ),
        filled: true,
        fillColor: enabled ? const Color(0xFFF7FAFC) : const Color(0xFFE8EEF3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        disabledBorder: OutlineInputBorder(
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
        suffixIcon: Icon(
          Icons.calendar_today,
          color: enabled ? AppColor.appPrimary : const Color(0xFFA0AEC0),
        ),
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
                          const Text(
                            'Select Team Members',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                          Obx(() => Text(
                                '${controller.selectedManagers.length}/${allTeamMembers.length} selected',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF718096),
                                ),
                              )),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close,
                        color: Color(0xFF718096),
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
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search team members...',
                      hintStyle: TextStyle(
                        color: Color(0xFFA0AEC0),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      icon: Icon(
                        Icons.search,
                        color: Color(0xFF718096),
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
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              title: Text(
                                manager.name ?? manager.username ?? 'Unknown',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2D3748),
                                ),
                              ),
                              subtitle: Text(
                                manager.role ?? 'EMPLOYEE',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF718096),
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
                                    ? const Icon(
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
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF718096),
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
                              style: const TextStyle(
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
                          const Text(
                            'Select Groups',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                          Obx(() => Text(
                                '${controller.selectedGroups.length}/${groups.length} selected',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF718096),
                                ),
                              )),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close,
                        color: Color(0xFF718096),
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
                  child: const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search groups...',
                      hintStyle: TextStyle(
                        color: Color(0xFFA0AEC0),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      icon: Icon(
                        Icons.search,
                        color: Color(0xFF718096),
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
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              title: Text(
                                group.groupName ?? 'Unknown',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2D3748),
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
                                    ? const Icon(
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
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF718096),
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
                              style: const TextStyle(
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

  // Show Add checklist Dialog for Workflow Steps
  void _showAddChecklistDialog(int stepIndex) {
    final TextEditingController checklistController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Add Checklist',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D3748),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // const Text(
              //   'Enter the task name:',
              //   style: TextStyle(
              //     fontSize: 14,
              //     color: Color(0xFF718096),
              //     fontWeight: FontWeight.w500,
              //   ),
              // ),
              // const SizedBox(height: 12),
              TextField(
                controller: checklistController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'e.g., Complete documentation',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFFA0AEC0),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF7FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        BorderSide(color: AppColor.appPrimary, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF718096),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final itemName = checklistController.text.trim();
                if (itemName.isNotEmpty) {
                  controller.addWorkflowChecklistItem(stepIndex, itemName);
                  Navigator.of(dialogContext).pop();
                } else {
                  CustomToast.instance.showMsg('Please enter a task');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.appPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Add',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Show Edit checklist Dialog for Workflow Steps
  void _showEditChecklistDialog(
      int stepIndex, int itemIndex, String currentName) {
    final TextEditingController checklistController =
        TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Edit Checklist',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D3748),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Update the task name:',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF718096),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: checklistController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'e.g., Complete documentation',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFFA0AEC0),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF7FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        BorderSide(color: AppColor.appPrimary, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF718096),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final itemName = checklistController.text.trim();
                if (itemName.isNotEmpty) {
                  controller.editWorkflowChecklistItem(
                      stepIndex, itemIndex, itemName);
                  Navigator.of(dialogContext).pop();
                } else {
                  CustomToast.instance.showMsg('Please enter a checklist');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.appPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Update',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Show Delete Confirmation Dialog for Workflow Checklist
  void _showDeleteChecklistDialog(int stepIndex, int itemIndex) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange.shade700,
                size: 28,
              ),
              const SizedBox(width: 12),
              const Text(
                'Confirm Delete',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to delete this task?',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF718096),
              fontWeight: FontWeight.w500,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF718096),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                controller.deleteWorkflowChecklistItem(stepIndex, itemIndex);
                Navigator.of(dialogContext).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Show Edit Workflow Step Dialog
  void _showEditWorkflowStepDialog(int stepIndex, String currentWorkflowType,
      String? currentId, String? currentName,
      {String? currentStepTitle,
      String? currentStoreId,
      String? currentDepartmentId}) {
    // Fetch department list if not already loaded
    if (controller.departmentList.value == null) {
      controller.getDepartmentList();
    }

    String selectedWorkflowType = currentWorkflowType;
    String? selectedId = currentId;
    String? selectedName = currentName;
    String? selectedStoreId = currentStoreId;
    String? selectedDepartmentId = currentDepartmentId;
    List<Map<String, dynamic>> userStores = [];
    bool isLoadingUserData = false;
    bool hasStartedFetching = false; // Flag to prevent infinite loop

    // Controller for step title
    final TextEditingController titleController =
        TextEditingController(text: currentStepTitle ?? '');

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Get appropriate lists
            final facilities = controller.storeList.value?.data ?? [];
            final managers = controller.managerList.value?.data?.data ?? [];
            final users = controller.userList.value?.data?.data ?? [];
            final allTeamMembers = [...managers, ...users];

            // Fetch user details when team member is selected
            Future<void> fetchUserStores(String userId) async {
              if (hasStartedFetching) return; // Prevent multiple calls
              hasStartedFetching = true;

              setState(() {
                isLoadingUserData = true;
              });

              var userData = await controller.getUserDetails(userId);
              if (userData != null && userData['storeDetail'] != null) {
                setState(() {
                  userStores =
                      List<Map<String, dynamic>>.from(userData['storeDetail']);
                  isLoadingUserData = false;

                  // Smart auto-selection: if only one store, select it automatically
                  if (userStores.length == 1) {
                    selectedStoreId = userStores[0]['store_id'].toString();

                    // Also check if that store has only one department, auto-select it
                    final storeDepts =
                        userStores[0]['department_details'] as List? ?? [];
                    if (storeDepts.length == 1) {
                      selectedDepartmentId = storeDepts[0]['id'].toString();
                    }
                  }
                });
              } else {
                setState(() {
                  isLoadingUserData = false;
                });
              }
            }

            // Load user stores if team member is already selected
            if (selectedWorkflowType == 'teams' &&
                selectedId != null &&
                userStores.isEmpty &&
                !hasStartedFetching) {
              Future.microtask(() => fetchUserStores(selectedId!));
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColor.appPrimary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      color: AppColor.appPrimary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Edit Workflow Step',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Step Title Field
                    const Text(
                      'Step Title:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        hintText: 'Enter step title...',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFFA0AEC0),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF7FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: AppColor.appPrimary, width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Assign to:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Facility and Teams Radio Buttons
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                selectedWorkflowType = 'facility';
                                selectedId = null;
                                selectedName = null;
                                userStores = [];
                                selectedStoreId = null;
                                selectedDepartmentId = null;
                                hasStartedFetching =
                                    false; // Reset flag when switching modes
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 12),
                              decoration: BoxDecoration(
                                color: selectedWorkflowType == 'facility'
                                    ? AppColor.appPrimary.withOpacity(0.1)
                                    : const Color(0xFFF7FAFC),
                                border: Border.all(
                                  color: selectedWorkflowType == 'facility'
                                      ? AppColor.appPrimary
                                      : const Color(0xFFE2E8F0),
                                  width: selectedWorkflowType == 'facility'
                                      ? 2
                                      : 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    selectedWorkflowType == 'facility'
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    color: selectedWorkflowType == 'facility'
                                        ? AppColor.appPrimary
                                        : const Color(0xFF718096),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Facility',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                selectedWorkflowType = 'teams';
                                selectedId = null;
                                selectedName = null;
                                hasStartedFetching =
                                    false; // Reset flag when switching modes
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 12),
                              decoration: BoxDecoration(
                                color: selectedWorkflowType == 'teams'
                                    ? AppColor.appPrimary.withOpacity(0.1)
                                    : const Color(0xFFF7FAFC),
                                border: Border.all(
                                  color: selectedWorkflowType == 'teams'
                                      ? AppColor.appPrimary
                                      : const Color(0xFFE2E8F0),
                                  width:
                                      selectedWorkflowType == 'teams' ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    selectedWorkflowType == 'teams'
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                    color: selectedWorkflowType == 'teams'
                                        ? AppColor.appPrimary
                                        : const Color(0xFF718096),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Teams',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Dropdown based on selection
                    Text(
                      selectedWorkflowType == 'facility'
                          ? 'Select Facility'
                          : 'Select Team Member',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: selectedWorkflowType == 'facility'
                          ? DropdownButtonFormField<String>(
                              value: facilities
                                      .any((f) => f.id.toString() == selectedId)
                                  ? selectedId
                                  : null,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                hintText: 'Choose facility...',
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFA0AEC0),
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                              items: facilities.map((facility) {
                                return DropdownMenuItem(
                                  value: facility.id.toString(),
                                  child: Text(
                                    facility.storeName ?? 'Unknown Facility',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedId = value;
                                  selectedName = facilities
                                      .firstWhere(
                                          (f) => f.id.toString() == value)
                                      .storeName;
                                });
                              },
                            )
                          : DropdownButtonFormField<String>(
                              value: allTeamMembers.any(
                                      (u) => u.userId.toString() == selectedId)
                                  ? selectedId
                                  : null,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                hintText: 'Choose team member...',
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFFA0AEC0),
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                              items: allTeamMembers.map((user) {
                                String displayName = user.name ??
                                    user.username ??
                                    'Unknown User';
                                String role = user.role ?? 'EMPLOYEE';

                                return DropdownMenuItem(
                                  value: user.userId.toString(),
                                  child: RichText(
                                    overflow: TextOverflow.ellipsis,
                                    text: TextSpan(
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF2D3748),
                                      ),
                                      children: [
                                        TextSpan(text: displayName),
                                        TextSpan(
                                          text: ' ($role)',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColor.appPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedId = value;
                                  final user = allTeamMembers.firstWhere(
                                    (u) => u.userId.toString() == value,
                                  );
                                  selectedName = user.name ?? user.username;
                                  // Reset user stores when changing team member
                                  userStores = [];
                                  selectedStoreId = null;
                                  selectedDepartmentId = null;
                                  hasStartedFetching =
                                      false; // Reset flag for new user
                                });
                                if (value != null) {
                                  fetchUserStores(value);
                                }
                              },
                            ),
                    ),
                    // Store and Department fields for Teams
                    if (selectedWorkflowType == 'teams' &&
                        selectedId != null) ...[
                      const SizedBox(height: 20),
                      if (isLoadingUserData)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else ...[
                        const Text(
                          'Select Facility:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF7FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonFormField<String>(
                            value: userStores.any((s) =>
                                    s['store_id'].toString() == selectedStoreId)
                                ? selectedStoreId
                                : null,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              hintText: 'Choose store...',
                              hintStyle: TextStyle(
                                fontSize: 14,
                                color: Color(0xFFA0AEC0),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            items: userStores.map((store) {
                              return DropdownMenuItem(
                                value: store['store_id'].toString(),
                                child: Text(
                                  store['store_name'] ?? 'Unknown Store',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedStoreId = value;
                                selectedDepartmentId = null;

                                // Smart auto-selection: if the selected store has only one department, select it automatically
                                if (value != null) {
                                  final selectedStore = userStores.firstWhere(
                                    (s) => s['store_id'].toString() == value,
                                    orElse: () => {},
                                  );
                                  final storeDepts =
                                      selectedStore['department_details']
                                              as List? ??
                                          [];
                                  if (storeDepts.length == 1) {
                                    selectedDepartmentId =
                                        storeDepts[0]['id'].toString();
                                  }
                                }
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Select Department:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: DropdownButtonFormField<String>(
                            value: selectedStoreId != null &&
                                    userStores.isNotEmpty
                                ? (() {
                                    final selectedStore = userStores.firstWhere(
                                      (s) =>
                                          s['store_id'].toString() ==
                                          selectedStoreId,
                                      orElse: () => {},
                                    );
                                    final storeDepts =
                                        selectedStore['department_details']
                                                as List? ??
                                            [];
                                    return storeDepts.any((d) =>
                                            d['id'].toString() ==
                                            selectedDepartmentId)
                                        ? selectedDepartmentId
                                        : null;
                                  })()
                                : null,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              hintText: 'Choose department...',
                              hintStyle: TextStyle(
                                fontSize: 14,
                                color: Color(0xFFA0AEC0),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            items: selectedStoreId != null &&
                                    userStores.isNotEmpty
                                ? (() {
                                    final selectedStore = userStores.firstWhere(
                                      (s) =>
                                          s['store_id'].toString() ==
                                          selectedStoreId,
                                      orElse: () => {},
                                    );
                                    final storeDepts =
                                        selectedStore['department_details']
                                                as List? ??
                                            [];
                                    return storeDepts
                                        .map<DropdownMenuItem<String>>((dept) {
                                      return DropdownMenuItem(
                                        value: dept['id'].toString(),
                                        child: Text(
                                          dept['name'] ?? 'Unknown Department',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      );
                                    }).toList();
                                  })()
                                : [],
                            onChanged: (value) {
                              setState(() {
                                selectedDepartmentId = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF718096),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selectedId == null || selectedName == null) {
                      CustomToast.instance.showMsg(
                        selectedWorkflowType == 'facility'
                            ? 'Please select a facility'
                            : 'Please select a team member',
                      );
                      return;
                    }

                    // Find store name and department name if selected
                    String? storeName;
                    String? departmentName;

                    if (selectedWorkflowType == 'teams' &&
                        selectedStoreId != null) {
                      final selectedStore = userStores.firstWhere(
                        (s) => s['store_id'].toString() == selectedStoreId,
                        orElse: () => {},
                      );
                      storeName = selectedStore['store_name'];

                      if (selectedDepartmentId != null) {
                        final storeDepts =
                            selectedStore['department_details'] as List? ?? [];
                        final selectedDept = storeDepts.firstWhere(
                          (d) => d['id'].toString() == selectedDepartmentId,
                          orElse: () => {},
                        );
                        departmentName = selectedDept['name'];
                      }
                    }

                    controller.updateWorkflowStep(
                      stepIndex,
                      titleController.text.trim(),
                      selectedWorkflowType,
                      selectedId,
                      selectedName,
                      selectedStoreId,
                      selectedDepartmentId,
                      storeName,
                      departmentName,
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.appPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Build Validation Checkbox
  Widget _buildValidationCheckbox(String type, IconData icon) {
    return Obx(() {
      final isSelected = controller.selectedValidations.contains(type);
      return InkWell(
        onTap: () {
          if (isSelected) {
            controller.selectedValidations.remove(type);
          } else {
            controller.selectedValidations.add(type);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColor.appPrimary.withOpacity(0.1)
                : Colors.white,
            border: Border.all(
              color: isSelected ? AppColor.appPrimary : const Color(0xFFE2E8F0),
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: isSelected ? AppColor.appPrimary : Colors.white,
                  border: Border.all(
                    color: isSelected
                        ? AppColor.appPrimary
                        : const Color(0xFFCBD5E0),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: 14,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Icon(
                icon,
                size: 18,
                color:
                    isSelected ? AppColor.appPrimary : const Color(0xFF718096),
              ),
              const SizedBox(width: 6),
              Text(
                type.substring(0, 1) + type.substring(1).toLowerCase(),
                style: TextStyle(
                  fontSize: 13,
                  color: isSelected
                      ? AppColor.appPrimary
                      : const Color(0xFF2D3748),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // Show Approver Multi-Select Dialog
  void _showApproverMultiSelectDialog() {
    // Fetch approval list when dialog opens
    controller.getApprovalList();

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColor.appPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.person_add_alt_1,
                            size: 20,
                            color: AppColor.appPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Select Approvers',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: Icon(Icons.close, color: AppColor.greyText),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Obx(() => Text(
                      '${controller.selectedApprovers.length} selected',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColor.appPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    )),
                const SizedBox(height: 16),
                Divider(color: const Color(0xFFE2E8F0)),
                const SizedBox(height: 12),
                Obx(() {
                  if (controller.isLoadingApprovals.value) {
                    return Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColor.appPrimary),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Loading approvers...',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF718096),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final approvals =
                      controller.approvalList.value?.data?.approvals ?? [];

                  // Get all team members (managers + users)
                  final managers =
                      controller.managerList.value?.data?.data ?? [];
                  final users = controller.userList.value?.data?.data ?? [];
                  final allTeamMembers = [...managers, ...users];

                  // Get approver user IDs for filtering
                  final approverIds = approvals
                      .where((a) => a.teamDetails != null)
                      .map((a) => a.teamDetails!.userId)
                      .toSet();

                  // Filter team members who are NOT in approvers
                  final nonApproverTeamMembers = allTeamMembers
                      .where((member) => !approverIds.contains(member.userId))
                      .toList();

                  // Calculate total for Select All
                  final totalAvailable =
                      approvals.length + nonApproverTeamMembers.length;

                  if (approvals.isEmpty && nonApproverTeamMembers.isEmpty) {
                    return Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: const Color(0xFFCBD5E0),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No team members available',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF718096),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Expanded(
                    child: ListView(
                      children: [
                        // Select All Button
                        InkWell(
                          onTap: () {
                            if (controller.selectedApprovers.length ==
                                totalAvailable) {
                              controller.selectedApprovers.clear();
                            } else {
                              controller.selectedApprovers.clear();
                              // Add all approvers
                              for (var approval in approvals) {
                                if (approval.teamDetails != null) {
                                  controller.selectedApprovers.add(UserItem(
                                    userId: approval.teamDetails!.userId,
                                    name: approval.teamDetails!.name,
                                    username: approval.teamDetails!.username,
                                    role: approval.teamDetails!.role,
                                  ));
                                }
                              }
                              // Add all non-approver team members
                              for (var member in nonApproverTeamMembers) {
                                controller.selectedApprovers.add(UserItem(
                                  userId: member.userId,
                                  name: member.name,
                                  username: member.username,
                                  role: member.role,
                                ));
                              }
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Obx(() {
                                  final isAllSelected =
                                      controller.selectedApprovers.length ==
                                          totalAvailable;
                                  return Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: isAllSelected
                                          ? AppColor.appPrimary
                                          : Colors.white,
                                      border: Border.all(
                                        color: isAllSelected
                                            ? AppColor.appPrimary
                                            : const Color(0xFFCBD5E0),
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: isAllSelected
                                        ? Icon(
                                            Icons.check,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  );
                                }),
                                const SizedBox(width: 12),
                                Text(
                                  'Select All',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2D3748),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Approvers Section
                        if (approvals.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.verified_user,
                                  size: 16,
                                  color: AppColor.appPrimary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Approvers',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.appPrimary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Approval List
                          ...approvals.map((approval) {
                            if (approval.teamDetails == null) {
                              return const SizedBox.shrink();
                            }

                            final teamDetails = approval.teamDetails!;
                            return Obx(() {
                              final isSelected = controller.selectedApprovers
                                  .any((item) =>
                                      item.userId == teamDetails.userId);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColor.appPrimary.withOpacity(0.05)
                                      : const Color(0xFFF7FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColor.appPrimary.withOpacity(0.3)
                                        : const Color(0xFFE2E8F0),
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: CheckboxListTile(
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          teamDetails.name ??
                                              teamDetails.username ??
                                              'Unknown',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? AppColor.appPrimary
                                                : const Color(0xFF2D3748),
                                          ),
                                        ),
                                      ),
                                      if (teamDetails.role != null &&
                                          teamDetails.role!.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColor.appPrimary
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            teamDetails.role!.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: AppColor.appPrimary,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  subtitle: teamDetails.username != null
                                      ? Text(
                                          '@${teamDetails.username}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF718096),
                                          ),
                                        )
                                      : null,
                                  value: isSelected,
                                  onChanged: (bool? value) {
                                    if (value == true) {
                                      if (!controller.selectedApprovers.any(
                                          (item) =>
                                              item.userId ==
                                              teamDetails.userId)) {
                                        controller.selectedApprovers
                                            .add(UserItem(
                                          userId: teamDetails.userId,
                                          name: teamDetails.name,
                                          username: teamDetails.username,
                                          role: teamDetails.role,
                                        ));
                                      }
                                    } else {
                                      controller.selectedApprovers.removeWhere(
                                          (item) =>
                                              item.userId ==
                                              teamDetails.userId);
                                    }
                                  },
                                  activeColor: AppColor.appPrimary,
                                  checkColor: Colors.white,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                ),
                              );
                            });
                          }).toList(),

                          const SizedBox(height: 16),
                        ],

                        // Team Members Section (Non-Approvers)
                        if (nonApproverTeamMembers.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.people,
                                  size: 16,
                                  color: const Color(0xFF718096),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Team Members',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF718096),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Team Members List
                          ...nonApproverTeamMembers.map((member) {
                            return Obx(() {
                              final isSelected = controller.selectedApprovers
                                  .any((item) => item.userId == member.userId);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColor.appPrimary.withOpacity(0.05)
                                      : const Color(0xFFF7FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColor.appPrimary.withOpacity(0.3)
                                        : const Color(0xFFE2E8F0),
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: CheckboxListTile(
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          member.name ??
                                              member.username ??
                                              'Unknown',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? AppColor.appPrimary
                                                : const Color(0xFF2D3748),
                                          ),
                                        ),
                                      ),
                                      if (member.role != null &&
                                          member.role!.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF718096)
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            member.role!.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF718096),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  subtitle: member.username != null
                                      ? Text(
                                          '@${member.username}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF718096),
                                          ),
                                        )
                                      : null,
                                  value: isSelected,
                                  onChanged: (bool? value) {
                                    if (value == true) {
                                      if (!controller.selectedApprovers.any(
                                          (item) =>
                                              item.userId == member.userId)) {
                                        controller.selectedApprovers
                                            .add(UserItem(
                                          userId: member.userId,
                                          name: member.name,
                                          username: member.username,
                                          role: member.role,
                                        ));
                                      }
                                    } else {
                                      controller.selectedApprovers.removeWhere(
                                          (item) =>
                                              item.userId == member.userId);
                                    }
                                  },
                                  activeColor: AppColor.appPrimary,
                                  checkColor: Colors.white,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                ),
                              );
                            });
                          }).toList(),
                        ],
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          controller.selectedApprovers.clear();
                          Navigator.pop(dialogContext);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColor.greyLightText),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          'Clear',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColor.greyText,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.appPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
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
}
