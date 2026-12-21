import 'dart:developer';

import 'package:opsifi_flutter/controller/main/event/event_controller.dart';
import 'package:opsifi_flutter/db_handler/logs_helper.dart';
import 'package:opsifi_flutter/db_handler/product_helper.dart';
import 'package:opsifi_flutter/model/local_db/logs/logs_db.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_qr_scanner.dart';
import 'package:opsifi_flutter/view/widget/custom_text_form_field_with_label.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';

class EventWorkScreen extends StatefulWidget {
  const EventWorkScreen({super.key});

  @override
  State<EventWorkScreen> createState() => _EventWorkScreenState();
}

class _EventWorkScreenState extends State<EventWorkScreen> {
  final formKey = GlobalKey<FormState>();
  final productNameController = TextEditingController();
  final productIdController = TextEditingController();
  bool productIdEdit = true;
  final mrpController = TextEditingController();
  final currentCountController = TextEditingController();
  final countController = TextEditingController();
  final totalcuntController = TextEditingController();
  EventScreenController eventScreenController =
      Get.isRegistered<EventScreenController>()
          ? Get.find<EventScreenController>()
          : Get.put(EventScreenController());
  final productNameFocus = FocusNode();
  final productIdFocus = FocusNode();
  final mrpFocus = FocusNode();
  final totalFocus = FocusNode();
  final currentCountFocus = FocusNode();
  final countFocus = FocusNode();
  ProductDBHelper? productDBHelper;
  LogsDBHelper? logsDBHelper;
  var event_id = Get.arguments.toString();

  @override
  void initState() {
    productNameFocus.addListener(() {
      setState(() {});
    });
    productIdFocus.addListener(() {
      setState(() {});
    });
    mrpFocus.addListener(() {
      setState(() {});
    });
    currentCountFocus.addListener(() {
      setState(() {});
    });
    countFocus.addListener(() {
      setState(() {});
    });

    mrpController.text = "0";
    productNameController.text = "__";
    productDBHelper = ProductDBHelper();
    logsDBHelper = LogsDBHelper();
    checkRound();
    super.initState();
  }

  @override
  void dispose() {
    productIdController.clear();
    productNameController.clear();
    mrpController.clear();
    currentCountController.clear();
    countController.clear();
    totalcuntController.clear();
    super.dispose();
  }

  gettingSum(String barcode) {
    logsDBHelper!
        .getProductList(barcode.toString(), int.parse(mrpController.text))
        .then((value) async {
      checkRound();
      if (value.isEmpty) {
        currentCountController.text = "1";
        totalcuntController.text = "1";
        mrpController.text = mrpController.text;
        productNameController.text = "__";
      } else {
        logsDBHelper = LogsDBHelper();
        productNameController.text = "__";
        List<Map> getmain = await logsDBHelper!
            .getSubData(barcode.toString(), int.parse(mrpController.text));
        if (getmain.length > 0) {
          totalcuntController.text =
              (getmain[0]["current_count"] + getmain[0]["count"] + 1)
                  .toString();
        } else {
          totalcuntController.text = "1";
        }
        mrpController.text = mrpController.text;
        currentCountController.text = "1";
      }
      setState(() {});
    }, onError: (e) {
      CustomToast.instance.showMsg(e.toString());
    });
  }

  checkRound() {
    logsDBHelper!
        .getProductListEvent(
            eventScreenController.eventDetails.value!.data!.id.toString())
        .then((value) async {
      if (value.isNotEmpty) {
        int startIndex = rounds.indexOf(value.last.round.toString());
        if (startIndex != -1) {
          List<String> output = rounds.sublist(startIndex);
          rounds.clear();
          rounds.addAll(output);
        } else {
          rounds = ['Round 1', 'Round 2', 'Round 3', 'Round 4', "Round 5"];
        }
        _selectedRound = rounds[0];
      } else {
        _selectedRound = "Round 1";
        rounds = ['Round 1', 'Round 2', 'Round 3', 'Round 4', "Round 5"];
      }
      setState(() {});
    }, onError: (e) {});
  }

  List<String> rounds = [
    'Round 1',
    'Round 2',
    'Round 3',
    'Round 4',
    "Round 5"
  ]; // Option 2
  late String _selectedRound = "Round 1"; // Option 2

