import 'dart:developer';
import 'package:opsifi_flutter/controller/main/event/event_controller.dart';
import 'package:opsifi_flutter/db_handler/logs_helper.dart';
import 'package:opsifi_flutter/model/local_db/logs/logs_db.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_text_form_field_with_label.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditLogsScreen extends StatefulWidget {
  const EditLogsScreen({super.key});

  @override
  State<EditLogsScreen> createState() => _EditLogsScreenState();
}

class _EditLogsScreenState extends State<EditLogsScreen> {
  final formKey = GlobalKey<FormState>();
  final productNameController = TextEditingController();
  final productIdController = TextEditingController();
  final mrpController = TextEditingController();
  final salePriceController = TextEditingController();
  final currentCountController = TextEditingController();
  final countController = TextEditingController();
  final totalcuntController = TextEditingController();
  final productNameFocus = FocusNode();
  final productIdFocus = FocusNode();
  final mrpFocus = FocusNode();
  final totalFocus = FocusNode();
  final salePriceFocus = FocusNode();
  final currentCountFocus = FocusNode();
  final countFocus = FocusNode();
  var logsDBHelper = LogsDBHelper();
  EventScreenController eventScreenController =
      Get.isRegistered<EventScreenController>() ? Get.find<EventScreenController>() : Get.put(EventScreenController());
  var index = Get.arguments;
  @override
  void initState()  {
    if(eventScreenController.logsDetails.value!.data![index].round!=null){
      _selectedRound = eventScreenController.logsDetails.value!.data![index].round.toString();
    }
    productIdController.text = eventScreenController.logsDetails.value!.data![index].productBarcodeId.toString();
    productNameController.text = eventScreenController.logsDetails.value!.data![index].productName.toString();
    salePriceController.text = eventScreenController.logsDetails.value!.data![index].salePrice.toString();
    currentCountController.text = eventScreenController.logsDetails.value!.data![index].currentCount.toString();
    countController.text = eventScreenController.logsDetails.value!.data![index].count.toString();
    mrpController.text = eventScreenController.logsDetails.value!.data![index].mrp.toString();
    getTotalAmount();
    productNameFocus.addListener(() {
      setState(() {});
    });
    productIdFocus.addListener(() {
      setState(() {});
    });
    mrpFocus.addListener(() {
      setState(() {});
    });
    salePriceFocus.addListener(() {
      setState(() {});
    });
    currentCountFocus.addListener(() {
      setState(() {});
    });
    countFocus.addListener(() {
      setState(() {});
    });

    super.initState();
  }

  getTotalAmount() async {
    List<Map> getmain = await logsDBHelper!.getSubData(eventScreenController.logsDetails.value!.data![index].productBarcodeId.toString(),int.parse(double.parse(mrpController.text).toStringAsFixed(0)));
    if(getmain.length>0){
      if(getmain[0]["current_count"]!=null){
        totalcuntController.text = (getmain[0]["current_count"] + getmain[0]["count"]).toString();
      }else{
        totalcuntController.text = (double.parse(eventScreenController.logsDetails.value!.data![index].currentCount.toString()) + double.parse(eventScreenController.logsDetails.value!.data![index].count.toString())).toStringAsFixed(0);
      }
    }
  }

  @override
  void dispose() {
    productIdController.clear();
    productNameController.clear();
    mrpController.clear();
    salePriceController.clear();
    currentCountController.clear();
    countController.clear();
    _selectedRound='';
    super.dispose();
  }
  List<String> rounds = ['Round 1', 'Round 2', 'Round 3', 'Round 4',"Round 5"]; // Option 2
  late String _selectedRound= "Round 1";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                CustomTextFormFieldWithLabel(
                  controller: productIdController,
                  label: MyStrings.productId,
                  hintText: MyStrings.productId,
                  isReadOnly: true,
                  focusNode: productIdFocus,
                  validator: (value) => Validator.validateNull(MyStrings.productId, value),
                ),
                CustomTextFormFieldWithLabel(
                  controller: mrpController,
                  label: MyStrings.salePrice,
                  hintText: MyStrings.salePrice,
                  focusNode: mrpFocus,
                  isReadOnly: true,
                  validator: (value) => Validator.validateNull(MyStrings.salePrice, value),
                ),
                CustomTextFormFieldWithLabel(
                  controller: currentCountController,
                  label: MyStrings.current_count,
                  hintText: MyStrings.current_count,
                  focusNode: currentCountFocus,
                  isReadOnly: true,
                ),
                CustomTextFormFieldWithLabel(
                  controller: countController,
                  label: MyStrings.count,
                  hintText: MyStrings.count,
                  focusNode: countFocus,
                  validator: (value) => Validator.validateNull(MyStrings.count, value),
                ),
                const SizedBox(
                  height: 10,
                ),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width-40,
                  child: Text(
                    MyStrings.selectRound,
                    style: MyStyles.semiBold16.copyWith(height: 3.5),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  width: MediaQuery.sizeOf(context).width-40,
                  decoration: BoxDecoration(
                      color: AppColor.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(28)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton(
                      hint: Text(MyStrings.pleaseChooseRound), // Not necessary for Option 1
                      value: _selectedRound,
                      onChanged: (newValue) {
                        setState(() {
                          _selectedRound = newValue!;
                        });
                      },
                      items: rounds.map((location) {
                        return DropdownMenuItem(
                          child: new Text(location),
                          value: location,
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
      bottomNavigationBar: Container(
        height: 50,
        width: double.infinity,
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 30, top: 10),
        child: CustomElevatedButton(
            text: MyStrings.edit,
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                var data = eventScreenController.logsDetails.value!.data![index];
                log(data.dateTime.toString());
                await eventScreenController.editLogs(
                    data.uuid.toString(),
                    data.productName.toString(),
                    data.productBarcodeId.toString(),
                    mrpController.text.toString(),
                    salePriceController.text.toString(),
                    _selectedRound,
                    currentCountController.text.toString(),
                    countController.text.toString(),
                    data.storeId.toString(),
                    data.eventId.toString(),
                    data.dateTime ?? DateTime.now(),
                    data.user!.user_id.toString(),
                    onSuccess);
              }
            }),
      ),
    );
  }

  void onSuccess() {
    var data = eventScreenController.logsDetails.value!.data![index];
    try {
      LogsDBHelper logsDBHelper = LogsDBHelper();
      logsDBHelper
          .update(
              LogsDB(
                  uuid: data.uuid,
                  productName: data.productName,
                  productBarcodeId: data.productBarcodeId,
                  mrp: num.parse(data.mrp!),
                  salePrice: num.parse(data.salePrice!),
                  currentCount: data.currentCount,
                  round: _selectedRound,
                  count: int.parse(countController.text),
                  storeId: data.storeId.toString(),
                  eventId: data.eventId.toString(),
                  dateTime: data.dateTime.toString(),
                  flag: 1),
              eventScreenController.logsDetails.value!.data![index].uuid!)
          .then((value) {
        log(value.toString());
      }, onError: (error) {
        log(error.toString());
      });
    } catch (e) {
      log(e.toString());
    }
    eventScreenController.logsDetails.value!.data![index].productBarcodeId = productIdController.text;
    eventScreenController.logsDetails.value!.data![index].productName = productNameController.text;
    eventScreenController.logsDetails.value!.data![index].salePrice = salePriceController.text;
    eventScreenController.logsDetails.value!.data![index].round = _selectedRound;
    eventScreenController.logsDetails.value!.data![index].count = int.parse(countController.text);
    eventScreenController.logsDetails.value!.data![index].mrp = mrpController.text;
    Get.back();
  }
}
