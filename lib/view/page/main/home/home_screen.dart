import 'package:bkd_flutter/controller/common_controller/common_controller.dart';
import 'package:bkd_flutter/controller/main/home/home_controller.dart';
import 'package:bkd_flutter/controller/notification/notification_controller.dart';
import 'package:bkd_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:bkd_flutter/routes/app_routes.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/enums.dart';
import 'package:bkd_flutter/utils/global.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/images.dart';
import 'package:bkd_flutter/view/page/main/home/widget/custom_grid.dart';
import 'package:bkd_flutter/view/page/main/home/widget/custom_task.dart';
import 'package:bkd_flutter/model/response/task_detail/task_model.dart';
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
        if (taskDetailController.taskListResponse.value == null) {
          taskDetailController.getTaskData();
        }
        if (taskDetailController.newTaskListResponse.value == null) {
          taskDetailController.getNewTaskData(HomeOptions.NOT_STARTED.name);
        }
      }
      commonController.updatePopup(context);
      tabController = TabController(length: 2, vsync: this);

      // if(newTaskListResponse.value!.data!.irregularTasksList.isEmpty || newTaskListResponse.value!.data!.irregularTasksList)
      // taskDetailController.getTaskData();
      // taskDetailController.getTaskData();
    });
  }

  NotificationController notificationController =
      Get.isRegistered<NotificationController>()
          ? Get.find<NotificationController>()
          : Get.put(NotificationController());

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
                          Row(
                            children: [
                              // Notification Icon
                              InkWell(
                                onTap: () {
                                  Get.toNamed(AppRoutes.notificationScreen);
                                  // FlutterAppBadgeControl.updateBadgeCount(5);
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
                                              .broadCastUnReadCount.value >
                                          0)
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEF4444),
                                              shape: BoxShape.circle,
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
                                              taskDetailController.getTaskData()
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
                          ),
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
                            // Filter out "Modified" items from grid
                            List<dynamic> filteredGrid = [];
                            if (homeScreenController
                                    .homeResponse.value?.data?.grid !=
                                null) {
                              filteredGrid = homeScreenController
                                  .homeResponse.value!.data!.grid!
                                  .where((item) =>
                                      item.key?.toLowerCase() != 'modified')
                                  .toList();
                            }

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
                                  : 4,
                              itemBuilder: (context, index) {
                                if (filteredGrid.isNotEmpty &&
                                    index < filteredGrid.length) {
                                  var gridItem = filteredGrid[index];
                                  return _buildStatusCard(
                                    title: gridItem.key ?? "Status",
                                    count: gridItem.value?.toString() ?? "0",
                                    color: _getCardColorByTitle(
                                        gridItem.key ?? ""),
                                    icon: _getCardIcon(index),
                                    onTap: () {
                                      // Handle tap based on card type
                                      if (gridItem.key == "Brodcast" ||
                                          gridItem.key?.toLowerCase() ==
                                              "broadcast") {
                                        Get.toNamed(AppRoutes
                                            .broadcastListScreenScreen);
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
                                      "icon": Icons.refresh
                                    },
                                    {
                                      "title": "In Process",
                                      "count": "0",
                                      "color": const Color(0xFFF59E0B),
                                      "icon": Icons.schedule
                                    },
                                    {
                                      "title": "Complete",
                                      "count": "0",
                                      "color": const Color(0xFF10B981),
                                      "icon": Icons.check_circle
                                    },
                                    {
                                      "title": "Cancel",
                                      "count": "0",
                                      "color": const Color(0xFFEF4444),
                                      "icon": Icons.cancel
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
                          const SizedBox(height: 10),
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

                              // Sort by start time
                              allTasks.sort((a, b) {
                                try {
                                  String timeA = a.task?.fromTime ?? "00:00";
                                  String timeB = b.task?.fromTime ?? "00:00";

                                  // Parse time strings and compare
                                  DateTime dateA =
                                      DateFormat('HH:mm').parse(timeA);
                                  DateTime dateB =
                                      DateFormat('HH:mm').parse(timeB);

                                  return dateA.compareTo(dateB);
                                } catch (e) {
                                  return 0; // If parsing fails, maintain original order
                                }
                              });

                              // Take only first 5 tasks
                              List<TasksItem> displayTasks =
                                  allTasks.take(5).toList();

                              return CustomTask(
                                taskList: displayTasks,
                                isIrregular:
                                    null, // Mixed list - let CustomTask handle individual task types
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
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Image.asset(
                      _getCardImage(title),
                      width: 14,
                      height: 14,
                      color: Colors.white,
                    ),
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

  Color _getCardColorByTitle(String title) {
    switch (title.toLowerCase()) {
      case 'overdue':
      case 'over due':
        return const Color(0xFFEF4444); // Red - Urgent
      case 'ongoing':
      case 'on going':
        return const Color(0xFFF59E0B); // Orange - In Progress
      case 'completed':
      case 'complete':
        return const Color(0xFF10B981); // Green - Success
      case 'cancelled':
      case 'cancel':
        return const Color(0xFFEF4444); // Red - Stopped
      case 'new task':
      case 'new tasks':
        return const Color(0xFF3B82F6); // Blue - New
      case 'delayed':
        return const Color(0xFFEF4444); // Red - Urgent
      case 'in process':
      case 'in progress':
        return const Color(0xFFF59E0B); // Orange - In Progress
      case 'broadcast':
      case 'brodcast':
        return const Color(0xFF8B5CF6); // Purple - Info
      default:
        return const Color(0xFF6B7280); // Default gray
    }
  }

  IconData _getCardIcon(int index) {
    List<IconData> icons = [
      Icons.refresh, // Ongoing
      Icons.schedule, // In Process
      Icons.check_circle, // Complete
      Icons.cancel, // Cancel
    ];
    return icons[index % icons.length];
  }

  String _getCardImage(String title) {
    switch (title.toLowerCase()) {
      case 'overdue':
      case 'over due':
        return MyImages.overDue;
      case 'ongoing':
      case 'on going':
        return MyImages.onGoing;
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
