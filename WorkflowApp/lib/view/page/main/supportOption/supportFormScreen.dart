import 'package:opsifi_flutter/controller/main/support/supportController.dart';
import 'package:opsifi_flutter/model/response/login/department_list_model.dart';
import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/model/response/login/store_list_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_dropdown.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_image_view.dart';
import 'package:opsifi_flutter/view/widget/custom_text_form_field_with_label.dart';
import 'package:opsifi_flutter/view/widget/pickImageWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class SupportFormScreen extends StatefulWidget {
  const SupportFormScreen({super.key});

  @override
  State<SupportFormScreen> createState() => _SupportFormScreenState();
}

class _SupportFormScreenState extends State<SupportFormScreen> {
  SupportController supportController = Get.isRegistered<SupportController>()
      ? Get.find<SupportController>()
      : Get.put(SupportController());

  RxList<DepartmentData> departmentDataList = <DepartmentData>[].obs;
  DepartmentData? selectedSourceDestinationDepartment;
  RxString sourceDepartmentId = "".obs;
  RxString sourceStoreId = "".obs;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      messageController.addListener(() {
        setState(() {});
      });
      subjectController.addListener(() {
        setState(() {});
      });
      supportController.departmentListResponse.value =
          DeparmentListResponse.fromJson({
            "status": 200,
            "responseCode": 1,
            "success": true,
            "message": "Data successfully",
            "data": []
          });
      sourceStoreId.value = Globals.storeId.toString();

      try {
        departmentDataList.value = Globals.storeList
            .where((store) => store.id == Globals.storeId)
            .toList()[0]
            .department!;
        print(
            "stiore list ${Globals.storeList.where((store) => store.id == Globals.storeId).toList()[0].storeName}");
      } catch (e) {
        departmentDataList.value = Globals.storeList[0].department!;
      }
    });

  }

  FocusNode subjectNode = FocusNode();
  FocusNode messageNode = FocusNode();

  TextEditingController messageController = TextEditingController();
  TextEditingController subjectController = TextEditingController();
  RxString departmentId = "".obs;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) async {
        supportController.emptyImageList();
        setState(() {});
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          automaticallyImplyLeading: true,
          title: const Text(
            MyStrings.createNewSupportTicket,
            style: MyStyles.semiBold18,
          ),
        ),
        body: Container(
          margin: EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() {
                  return departmentDataList.isEmpty
                      ? Container()
                      : CustomDropDown(
                          value: selectedSourceDestinationDepartment,
                          hintText: "Select Your Department",
                          label: "Select Your Department",
                          items: departmentDataList
                              .map<DropdownMenuItem<DepartmentData>>(
                                  (DepartmentData value) {
                            return DropdownMenuItem<DepartmentData>(
                              value: value,
                              child: Text(
                                "${value.name} (${value.departmentId})",
                                style: MyStyles.semiBold12
                                    .copyWith(color: AppColor.titleText),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            selectedSourceDestinationDepartment = value;

                            departmentId.value = value.departmentId.toString();
                          },
                          validator: (value) =>
                              Validator.validateNull("Department", value),
                        );
                }),
                SizedBox(
                  height: 10,
                ),
                CustomTextFormFieldWithLabel(
                    controller: subjectController,
                    label: "Subject",
                    hintText: "Subject",
                    focusNode: subjectNode),
                CustomTextFormFieldWithLabel(
                    controller: messageController,
                    label: "Message",
                    hintText: "Message",
                    maxLines: 5,
                    focusNode: messageNode),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    MyStrings.selectImageFiles,
                    style: MyStyles.semiBold15,
                  ),
                ),
                SizedBox(
                  height: 60,
                  child: Obx(() {
                    return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: supportController.imageFileList.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return pickImageWidget(
                              onTapCamera: () async {
                                Navigator.of(context).pop();
                                await supportController.pickCamera();
                              },
                              onTapeFile: () async {
                                Navigator.of(context).pop();
                                await supportController.selectImages();
                              },
                            );
                          }
                          return Stack(
                            children: [
                              CustomImage(
                                width: 60,
                                imageUrl: supportController
                                    .imageFileList[index - 1].path,
                                isFileType: true,
                              ),
                              Positioned(
                                left: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    supportController.imageFileList
                                        .removeAt(index - 1);
                                  },
                                  child: Icon(
                                    Icons.remove_circle_rounded,
                                    size: 25,
                                    color: AppColor.red,
                                  ),
                                ),
                              ),
                            ],
                          );
                        });
                  }),
                ),
              ],
            ),
          ),
        ),

        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: MediaQuery.of(context).viewInsets.bottom != 0
            ? null
            : Obx(() {

                return Container(
                  width: 300,
                  child: CustomElevatedButton(
                    text: MyStrings.submit,
                    loading: supportController.isLoading.value,
                    onPressed: () async {
                      setState(() {});
                      List<dynamic> imagelist = [];
                      if (supportController.imageFileList.isNotEmpty) {
                        imagelist = await supportController.uploadImage(
                            supportController.imageFileList, Uuid().v1());
                      }
                      var commentAttach = null;
                      if (imagelist.isNotEmpty) {
                        commentAttach = "";
                        for (int i = 0; i < imagelist.length; i++) {
                          commentAttach =
                              "${commentAttach + imagelist[i]["fileName"]}";
                          if (imagelist.length - 1 != i) {
                            commentAttach = commentAttach + ",";
                          }
                        }
                      }

                      await supportController.createSupport(
                          subjectController.text,
                          messageController.text,
                          Globals.storeId,
                          departmentId.value,
                          commentAttach);
                      setState(() {});
                    },
                  ),
                );
              }),
      ),
    );
  }
}