  @override
  Widget build(BuildContext context) {

    return PopScope(
      onPopInvoked: (pop) async {
        LogsDBHelper logsDBHelper = LogsDBHelper();
        List<LogsDB> list = await logsDBHelper.get(0);
        if (list.isNotEmpty) {
          List<Map<String, dynamic>> data = [
            for (int i = 0; i < list.length; i++) ...[
              {
                "uuid": list[i].uuid,
                "product_name": list[i].productName,
                "product_barcode_id": list[i].productBarcodeId,
                "mrp": list[i].mrp,
                "sale_price": list[i].salePrice,
                "current_count": list[i].currentCount,
                "count": list[i].count,
                "round": list[i].round,
                "store_id": int.parse(list[i].storeId!),
                "event_id": int.parse(list[i].eventId!),
                "date_time": list[i].dateTime
              }
            ]
          ];
          log(list.toString());
          void onSuccess() {
            for (int i = 0; i < list.length; i++) {
              try {
                logsDBHelper
                    .update(
                        LogsDB(
                            uuid: list[i].uuid,
                            productName: list[i].productName,
                            productBarcodeId: list[i].productBarcodeId,
                            mrp: list[i].mrp,
                            salePrice: list[i].salePrice,
                            currentCount: list[i].currentCount,
                            count: list[i].count,
                            round: list[i].round,
                            storeId: list[i].storeId,
                            eventId: list[i].eventId,
                            dateTime: list[i].dateTime,
                            flag: 1),
                        list[i].uuid!)
                    .then((value) {
                  log(value.toString());
                  // CustomToast.instance.showMsg("Log added Successfully");
                }, onError: (error) {
                  log(error.toString());
                });
              } catch (e) {
                log(e.toString());
              }
            }
            log("success");
          }

          await Get.find<EventScreenController>().createLogs(data, onSuccess);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: const Text(
            MyStrings.piWorkData,
            style: MyStyles.semiBold18,
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onLongPress: () => {
                      setState(() {
                        productIdEdit = false;
                        totalcuntController.text = "1";
                        productNameController.text = "__";
                        productIdFocus.requestFocus();
                      })
                    },
                    child: CustomTextFormFieldWithLabel(
                      controller: productIdController,
                      label: MyStrings.productId,
                      hintText: MyStrings.productId,
                      isReadOnly: productIdEdit,
                      focusNode: productIdFocus,
                      validator: (value) =>
                          Validator.validateNull(MyStrings.productId, value),
                    ),
                  ),
                  eventScreenController.eventDetails.value!.data!.isMrpRequired!
                      ? CustomTextFormFieldWithLabel(
                          controller: mrpController,
                          label: MyStrings.salePrice,
                          hintText: MyStrings.salePrice,
                          focusNode: mrpFocus,
                          isReadOnly: true,
                          validator: (value) => Validator.validateNull(
                              MyStrings.salePrice, value),
                        )
                      : Container(),
                  CustomTextFormFieldWithLabel(
                    controller: totalcuntController,
                    label: MyStrings.totalCount,
                    hintText: MyStrings.totalCount,
                    focusNode: totalFocus,
                    isReadOnly: true,
                    validator: (value) =>
                        Validator.validateNull(MyStrings.totalCount, value),
                  ),
                  CustomTextFormFieldWithLabel(
                    controller: countController,
                    label: MyStrings.count,
                    hintText: MyStrings.count,
                    focusNode: countFocus,
                    numberType: true,
                    validator: (value) =>
                        Validator.validateNull(MyStrings.count, value),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width - 40,
                    child: Text(
                      MyStrings.selectRound,
                      style: MyStyles.semiBold16.copyWith(height: 3.5),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    width: MediaQuery.sizeOf(context).width - 40,
                    decoration: BoxDecoration(
                        color: AppColor.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(28)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton(
                        hint: const Text(MyStrings.pleaseChooseRound),
                        value: _selectedRound,
                        onChanged: (newValue) {
                          setState(() {
                            _selectedRound = newValue!;
                          });
                        },
                        items: rounds.map((location) {
                          return DropdownMenuItem(
                            value: location,
                            child: Text(location),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                ],
              ),
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: InkWell(
          onTap: () {
            totalcuntController.text = "1";
            productIdController.clear();
            mrpController.clear();
            Get.to(() => CustomQRScanner(
                  onScan: (Barcode barcode) {
                    print(
                        "===qr enable enable ${eventScreenController.eventDetails.value!.data!.is_qrenabled} ${eventScreenController.checkBarcode(barcode.format)}");

                    // if (Get.currentRoute != AppRoutes.eventDetailScreen) {
                    Get.back();
                    // }
                    if (eventScreenController.checkBarcode(barcode.format) &&
                        eventScreenController
                                .eventDetails.value!.data!.is_qrenabled !=
                            1) {
                      CustomToast.instance
                          .showMsg(MyStrings.thisEventNotAllowQRCode);
                      return;
                    }

                    if (!eventScreenController.checkBarcode(barcode.format) &&
                        eventScreenController
                                .eventDetails.value!.data!.is_qrenabled ==
                            1) {
                      CustomToast.instance
                          .showMsg(MyStrings.thisEventNotAllowBarcode);
                      return;
                    }
                    productIdController.text = barcode.rawValue.toString();
                    if (eventScreenController
                        .eventDetails.value!.data!.isMrpRequired!) {
                      mrpController.text = "";
                    } else {
                      mrpController.text = "0";
                    }
                    final dialogueForm = GlobalKey<FormState>();
                    showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) {
                          return Dialog(
                            child: Container(
                              // height: 300,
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
                                              borderRadius:
                                                  BorderRadius.circular(15),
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
                                        validator: (value) =>
                                            Validator.validateNull(
                                                MyStrings.productId, value),
                                      ),
                                      eventScreenController.eventDetails.value!
                                              .data!.isMrpRequired!
                                          ? CustomTextFormFieldWithLabel(
                                              controller: mrpController,
                                              label: MyStrings.salePrice,
                                              hintText: MyStrings.salePrice,
                                              focusNode: mrpFocus,
                                              numberType: true,
                                              validator: (value) =>
                                                  Validator.validateNull(
                                                      MyStrings.salePrice,
                                                      value),
                                            )
                                          : Container(),
                                      SizedBox(
                                        height: 30,
                                      ),
                                      Container(
                                        width: double.infinity,
                                        height: 48,
                                        margin: const EdgeInsets.only(top: 20),
                                        child: CustomElevatedButton(
                                            text: MyStrings.submit,
                                            onPressed: () {
                                              if (dialogueForm.currentState!
                                                  .validate()) {
                                                gettingSum(barcode.rawValue!);
                                                Get.back();
                                              }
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
                        }).then((value) {
                      if (productIdController.text.isNotEmpty &&
                          mrpController.text.isNotEmpty) {
                        gettingSum(barcode.rawValue!);
                      } else {
                        CustomToast.instance
                            .showMsg(MyStrings.pleaseEnterValidData);
                        productIdController.clear();
                        totalcuntController.clear();
                        mrpController.clear();
                        countController.clear();
                      }
                    });
                  },
                ));
          },
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                color: AppColor.appPrimary),
            child: Icon(
              Icons.document_scanner_outlined,
              color: AppColor.white,
            ),
          ),
        ),
        bottomNavigationBar: Container(
          height: 50,
          width: double.infinity,
          margin:
              const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 10),
          child: CustomElevatedButton(
              text: MyStrings.submit,
              onPressed: () async {
                try {
                  if (formKey.currentState!.validate()) {
                    logsDBHelper!
                        .insert(LogsDB(
                            uuid: const Uuid().v1(),
                            productName: "__",
                            productBarcodeId:
                                productIdController.text.toString(),
                            mrp: int.parse(mrpController.text.isNotEmpty
                                ? mrpController.text.trim()
                                : "0"),
                            salePrice: int.parse(mrpController.text.isNotEmpty
                                ? mrpController.text.trim()
                                : "0"),
                            currentCount: 1,
                            round: _selectedRound,
                            user_id: Globals.userId.toString(),
                            username: Globals.userName.toString(),
                            count: int.parse(countController.text.trim()),
                            storeId: Globals.storeId.toString(),
                            eventId: eventScreenController
                                .eventDetails.value!.data!.id
                                .toString(),
                            dateTime: DateTime.now().toString(),
                            flag: 0))
                        .then((value) {
                      CustomToast.instance.showMsg(MyStrings.dataIsAdded);
                      productIdController.clear();
                      productNameController.clear();
                      totalcuntController.clear();
                      mrpController.clear();
                      mrpController.text = "0";
                      currentCountController.clear();
                      countController.clear();
                      setState(() {
                        productIdEdit = true;
                      });
                      log(value.toString());
                    }, onError: (error) {
                      CustomToast.instance.showMsg(error.toString());
                      log(error.toString());
                    });
                  }
                } catch (e) {
                  log(e.toString());
                  CustomToast.instance.showMsg(e.toString());
                }
              }),
        ),
      ),
    );
  }
}
