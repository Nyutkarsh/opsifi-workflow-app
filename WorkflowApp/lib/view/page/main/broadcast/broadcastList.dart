import 'package:opsifi_flutter/controller/notification/notification_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/view/widget/broadcastListWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../../../../utils/enums.dart';

class BroadcastListScreen extends StatefulWidget {
  const BroadcastListScreen({super.key});

  @override
  State<BroadcastListScreen> createState() => _BroadcastListScreenState();
}

class _BroadcastListScreenState extends State<BroadcastListScreen> {
  NotificationController notificationController =
      Get.isRegistered<NotificationController>()
          ? Get.find<NotificationController>()
          : Get.put(NotificationController());

  @override
  void initState() {
    super.initState();
    notificationController.broadNotificationPage = 1;
    notificationController.selectedDateString = Globals.date;
    notificationController.searchText?.value = "";
    SchedulerBinding.instance.addPostFrameCallback((_) {
      notificationController.getNotificationBroadcastListAPI();
    });
  }

  TextEditingController searchController = TextEditingController();
  String? selectedOrderDate;
  String? selectedTime = Time.Latest.name;
  List<String> timeOrderList = [Time.Latest.name, Time.Old.name];

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return GetBuilder<NotificationController>(builder: (controller) {
          return StatefulBuilder(builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD946EF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          color: Color(0xFFD946EF),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Filter Broadcasts',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Time filter
                  const Text(
                    'Sort by Time',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4A5568),
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    borderRadius: BorderRadius.circular(12),
                    value: selectedTime,
                    decoration: InputDecoration(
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
                        borderSide: const BorderSide(
                            color: Color(0xFFD946EF), width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                    items: timeOrderList.map((item) {
                      return DropdownMenuItem(
                        value: item,
                        onTap: () {
                          selectedOrderDate = item == "Latest" ? "new" : "old";
                        },
                        child: Row(
                          children: [
                            Icon(
                              item == "Latest"
                                  ? Icons.new_releases_rounded
                                  : Icons.history_rounded,
                              size: 18,
                              color: const Color(0xFFD946EF),
                            ),
                            const SizedBox(width: 8),
                            Text(item),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setSheetState(() {
                        selectedTime = value;
                      });
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 20),
                  // Date filter
                  const Text(
                    'Filter by Date',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4A5568),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GetBuilder<NotificationController>(builder: (ctrl) {
                    return GestureDetector(
                      onTap: () {
                        ctrl.pickDate(context);
                        setSheetState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              size: 18,
                              color: Color(0xFFD946EF),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              ctrl.selectedDateString?.isNotEmpty == true
                                  ? ctrl.selectedDateString!
                                  : 'Select Date',
                              style: TextStyle(
                                fontSize: 14,
                                color:
                                    ctrl.selectedDateString?.isNotEmpty == true
                                        ? const Color(0xFF2D3748)
                                        : const Color(0xFFA0AEC0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 28),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            notificationController.selectedDateString =
                                Globals.date;
                            selectedOrderDate = null;
                            setState(() {
                              selectedTime = Time.Latest.name;
                            });
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(
                                color: Color(0xFFE2E8F0), width: 1.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              color: Color(0xFF718096),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFD946EF), Color(0xFFEC4899)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () {
                                notificationController.broadNotificationPage =
                                    1;
                                controller.getNotificationBroadcastListAPI(
                                  time: selectedOrderDate,
                                  date: controller.selectedDateString,
                                );
                                Navigator.pop(context);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                alignment: Alignment.center,
                                child: const Text(
                                  'Apply',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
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
            );
          });
        });
      },
    );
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
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              MyStrings.broadcastNotification,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D3748),
                letterSpacing: 0.3,
              ),
            ),
            Text(
              'Announcements & updates',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF718096),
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
                  const Color(0xFFD946EF).withOpacity(0.3),
                  const Color(0xFFEC4899).withOpacity(0.3),
                ],
              ),
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD946EF).withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: () => _showFilterSheet(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFD946EF).withOpacity(0.25),
                    ),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: Color(0xFFD946EF),
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (notificationController.broadCastListResponse.value == null) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFFD946EF),
            ),
          );
        }

        final broadcasts =
            notificationController.broadCastListResponse.value!.data!.brodcasts;
        final unreadCount = notificationController
                .broadCastListResponse.value!.data!.unreadCount ??
            0;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollEndNotification &&
                  notification.metrics.extentAfter == 0) {
                if (!notificationController.loadBroadNotificationList) {
                  notificationController.broadNotificationPage =
                      notificationController.broadNotificationPage + 1;
                  notificationController.getNotificationBroadcastListAPI();
                }
              }
              return false;
            },
            child: RefreshIndicator(
              color: const Color(0xFFD946EF),
              onRefresh: () async {
                notificationController.broadNotificationPage = 1;
                notificationController.getNotificationBroadcastListAPI();
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        // Search bar
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: searchController,
                            onChanged: (val) {
                              notificationController.broadNotificationPage = 1;
                              notificationController.searchText?.value =
                                  searchController.text;
                              notificationController
                                  .getNotificationBroadcastListAPI(
                                time: selectedOrderDate,
                                date: notificationController.selectedDateString,
                              );
                            },
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF2D3748),
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              hintText: 'Search broadcasts...',
                              hintStyle: TextStyle(
                                color: const Color(0xFFA0AEC0),
                                fontSize: 14,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: Color(0xFFA0AEC0),
                                size: 20,
                              ),
                              suffixIcon: searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close_rounded,
                                          size: 18, color: Color(0xFFA0AEC0)),
                                      onPressed: () {
                                        searchController.clear();
                                        notificationController
                                            .broadNotificationPage = 1;
                                        notificationController
                                            .searchText?.value = '';
                                        notificationController
                                            .getNotificationBroadcastListAPI(
                                          time: selectedOrderDate,
                                          date: notificationController
                                              .selectedDateString,
                                        );
                                        setState(() {});
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Stats row
                        if (unreadCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFFD946EF).withOpacity(0.08),
                                  const Color(0xFFEC4899).withOpacity(0.08),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFD946EF).withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFD946EF),
                                        Color(0xFFEC4899)
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.notifications_active_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '$unreadCount ',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFD946EF),
                                        ),
                                      ),
                                      const TextSpan(
                                        text: 'unread broadcast',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF4A5568),
                                        ),
                                      ),
                                      if (unreadCount > 1)
                                        const TextSpan(
                                          text: 's',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF4A5568),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (unreadCount > 0) const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  // Broadcast list
                  if (broadcasts == null || broadcasts.isEmpty)
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFFD946EF).withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.campaign_rounded,
                                size: 36,
                                color: Color(0xFFD946EF),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No broadcasts yet',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2D3748),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Check back later for announcements.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return BroadcastListWidget(
                            onClickList: () {
                              Get.toNamed(AppRoutes.broadcastDetailScreen,
                                      arguments: broadcasts[index])
                                  ?.then((value) {
                                notificationController.broadNotificationPage =
                                    1;
                                notificationController
                                    .getNotificationBroadcastListAPI();
                              });
                            },
                            broadcastListData: broadcasts[index],
                          );
                        },
                        childCount: broadcasts.length,
                      ),
                    ),
                  // Pagination loader
                  SliverToBoxAdapter(
                    child: notificationController.loadBroadNotificationList
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFD946EF),
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : const SizedBox(height: 24),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
