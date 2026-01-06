import 'package:bkd_flutter/controller/notification/notification_controller.dart';
import 'package:bkd_flutter/routes/app_routes.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/notificationListWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import '../../../../utils/enums.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  NotificationController notificationController =
      Get.isRegistered<NotificationController>()
          ? Get.find<NotificationController>()
          : Get.put(NotificationController());

  @override
  void initState() {
    super.initState();
    print('test ===========================================');
    SchedulerBinding.instance.addPostFrameCallback((_) {
      notificationController.page = 1;
      notificationController.getNotificationListData();
      notificationController.getNotificationBroadcastListAPI();
    });
  }

  TextEditingController searchController = TextEditingController();
  String? selectedOrderDate;
  String? selectedTime = Time.Latest.name;
  List<String> timeOrderList = [Time.Latest.name, Time.Old.name];

  customDialogWidget(BuildContext context) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return GetBuilder<NotificationController>(builder: (controller) {
          return AlertDialog(
            insetPadding: EdgeInsets.symmetric(
                vertical: Get.height * 0.2, horizontal: 15),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Filter",
                  style: MyStyles.semiBold16.copyWith(),
                ),
                GestureDetector(
                  child: Icon(
                    Icons.close,
                    size: 20,
                  ),
                  onTap: () {
                    Get.back();
                  },
                )
              ],
            ),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Divider(
                  color: AppColor.appPrimary,
                ),
                Text(
                  'Time',
                  style: MyStyles.semiBold14.copyWith(),
                ),
                const SizedBox(
                  height: 5,
                ),
                DropdownButtonFormField<String>(
                  borderRadius: BorderRadius.circular(15),
                  value: selectedTime?.capitalize,
                  items: timeOrderList.map((item) {
                    return DropdownMenuItem(
                      onTap: () {
                        print('iem--------- ${item}');
                        if (item == "Latest") {
                          selectedOrderDate = "new";
                        } else {
                          selectedOrderDate = "old";
                        }
                      },
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedTime = value;
                    });
                  },
                  decoration: const InputDecoration(
                      border: OutlineInputBorder(), hintText: 'Select Time'),
                ),
                SizedBox(
                  height: 15,
                ),
                Text(
                  'Date',
                  style: MyStyles.semiBold14.copyWith(),
                ),
                const SizedBox(
                  height: 5,
                ),
                GetBuilder<NotificationController>(builder: (controller) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColor.greyLightText),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: TextFormField(
                      onTap: () {
                        controller.pickDate(context);
                        setState(() {});
                      },
                      controller: TextEditingController(
                          text: controller.selectedDateString ?? ""),
                      readOnly: true,
                      decoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.fromLTRB(0.0, 10.0, 0.0, 6.0),
                        border: InputBorder.none,
                        suffixIcon: Icon(Icons.calendar_month),
                        hintText: 'Select Time',
                      ),
                    ),
                  );
                })
              ],
            ),
            actions: [
              TextButton(
                child: Text("Cancel"),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              TextButton(
                child: Text("OK"),
                onPressed: () {
                  notificationController.page = 1;
                  controller.getNotificationListData(
                      time: selectedOrderDate,
                      date: controller.selectedDateString);

                  Get.back();
                  // Navigator.of(context).pop();
                },
              ),
            ],
          );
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
              MyStrings.notification,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2D3748),
                letterSpacing: 0.3,
              ),
            ),
            Text(
              'Stay updated with latest activities',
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
                  const Color(0xFFD946EF).withOpacity(0.3),
                  const Color(0xFFEC4899).withOpacity(0.3),
                ],
              ),
            ),
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              setState(() {
                customDialogWidget(context);
              });
            },
            child: Container(
              width: 50,
              height: 50,
              margin: EdgeInsets.only(right: 15),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: AppColor.appPrimary),
              child: Center(
                child: Icon(
                  Icons.filter_alt_outlined,
                  color: AppColor.white,
                ),
              ),
            ),
          )
        ],
      ),
      body: Obx(() {
        if (notificationController.notificationListResponse.value == null) {
          return Center(
            child: CircularProgressIndicator(
              color: AppColor.appPrimary,
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollEndNotification &&
                    notification.metrics.extentAfter == 0) {
                  if (!notificationController.loadNotificationList) {
                    notificationController.page =
                        notificationController.page + 1;
                    notificationController.getNotificationListData();
                  }
                }
                return false;
              },
              child: RefreshIndicator(
                onRefresh: () async {
                  notificationController.page = 1;
                  notificationController.getNotificationListData();
                },
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            color: AppColor.appPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 0, vertical: 10),
                        child: TextFormField(
                          controller: searchController,
                          maxLines: 1,
                          onChanged: (val) {
                            notificationController.page = 1;
                            notificationController.searchNotificationText
                                ?.value = searchController.text;
                            notificationController.getNotificationListData(
                                time: selectedOrderDate,
                                date:
                                    notificationController.selectedDateString);
                            // notificationController
                            //     .getNotificationBroadcastListAPI();
                          },
                          textAlign: TextAlign.start,
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Search assign users...',
                              hintStyle: TextStyle(
                                  height: 0.5,
                                  color:
                                      AppColor.greyLightText.withOpacity(0.8)),
                              suffixIcon: Icon(Icons.search,
                                  color:
                                      AppColor.greyLightText.withOpacity(0.8))),
                        ),
                      ),
                      ListView.builder(
                          shrinkWrap: true,
                          itemCount: notificationController
                              .notificationListResponse.value!.data!.length,
                          physics: NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return NotificatonListWidget(
                              onClickList: () {
                                Get.toNamed(AppRoutes.notificationDetailScreen,
                                    arguments: {
                                      'message': notificationController
                                          .notificationListResponse
                                          .value!
                                          .data![index]
                                          .message,
                                      'date': notificationController
                                          .notificationListResponse
                                          .value!
                                          .data![index]
                                          .createdAt,
                                      "id": notificationController
                                          .notificationListResponse
                                          .value!
                                          .data![index]
                                          .id
                                    })?.then((value) {
                                  notificationController.page = 1;

                                  notificationController
                                      .getNotificationListData();
                                });
                              },
                              notificationListData: notificationController
                                  .notificationListResponse.value!.data![index],
                            );
                          }),
                    ],
                  ),
                ),
              )),
        );
      }),
    );
  }
}
