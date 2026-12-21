import 'package:opsifi_flutter/controller/main/event/event_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_inappwebview.dart';
import 'package:opsifi_flutter/view/widget/expandable_text.dart';
import 'package:opsifi_flutter/view/widget/view_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class EventDetailSceen extends StatefulWidget {
  const EventDetailSceen({super.key});

  @override
  State<EventDetailSceen> createState() => _EventDetailSceenState();
}

class _EventDetailSceenState extends State<EventDetailSceen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<EventScreenController>(builder: (eventScreenController) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: const Text(
            MyStrings.eventDetail,
            style: MyStyles.semiBold18,
          ),
          actions: [
            GestureDetector(
              onTap: () {
                Get.toNamed(AppRoutes.logsScreen, arguments: {
                  "event_id":
                      eventScreenController.eventDetails.value!.data!.id,
                  "status": eventScreenController
                      .eventDetails.value!.data!.status
                      .toString()
                });
              },
              child: Text(
                MyStrings.logs,
                style: MyStyles.semiBold14.copyWith(color: AppColor.appPrimary),
              ),
            ),
            const SizedBox(
              width: 25,
            ),
          ],
        ),
        body: Obx(() {
          if (eventScreenController.eventDetails.value == null) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColor.appPrimary,
              ),
            );
          }
          return SingleChildScrollView(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          eventScreenController
                              .eventDetails.value!.data!.eventName
                              .toString(),
                          style: MyStyles.semiBold22,
                        ),
                      ),
                      Text(
                        eventScreenController.eventDetails.value!.data!.status
                            .toString(),
                        style: MyStyles.semiBold14
                            .copyWith(color: AppColor.appPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  RichText(
                      text: TextSpan(children: [
                    TextSpan(
                        text: MyStrings.eventAuthority,
                        style:
                            MyStyles.semiBold14.copyWith(color: Colors.blue)),
                    TextSpan(
                        text: "  ● ",
                        style: MyStyles.semiBold16
                            .copyWith(color: AppColor.appPrimary)),
                    TextSpan(
                        text: eventScreenController
                            .eventDetails.value!.data!.authority!.eventAuthority
                            .toString(),
                        style: MyStyles.semiBold14
                            .copyWith(color: AppColor.greyText))
                  ])),
                  const SizedBox(
                    height: 10,
                  ),
                  ExpandableText(
                    eventScreenController
                        .eventDetails.value!.data!.eventDescription
                        .toString(),
                    trimLines: 5,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                      DateFormat('dd MMM, yyyy').format(eventScreenController
                          .eventDetails.value!.data!.eventStartDate!),
                      style:
                          MyStyles.medium14.copyWith(color: AppColor.greyText)),
                  const SizedBox(
                    height: 14,
                  ),
                  (eventScreenController.eventDetails.value!.data!.status
                                  .toString() ==
                              EventStatus.ANALYTICS_DONE.name &&
                          Globals.isAuthor)
                      ? GestureDetector(
                          onTap: () {
                            Get.to(() => CustomInAppWebView(
                                  url: eventScreenController
                                      .eventDetails.value!.data!.finalReportLink
                                      .toString(),
                                ));
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 30, horizontal: 10),
                            margin: EdgeInsets.only(bottom: 15),
                            decoration: BoxDecoration(
                                color: AppColor.appPrimary.withOpacity(0.15),
                                border: Border.all(color: AppColor.appPrimary),
                                borderRadius: BorderRadius.circular(12)),
                            child: Text(
                              MyStrings.report,
                              style: MyStyles.semiBold14.copyWith(
                                  color: AppColor.appPrimary,
                                  fontWeight: FontWeight.w800),
                            ),
                          ),
                        )
                      : const SizedBox(),
                  for (int i = 0;
                      i <
                          eventScreenController
                              .eventDetails.value!.data!.eventFile!.length;
                      i++) ...[
                    (eventScreenController.eventDetails.value!.data!
                                    .eventFile![i].eventFile
                                    .toString()
                                    .split(".")
                                    .last ==
                                ImageType.png.name.toString() ||
                            eventScreenController.eventDetails.value!.data!
                                    .eventFile![i].eventFile
                                    .toString()
                                    .split(".")
                                    .last ==
                                ImageType.jpg.name.toString() ||
                            eventScreenController.eventDetails.value!.data!
                                    .eventFile![i].eventFile
                                    .toString()
                                    .split(".")
                                    .last ==
                                ImageType.jpeg.name.toString())
                        ? GestureDetector(
                            onTap: () {
                              Get.to(() => ViewImage(
                                  url: eventScreenController.eventDetails.value!
                                      .data!.eventFile![i].eventFile
                                      .toString()));
                            },
                            child: Container(
                              width: 200,
                              height: 150,
                              margin: EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  image: DecorationImage(
                                      image: NetworkImage(eventScreenController
                                          .eventDetails
                                          .value!
                                          .data!
                                          .eventFile![i]
                                          .eventFile
                                          .toString()),
                                      fit: BoxFit.fill)),
                            ),
                          )
                        : GestureDetector(
                            onTap: () async {
                              final Uri url = Uri.parse(eventScreenController
                                  .eventDetails
                                  .value!
                                  .data!
                                  .eventFile![i]
                                  .eventFile
                                  .toString());
                              if (!await launchUrl(url)) {
                                print(eventScreenController.eventDetails.value!
                                    .data!.eventFile![i].eventFile
                                    .toString());
                              }
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.file_download_rounded,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                Text(
                                  MyStrings.downloadFile,
                                  style: MyStyles.semiBold14.copyWith(
                                      color: AppColor.blueLight,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColor.blueLight),
                                ),
                              ],
                            ),
                          )
                  ]
                ],
              ),
            ),
          );
        }),
        bottomNavigationBar: Obx(() {
          return Container(
            height: 130,
            width: double.infinity,
            margin:
                const EdgeInsets.only(left: 20, right: 20, bottom: 30, top: 10),
            child: (eventScreenController.eventDetails.value == null)
                ? null
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (Globals.userId ==
                          eventScreenController
                              .eventDetails.value!.data!.authority!.userId
                              .toString())
                        eventScreenController.StatusOptions.length > 0
                            ? SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: CustomElevatedButton(
                                    text: MyStrings.statusUpdate,
                                    onPressed: () async {
                                      await showDialog(
                                          context: context,
                                          builder: (context) {
                                            return Dialog(
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          20)),
                                              child: Container(
                                                height: 300,
                                                padding: EdgeInsets.all(30),
                                                decoration: BoxDecoration(
                                                    color: AppColor.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12)),
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: eventScreenController
                                                              .StatusOptions
                                                              .length >
                                                          0
                                                      ? eventScreenController
                                                              .StatusOptionsName
                                                          .map((data) {
                                                          return Container(
                                                            margin: EdgeInsets
                                                                .symmetric(
                                                                    vertical:
                                                                        5),
                                                            height: 50,
                                                            width:
                                                                double.infinity,
                                                            child:
                                                                CustomElevatedButton(
                                                                    text: data,
                                                                    onPressed:
                                                                        () async {
                                                                      var index = eventScreenController
                                                                              .StatusOptionsName
                                                                          .indexOf(
                                                                              data);
                                                                      await eventScreenController.statusUpdate(
                                                                          eventScreenController
                                                                              .eventDetails
                                                                              .value!
                                                                              .data!
                                                                              .id!,
                                                                          eventScreenController
                                                                              .StatusOptions[index]);
                                                                    }),
                                                          );
                                                        }).toList()
                                                      : [
                                                          Text(
                                                            eventScreenController
                                                                .eventDetails
                                                                .value!
                                                                .data!
                                                                .status
                                                                .toString(),
                                                            style: MyStyles
                                                                .semiBold14
                                                                .copyWith(
                                                                    color:
                                                                        AppColor
                                                                            .red),
                                                          )
                                                        ],
                                                ),
                                              ),
                                            );
                                          });
                                      setState(() {});
                                    }),
                              )
                            : Text(
                                eventScreenController
                                    .eventDetails.value!.data!.status
                                    .toString(),
                                style: MyStyles.semiBold14
                                    .copyWith(color: AppColor.red),
                              ),
                      const SizedBox(
                        height: 20,
                      ),
                      if (Globals.userId !=
                              eventScreenController
                                  .eventDetails.value!.data!.authority!.userId
                                  .toString() &&
                          EventStatus.STARTED.name ==
                              eventScreenController
                                  .eventDetails.value!.data!.status
                                  .toString())
                        SizedBox(
                          height: 50,
                          width: double.infinity,
                          child: CustomElevatedButton(
                              text: MyStrings.startEventWork,
                              onPressed: () {
                                Get.toNamed(AppRoutes.eventWorkScreen,
                                        arguments: eventScreenController
                                            .eventDetails.value!.data!.id
                                            .toString())!
                                    .then((value) async {});
                              }),
                        ),
                    ],
                  ),
          );
        }),
      );
    });
  }
}
