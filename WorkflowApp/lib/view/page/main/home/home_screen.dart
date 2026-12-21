import 'package:opsifi_flutter/controller/common_controller/common_controller.dart';
import 'package:opsifi_flutter/controller/main/home/home_controller.dart';
import 'package:opsifi_flutter/controller/main/question/questionController.dart';
import 'package:opsifi_flutter/controller/notification/notification_controller.dart';
import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/controller/task_request/task_request_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/status_colors.dart';
import 'package:opsifi_flutter/view/widget/task_list_item.dart';
import 'package:opsifi_flutter/view/page/main/home/widget/custom_grid.dart';
import 'package:opsifi_flutter/view/page/main/home/widget/custom_task.dart';
import 'package:opsifi_flutter/model/response/task_detail/task_model.dart';
import 'package:opsifi_flutter/model/response/home/home_model.dart' as HomeModel;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_app_badge_control/flutter_app_badge_control.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:path_provider/path_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  DateTime now = DateTime.now();
  DateTime? _selectedDate;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  void _pickDate(BuildContext context) async {
    if (Globals.date == '') {
      _selectedDate = DateTime.now();
    } else {
      _selectedDate = DateTime.parse(Globals.date);
    }
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900, 8),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColor.appPrimary, // Change header background color
            hintColor: AppColor.appPrimary, // Change button color
            colorScheme: ColorScheme.light(
              primary: AppColor.appPrimary,
            ),
            buttonTheme:
                const ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }

    Globals.date = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    taskDetailController.selectedDateString = Globals.date;
    now = pickedDate!;
    homeScreenController.getHomeData();
    homeScreenController.getWeekData();
    taskDetailController.getTaskData(isRefresh: true);
    // Refresh task requests when date changes
    taskRequestController.getTaskRequestList();
    // Refresh notification counts when date changes
    notificationController.getNotificationUnReadCount();
    notificationController.getNotificationBroadcastListAPI();
  }

  TabController? tabController;
  HomeScreenController homeScreenController =
      Get.isRegistered<HomeScreenController>()
          ? Get.find<HomeScreenController>()
          : Get.put(HomeScreenController());

  TaskDetailController taskDetailController =
      Get.isRegistered<TaskDetailController>()
          ? Get.find<TaskDetailController>()
          : Get.put(TaskDetailController());

  CommonController commonController = Get.isRegistered<CommonController>()
      ? Get.find<CommonController>()
      : Get.put(CommonController());

  TaskRequestController taskRequestController =
      Get.isRegistered<TaskRequestController>()
          ? Get.find<TaskRequestController>()
          : Get.put(TaskRequestController());

  NotificationController notificationController =
      Get.isRegistered<NotificationController>()
          ? Get.find<NotificationController>()
          : Get.put(NotificationController());

  QuestionController questionController = Get.isRegistered<QuestionController>()
      ? Get.find<QuestionController>()
      : Get.put(QuestionController());

  var savedDir = "";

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

    getApplicationSupportDirectory().then((value) => savedDir = value.path);
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      // Wait for user details first - sets global data needed by other APIs
      await homeScreenController.getUserDetails();
      homeScreenController.getHomeData();
      // Now call other APIs after global data is set
      if (Globals.userType != UserType.event_pi_user.name) {
        homeScreenController.getWeekData();
        // Get task request list for count
        taskRequestController.getTaskRequestList();
        // Get notification and broadcast unread counts
        notificationController.getNotificationUnReadCount();
        notificationController.getNotificationBroadcastListAPI();
        if (taskDetailController.taskListResponse.value == null) {
          taskDetailController.getTaskData();
        }
        // Load survey list for Forms button visibility
        questionController.getServeyList();
        // if (taskDetailController.newTaskListResponse.value == null) {
        //   taskDetailController.getNewTaskData(HomeOptions.NOT_STARTED.name);
        // }
      }
      commonController.updatePopup(context);
      tabController = TabController(length: 2, vsync: this);

      // if(newTaskListResponse.value!.data!.irregularTasksList.isEmpty || newTaskListResponse.value!.data!.irregularTasksList)
      // taskDetailController.getTaskData();
      // taskDetailController.getTaskData();
    });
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
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SafeArea(
            child: RefreshIndicator(
              color: AppColor.appPrimary,
              onRefresh: () async {
                homeScreenController.getHomeData();
                homeScreenController.getUserDetails();
                // Refresh task requests when pulling to refresh
                taskRequestController.getTaskRequestList();
                // Refresh notification counts
                notificationController.getNotificationUnReadCount();
                notificationController.getNotificationBroadcastListAPI();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Clean Header - Date left, Search and Menu right
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Date on left side
                          InkWell(
                            onLongPress: () => _pickDate(context),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: const Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('MMM dd, yyyy').format(
                                      Globals.date != ''
                                          ? DateTime.parse(Globals.date)
                                          : now),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Icons on right side
                          Obx(() => Row(
                                children: [
                                  // Notification Icon
                                  InkWell(
                                    onTap: () {
                                      Get.toNamed(AppRoutes.notificationScreen)
                                          ?.then((_) {
                                        // Refresh counts when returning
                                        notificationController
                                            .getNotificationUnReadCount();
                                      });
                                    },
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Stack(
                                        children: [
                                          Center(
                                            child: Icon(
                                              Icons.notifications_none,
                                              size: 22,
                                              color: const Color(0xFF6B7280),
                                            ),
                                          ),
                                          if (notificationController
                                                  .unReadCount.value >
                                              0)
                                            Positioned(
                                              top: 4,
                                              right: 4,
                                              child: Container(
                                                padding: EdgeInsets.all(
                                                    notificationController
                                                                .unReadCount
                                                                .value >
                                                            9
                                                        ? 3
                                                        : 4),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFEF4444),
                                                  shape: BoxShape.circle,
                                                ),
                                                constraints: BoxConstraints(
                                                  minWidth: 16,
                                                  minHeight: 16,
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    notificationController
                                                                .unReadCount
                                                                .value >
                                                            99
                                                        ? '99+'
                                                        : '${notificationController.unReadCount.value}',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Alert/Broadcast Icon
                                  InkWell(
                                    onTap: () {
                                      Get.toNamed(AppRoutes
                                              .broadcastListScreenScreen)
                                          ?.then((_) {
                                        // Refresh counts when returning
                                        notificationController
                                            .getNotificationBroadcastListAPI();
                                      });
                                    },
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Stack(
                                        children: [
                                          Center(
                                            child: Icon(
                                              Icons.campaign_rounded,
                                              size: 22,
                                              color: const Color(0xFF6B7280),
                                            ),
                                          ),
                                          if (notificationController
                                                  .broadCastUnReadCount.value >
                                              0)
                                            Positioned(
                                              top: 4,
                                              right: 4,
                                              child: Container(
                                                padding: EdgeInsets.all(
                                                    notificationController
                                                                .broadCastUnReadCount
                                                                .value >
                                                            9
                                                        ? 3
                                                        : 4),
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFEF4444),
                                                  shape: BoxShape.circle,
                                                ),
                                                constraints: BoxConstraints(
                                                  minWidth: 16,
                                                  minHeight: 16,
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    notificationController
                                                                .broadCastUnReadCount
                                                                .value >
                                                            99
                                                        ? '99+'
                                                        : '${notificationController.broadCastUnReadCount.value}',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Menu Icon (for store selection)
                                  InkWell(
                                    onTap: () {
                                      if (Globals.storeList.isNotEmpty) {
                                        commonController.selectStore(
                                            context,
                                            Globals.storeList,
                                            () => {
                                                  setState(() {}),
                                                  homeScreenController
                                                      .getHomeData(),
                                                  homeScreenController
                                                      .getWeekData(),
                                                  taskDetailController
                                                      .getTaskData(),
                                                  // Refresh task requests when store changes
                                                  taskRequestController
                                                      .getTaskRequestList(),
                                                  // Refresh notification counts
                                                  notificationController
                                                      .getNotificationUnReadCount(),
                                                  notificationController
                                                      .getNotificationBroadcastListAPI()
                                                });
                                      }
                                    },
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.more_vert,
                                        size: 22,
                                        color: const Color(0xFF6B7280),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // User Icon
                                  InkWell(
                                    onTap: () {
                                      Get.toNamed(AppRoutes.profileDetailScreen,
                                              arguments: 'profile details')
                                          ?.then((value) => setState(() {}));
                                    },
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF6366F1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          () {
                                            String name = Globals.name.trim();
                                            String userName =
                                                Globals.userName.trim();
                                            if (name.isNotEmpty) {
                                              return name[0].toUpperCase();
                                            } else if (userName.isNotEmpty) {
                                              return userName[0].toUpperCase();
                                            }
                                            return 'U';
                                          }(),
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Content Section
                    if (Globals.userType != UserType.event_pi_user.name)
                      Column(
                        children: [
                          // Colorful Status Cards Grid (2x2) - Show with or without data
                          Obx(() {
                            // Filter out "Modified", "Alerts" and "In Review" items from grid
                            List<dynamic> filteredGrid = [];
                            if (homeScreenController
                                    .homeResponse.value?.data?.grid !=
                                null) {
                              filteredGrid = homeScreenController
                                  .homeResponse.value!.data!.grid!
                                  .where((item) =>
                                      item.key?.toLowerCase() != 'modified' &&
                                      item.key?.toLowerCase() != 'alerts' &&
                                      item.key?.toLowerCase() != 'inreview' &&
                                      item.key?.toLowerCase() != 'in review' &&
                                      item.key?.toLowerCase() != 'in_review')
                                  .toList();
                            }

                            // Always add "Requested Task" box at the end with live count
                            int requestCount = 0;
                            if (taskRequestController
                                    .taskRequestListResponse.value !=
                                null) {
                              var regularCount = taskRequestController
                                      .taskRequestListResponse
                                      .value
                                      ?.data
                                      ?.regularTasksList
                                      ?.length ??
                                  0;
                              var irregularCount = taskRequestController
                                      .taskRequestListResponse
                                      .value
                                      ?.data
                                      ?.irregularTasksList
                                      ?.length ??
                                  0;
                              requestCount = regularCount + irregularCount;
                            } else {
                              // Fallback to old list if new response is not available
                              requestCount =
                                  taskRequestController.taskRequestList.length;
                            }
                            print(
                                '🏠 HomeScreen: Task Request count = $requestCount');
                            filteredGrid.add(HomeModel.Grid(
                              key: 'Approvals',
                              value: requestCount, // Get actual count from API
                              imageLink: null,
                            ));

                            return GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 1.4,
                              ),
                              itemCount: filteredGrid.isNotEmpty
                                  ? filteredGrid.length
                                  : 5, // Increased to include Requested Task
                              itemBuilder: (context, index) {
                                if (filteredGrid.isNotEmpty &&
                                    index < filteredGrid.length) {
                                  var gridItem = filteredGrid[index];
                                  return _buildStatusCard(
                                    title: gridItem.key ?? "Status",
                                    count: gridItem.value?.toString() ?? "0",
                                    color: StatusColors.getStatusColor(
                                        gridItem.key ?? ""),
                                    icon: _getCardIcon(gridItem.key ?? ""),
                                    onTap: () {
                                      // Handle tap based on card type
                                      if (gridItem.key == "Approvals" ||
                                          gridItem.key?.toLowerCase() ==
                                              "approvals") {
                                        // Navigate to task request list screen
                                        Get.toNamed(
                                                AppRoutes.taskRequestListScreen)
                                            ?.then((_) {
                                          // Refresh count when returning
                                          taskRequestController
                                              .getTaskRequestList();
                                        });
                                      } else if (gridItem.key?.toUpperCase() ==
                                              HomeOptions.OVERDUE.name
                                                  .toString() ||
                                          gridItem.key?.toUpperCase() ==
                                              HomeOptions.DELAYED.name
                                                  .toString()) {
                                        Get.toNamed(AppRoutes.newTaskScreen,
                                            arguments:
                                                gridItem.key?.toUpperCase() ==
                                                        HomeOptions.OVERDUE.name
                                                            .toString()
                                                    ? HomeOptions.OVERDUE.name
                                                    : HomeOptions.DELAYED.name);
                                      } else if (gridItem.key?.toUpperCase() ==
                                          HomeOptions.ONGOING.name.toString()) {
                                        Get.toNamed(AppRoutes.newTaskScreen,
                                            arguments:
                                                HomeOptions.ONGOING.name);
                                      } else if (gridItem.key?.toUpperCase() ==
                                          HomeOptions.UPCOMING.name
                                              .toString()) {
                                        Get.toNamed(AppRoutes.newTaskScreen,
                                            arguments:
                                                HomeOptions.UPCOMING.name);
                                      } else if (gridItem.key?.toUpperCase() ==
                                          HomeOptions.COMPLETED.name
                                              .toString()) {
                                        Get.toNamed(AppRoutes.newTaskScreen,
                                            arguments:
                                                HomeOptions.COMPLETED.name);
                                      } else if (gridItem.key == "New Tasks" ||
                                          gridItem.key == "New Task") {
                                        Get.toNamed(AppRoutes.newTaskScreen,
                                            arguments:
                                                HomeOptions.NOT_STARTED.name);
                                      } else if (gridItem.key == "Modified") {
                                        Get.toNamed(AppRoutes.newTaskScreen,
                                            arguments: "MODIFIED");
                                      }
                                    },
                                  );
                                } else {
                                  // Placeholder cards if grid data is not available
                                  List<Map<String, dynamic>> placeholderCards =
                                      [
                                    {
                                      "title": "Ongoing",
                                      "count": "0",
                                      "color": const Color(0xFF8B5CF6),
                                      "icon": Icons.timelapse_rounded
                                    },
                                    {
                                      "title": "Upcoming",
                                      "count": "0",
                                      "color": const Color(0xFFF59E0B),
                                      "icon": Icons.schedule_rounded
                                    },
                                    {
                                      "title": "Completed",
                                      "count": "0",
                                      "color": const Color(0xFF10B981),
                                      "icon": Icons.check_circle_outline
                                    },
                                    {
                                      "title": "Overdue",
                                      "count": "0",
                                      "color": const Color(0xFFEF4444),
                                      "icon": Icons.warning_rounded
                                    },
                                  ];
                                  if (index < placeholderCards.length) {
                                    var card = placeholderCards[index];
                                    return _buildStatusCard(
                                      title: card["title"],
                                      count: card["count"],
                                      color: card["color"],
                                      icon: card["icon"],
                                      onTap: () {},
                                    );
                                  }
                                  return Container();
                                }
                              },
                            );
                          }),
                          const SizedBox(height: 12),
                          // Forms Button - only show if forms exist
                          Obx(() {
                            final list = questionController
                                    .surveyListResponse.value?.data ??
                                [];
                            if (list.isEmpty) return const SizedBox.shrink();
                            final pendingCount = list
                                .where((s) => s.userSubmited != true)
                                .length;
                            return InkWell(
                              onTap: () => Get.toNamed(AppRoutes.formsScreen),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment(0.707, -0.707),
                                    end: Alignment(-0.707, 0.707),
                                    colors: [
                                      Color(0xFFD946EF),
                                      Color(0xFFEC4899),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFD946EF)
                                          .withOpacity(0.30),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.assignment_outlined,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Forms',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        if (pendingCount > 0) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withOpacity(0.25),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              '$pendingCount Pending',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                          // Section Label
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  left: 0, bottom: 0, top: 6),
                              child: Text(
                                'Recent High Priority Tasks',
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1F2937),
                                ),
                              ),
                            ),
                          ),
                          // Task List Section with separate loader
                          Container(
                            width: double.infinity,
                            child: Obx(() {
                              if (taskDetailController.taskListResponse.value ==
                                  null) {
                                return Container(
                                  height: 200,
                                  child: Center(
                                    child: Lottie.asset(
                                      'assets/Loading.json',
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                );
                              }

                              // Merge both task lists
                              List<TasksItem> allTasks = [];

                              // Add routine tasks
                              allTasks.addAll(taskDetailController
                                  .filterUpcomingTasks(taskDetailController
                                      .taskListResponse
                                      .value!
                                      .data!
                                      .regularTasksList));

                              // Add unroutine tasks
                              allTasks.addAll(taskDetailController
                                      .taskListResponse
                                      .value!
                                      .data!
                                      .irregularTasksList ??
                                  []);

                              // Sort by priority: 1=Low, 2=Medium, 3=High, 4=Highest (descending order)
                              allTasks.sort((a, b) {
                                int priorityA = a.task?.priority ??
                                    0; // Tasks without priority go to end
                                int priorityB = b.task?.priority ?? 0;
                                return priorityB.compareTo(
                                    priorityA); // Descending: Highest (4) comes first
                              });

                              // Take only first 2 high-priority tasks
                              List<TasksItem> displayTasks =
                                  allTasks.take(2).toList();

                              return ListView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: displayTasks.length,
                                itemBuilder: (context, index) {
                                  var task = displayTasks[index];
                                  // Determine if task is routine by checking which list it came from
                                  bool isRoutine = taskDetailController
                                      .taskListResponse
                                      .value!
                                      .data!
                                      .regularTasksList!
                                      .contains(task);

                                  return Container(
                                    margin: const EdgeInsets.only(
                                        bottom: 12, top: 8),
                                    child: TaskListItem(
                                      task: task,
                                      isRoutine: isRoutine,
                                      showStatus: true,
                                    ),
                                  );
                                },
                              );
                            }),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatUserType(String userType) {
    if (userType.isEmpty) return 'User';

    switch (userType.toLowerCase()) {
      case 'employee':
        return 'Employee';
      case 'manager':
        return 'Manager';
      case 'supervisor':
        return 'Supervisor';
      case 'worker':
        return 'Worker';
      case 'staff':
        return 'Staff';
      case 'event_pi_user':
        return 'Event PI User';
      case 'admin':
        return 'Administrator';
      default:
        return userType.capitalizeFirst ?? 'User';
    }
  }

  Widget _buildStatusCard({
    required String title,
    required String count,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    count,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Icon(
                    icon,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCardColor(int index) {
    List<Color> colors = [
      const Color(0xFFEF4444), // Red - Overdue
      const Color(0xFFF59E0B), // Orange - Ongoing/In Process
      const Color(0xFF10B981), // Green - Completed
      const Color(0xFF8B5CF6), // Purple - New Tasks/Other
    ];
    return colors[index % colors.length];
  }

  IconData _getCardIcon(String title) {
    switch (title.toUpperCase()) {
      case 'OVERDUE':
      case 'OVER DUE':
      case 'DELAYED':
        return Icons.warning_rounded;
      case 'ONGOING':
      case 'ON GOING':
        return Icons.timelapse_rounded;
      case 'UPCOMING':
        return Icons.schedule_rounded;
      case 'COMPLETED':
      case 'COMPLETE':
        return Icons.check_circle_outline;
      case 'NEW TASK':
      case 'NEW TASKS':
      case 'NOT_STARTED':
      case 'NOT STARTED':
        return Icons.play_circle_outline;
      case 'ALERTS':
      case 'BROADCAST':
      case 'BRODCAST':
        return Icons.campaign_rounded;
      case 'APPROVALS':
      case 'REQUESTED TASK':
      case 'REQUESTED':
      case 'REQUEST':
        return Icons.rate_review_rounded;
      default:
        return Icons.task_alt_rounded;
    }
  }

  String _getCardImage(String title) {
    switch (title.toLowerCase()) {
      case 'overdue':
      case 'over due':
        return MyImages.overDue;
      case 'ongoing':
      case 'on going':
        return MyImages.onGoing;
      case 'upcoming':
        return MyImages.newTask; // Using newTask icon for upcoming
      case 'completed':
      case 'complete':
        return MyImages.completed;
      case 'new task':
      case 'new tasks':
        return MyImages.newTask;
      case 'broadcast':
      case 'brodcast':
        return MyImages.broadcast;
      default:
        return MyImages.newTask; // Default fallback
    }
  }
}
