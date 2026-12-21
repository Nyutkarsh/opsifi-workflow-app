import 'package:opsifi_flutter/controller/main/event/event_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../utils/enums.dart';
import '../../../../utils/global.dart';
import '../../../widget/custom_elevated_button.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  EventScreenController eventScreenController =
      Get.isRegistered<EventScreenController>()
          ? Get.find<EventScreenController>()
          : Get.put(EventScreenController());
  @override
  Widget build(BuildContext context) {
    eventScreenController.getEventList();
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Text(
          MyStrings.events,
          style: MyStyles.semiBold18,
        ),
      ),
      body: Obx(
        () {
          if (eventScreenController.eventListData.value == null) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColor.appPrimary,
              ),
            );
          }
          return UserType.event_pi_user.name != Globals.userType
              ? Container(
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(MyStrings.loginPIUserEvents,
                            style: MyStyles.semiBold16.copyWith(height: 1.5)),
                        SizedBox(
                          height: 10,
                        ),
                        CustomElevatedButton(
                            text: MyStrings.logout,
                            onPressed: () async {
                              final SharedPreferences prefs =
                                  await SharedPreferences.getInstance();
                              prefs.remove("loginData");
                              Get.offAndToNamed(AppRoutes.loginTypeScreen);
                            })
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    eventScreenController.getEventList();
                  },
                  child: ListView.builder(
                    itemCount:
                        eventScreenController.eventListData.value!.data!.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          eventScreenController.getEventDetails(
                              eventScreenController
                                  .eventListData.value!.data![index].id
                                  .toString());
                          eventScreenController.updateAutherotyList(
                              eventScreenController
                                  .eventListData.value!.data![index].id
                                  .toString());
                          Get.toNamed(AppRoutes.eventDetailScreen,
                                  arguments: eventScreenController
                                      .eventListData.value!.data![index].id
                                      .toString())
                              ?.then((onValue) {
                            eventScreenController.getEventList();
                          });
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                              color: AppColor.white,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: [
                                BoxShadow(
                                    color: AppColor.grey.withOpacity(0.3),
                                    blurRadius: 10)
                              ]),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                eventScreenController
                                    .eventListData.value!.data![index].eventName
                                    .toString(),
                                style:
                                    MyStyles.semiBold18.copyWith(height: 1.5),
                              ),
                              const SizedBox(
                                height: 4,
                              ),
                              RichText(
                                  text: TextSpan(children: [
                                TextSpan(
                                    text: MyStrings.eventAuthority,
                                    style: MyStyles.semiBold14
                                        .copyWith(color: Colors.blue)),
                                TextSpan(
                                    text: "  ● ",
                                    style: MyStyles.semiBold16
                                        .copyWith(color: AppColor.appPrimary)),
                                TextSpan(
                                    text: eventScreenController
                                        .eventListData
                                        .value!
                                        .data![index]
                                        .authority
                                        ?.eventAuthority
                                        .toString(),
                                    style: MyStyles.semiBold14
                                        .copyWith(color: AppColor.greyText))
                              ])),
                              const SizedBox(height: 8),
                              Text(
                                eventScreenController.eventListData.value!
                                    .data![index].eventDescription
                                    .toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: MyStyles.semiBold14
                                    .copyWith(color: AppColor.greyLightText),
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Text(
                                  DateFormat('dd MMM, yyyy').format(
                                      eventScreenController.eventListData.value!
                                          .data![index].eventStartDate!),
                                  style: MyStyles.semiBold12
                                      .copyWith(color: AppColor.greyText)),
                              const SizedBox(
                                height: 5,
                              ),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                        text: "${MyStrings.status}: ",
                                        style: MyStyles.semiBold12
                                            .copyWith(color: Colors.black)),
                                    TextSpan(
                                        text: eventScreenController
                                            .eventListData
                                            .value!
                                            .data![index]
                                            .event_status
                                            .toString(),
                                        style: MyStyles.semiBold14
                                            .copyWith(color: Colors.green))
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
        },
      ),
    );
  }
}
