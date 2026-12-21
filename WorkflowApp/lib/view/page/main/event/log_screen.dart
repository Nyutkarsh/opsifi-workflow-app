import 'package:opsifi_flutter/controller/main/event/event_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_qr_scanner.dart';
import 'package:opsifi_flutter/view/widget/custom_text_form_field_with_label.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  EventScreenController eventScreenController =
      Get.isRegistered<EventScreenController>()
          ? Get.find<EventScreenController>()
          : Get.put(EventScreenController());
  String? status;
  final productIdController = TextEditingController();
  final userNameController = TextEditingController();
  final productIdFocus = FocusNode();
  final userNameFocus = FocusNode();
  String eventId = Get.arguments["event_id"].toString();

  @override
  void initState() {
    status = Get.arguments["status"];
    eventScreenController.clearLogsCache();
    eventScreenController.getLogs(eventId);
    super.initState();
  }

  final dialogueForm = GlobalKey<FormState>();

  scanAndSearch() {
    if (eventScreenController.searchProductBarcodeId.value.isEmpty) {
      Get.back();
      Get.to(() => CustomQRScanner(onScan: (barcode) {
            Get.back();
            final dialogueForm = GlobalKey<FormState>();
            eventScreenController.productBarcodeId = productIdController.text;
            userNameController.text = "";
            productIdController.text = barcode.rawValue!;
            showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) {
                  return Dialog(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      child: Form(
                        key: dialogueForm,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.topRight,
                                child: InkWell(
                                  onTap: () {
                                    Get.back();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      color: AppColor.white,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      color: AppColor.appPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              CustomTextFormFieldWithLabel(
                                controller: productIdController,
                                label: MyStrings.productId,
                                hintText: MyStrings.productId,
                                isReadOnly: true,
                                focusNode: productIdFocus,
                                validator: (value) => Validator.validateNull(
                                    MyStrings.productId, value),
                              ),
                              CustomTextFormFieldWithLabel(
                                controller: userNameController,
                                label: MyStrings.username,
                                hintText: MyStrings.username,
                                focusNode: userNameFocus,
                              ),
                              Container(
                                width: double.infinity,
                                height: 48,
                                margin: const EdgeInsets.only(top: 20),
                                child: CustomElevatedButton(
                                    text: "Search ",
                                    onPressed: () {
                                      eventScreenController.clearLogsCache();
                                      eventScreenController
                                          .searchProductBarcodeId
                                          .value = barcode.rawValue!;
                                      eventScreenController.productBarcodeId =
                                          productIdController.text;
                                      eventScreenController.username =
                                          userNameController.text;
                                      eventScreenController.getLogs(eventId);
                                      Get.back();
                                    }),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                });
          }));
    } else {
      eventScreenController.clearLogsCache();
      eventScreenController.getLogs(eventId);
    }
  }

  bool isScan = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          MyStrings.logs,
          style: MyStyles.semiBold18,
        ),
        actions: [
          GestureDetector(
            onTap: () {
              productIdController.text = '';
              showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (context) {
                    return Dialog(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: Form(
                          key: dialogueForm,
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: InkWell(
                                    onTap: () {
                                      Get.back();
                                    },
                                    child: Container(
                                      padding: EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColor.white,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Icon(
                                        Icons.close,
                                        color: AppColor.appPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                                CustomTextFormFieldWithLabel(
                                  controller: productIdController,
                                  label: MyStrings.productId,
                                  hintText: MyStrings.productId,
                                  isReadOnly: false,
                                  focusNode: productIdFocus,
                                  validator: (value) => Validator.validateNull(
                                      MyStrings.productId, value),
                                ),
                                CustomTextFormFieldWithLabel(
                                  controller: userNameController,
                                  label: MyStrings.username,
                                  hintText: MyStrings.username,
                                  focusNode: userNameFocus,
                                ),
                                Align(
                                  alignment: Alignment.topLeft,
                                  child: Text(
                                    'Scan & Search',
                                    style: MyStyles.semiBold16
                                        .copyWith(height: 2.5),
                                  ),
                                ),
                                InkWell(
                                  onTap: scanAndSearch,
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(15),
                                        border: Border.all(
                                            color: AppColor.appPrimary)),
                                    child: const Center(
                                      child: Icon(
                                        Icons.document_scanner_outlined,
                                        size: 50,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 30,
                                ),
                                Container(
                                  width: double.infinity,
                                  height: 48,
                                  margin: const EdgeInsets.only(top: 20),
                                  child: CustomElevatedButton(
                                      text: "Search ",
                                      onPressed: () {
                                        eventScreenController.clearLogsCache();
                                        eventScreenController
                                            .searchProductBarcodeId
                                            .value = productIdController.text;
                                        eventScreenController.productBarcodeId =
                                            productIdController.text;
                                        eventScreenController.username =
                                            userNameController.text;
                                        eventScreenController.getLogs(eventId);
                                        Get.back();
                                      }),
                                ),
                                SizedBox(
                                  height: 30,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  });
            },
            child: Obx(() {
              return (eventScreenController
                      .searchProductBarcodeId.value.isNotEmpty)
                  ? InkWell(
                      onTap: () {
                        eventScreenController.clearLogsCache();
                        eventScreenController.getLogs(eventId);
                      },
                      child: Text(
                        "${MyStrings.clearSearch} (${eventScreenController.searchProductBarcodeId.value})",
                        style: MyStyles.semiBold14
                            .copyWith(color: AppColor.appPrimary),
                      ),
                    )
                  : Icon(
                      Icons.search,
                      color: AppColor.appPrimary,
                    );
            }),
          ),
          const SizedBox(
            width: 20,
          )
        ],
      ),
      body: Obx(() {
        if (eventScreenController.logsDetails.value == null) {
          return Center(
            child: CircularProgressIndicator(
              color: AppColor.appPrimary,
            ),
          );
        }
        return GetBuilder<EventScreenController>(
            builder: (eventScreenController) {
          return NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollEndNotification &&
                    notification.metrics.extentAfter == 0) {
                  if (!eventScreenController.loadLogsList) {
                    eventScreenController.page = eventScreenController.page + 1;
                    eventScreenController.getLogs(eventId);
                  }
                }
                return false;
              },
              child: ListView.builder(
                  itemCount:
                      eventScreenController.logsDetails.value!.data!.length,
                  itemBuilder: (context, index) {
                    return Obx(() {
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 7),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: AppColor.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                  color: AppColor.grey.withOpacity(0.4),
                                  blurRadius: 15.0)
                            ]),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                RichText(
                                    text: TextSpan(children: [
                                  TextSpan(
                                      text: eventScreenController.logsDetails
                                          .value!.data![index].productBarcodeId
                                          .toString(),
                                      style: MyStyles.semiBold14
                                          .copyWith(color: Colors.blue)),
                                  TextSpan(
                                      text: "  ● ",
                                      style: MyStyles.semiBold16.copyWith(
                                          color: AppColor.appPrimary)),
                                  TextSpan(
                                      text: eventScreenController.logsDetails
                                          .value!.data![index].user!.username
                                          .toString(),

                                      style: MyStyles.semiBold14.copyWith(
                                        color: AppColor.greyText,fontSize: 13
                                      ))
                                ])),
                                if (Globals.userId ==
                                    eventScreenController.eventDetails.value!
                                        .data!.authority!.userId
                                        .toString())
                                  (status.toString() ==
                                          EventStatus.STARTED.name.toString())
                                      ? GestureDetector(
                                          onTap: () {
                                            Get.toNamed(
                                                    AppRoutes.editLogsScreen,
                                                    arguments: index)!
                                                .then((value) {
                                              setState(() {});
                                            });
                                          },
                                          child: Icon(
                                            Icons.edit,
                                            color: AppColor.appPrimary,
                                          ))
                                      : const SizedBox()
                              ],
                            ),
                            const SizedBox(
                              height: 6,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('dd MMM, yyyy hh:mm a').format(
                                      eventScreenController.logsDetails.value!
                                          .data![index].dateTime!),
                                  style: MyStyles.semiBold14
                                      .copyWith(color: AppColor.greyLightText),
                                ),
                                Text(
                                  "${eventScreenController.logsDetails.value!.data![index].round}",
                                  style: MyStyles.semiBold14
                                      .copyWith(color: AppColor.titleText),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              "${MyStrings.salePrice}: Rs. ${eventScreenController.logsDetails.value!.data![index].salePrice}",
                              style: MyStyles.semiBold14
                                  .copyWith(color: AppColor.titleText),
                            ),
                            Text(
                              "${MyStrings.count}: ${eventScreenController.logsDetails.value!.data![index].count}",
                              style: MyStyles.semiBold14
                                  .copyWith(color: AppColor.titleText),
                            ),
                            Text(
                              "${MyStrings.current_count}: ${eventScreenController.logsDetails.value!.data![index].currentCount}",
                              style: MyStyles.semiBold14
                                  .copyWith(color: AppColor.titleText),
                            ),
                          ],
                        ),
                      );
                      // }
                      return const SizedBox();
                    });
                  }));
        });
      }),
    );
  }
}
