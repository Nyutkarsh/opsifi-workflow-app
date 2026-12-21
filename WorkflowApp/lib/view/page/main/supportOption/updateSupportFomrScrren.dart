import 'package:opsifi_flutter/controller/main/support/supportController.dart';
import 'package:opsifi_flutter/model/response/login/department_list_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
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

import '../../../../model/response/support/supportDetailModel.dart';

class UpdateSupportFormScreen extends StatefulWidget {
  const UpdateSupportFormScreen({super.key});

  @override
  State<UpdateSupportFormScreen> createState() =>
      _UpdateSupportFormScreenState();
}

class _UpdateSupportFormScreenState extends State<UpdateSupportFormScreen> {
  SupportController supportController = Get.isRegistered<SupportController>()
      ? Get.find<SupportController>()
      : Get.put(SupportController());

  FocusNode subjectNode = FocusNode();
  FocusNode messageNode = FocusNode();
  Rxn<List> imageListSupport = Rxn();
  RxString departmentId = "".obs;
  int supportId = Get.arguments;
  TextEditingController messageController = TextEditingController();
  TextEditingController subjectController = TextEditingController();
  RxList<DepartmentData> departmentDataList = <DepartmentData>[].obs;
  DepartmentData? selectedSourceDestinationDepartment;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      imageListSupport.value = List.from(supportController
          .supportDetailModelResponse.value!.data!.attachments!
          .split(',')
          .map((x) => x));
      departmentId.value = supportController
          .supportDetailModelResponse.value!.data!.department!.departmentId
          .toString();
      subjectController.text =
          supportController.supportDetailModelResponse.value!.data!.subject!;
      messageController.text =
          supportController.supportDetailModelResponse.value!.data!.message!;
      supportController.departmentListResponse.value =
          DeparmentListResponse.fromJson({
        "status": 200,
        "responseCode": 1,
        "success": true,
        "message": "Data successfully",
        "data": []
      });
      try {
        departmentDataList.value = Globals.storeList
            .where((store) => store.id == Globals.storeId)
            .toList()[0]
            .department!;
      } catch (e) {
        departmentDataList.value = Globals.storeList[0].department!;
      }
      departmentDataList.forEach((depart_main) {
        if (depart_main.departmentId ==
            supportController.supportDetailModelResponse.value!.data!
                .department!.departmentId!) {
          selectedSourceDestinationDepartment = depart_main;
        }
      });
    });
  }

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
            MyStrings.surveyUpdateForm,
            style: MyStyles.semiBold18,
          ),
        ),
        body: Container(
          margin: EdgeInsets.symmetric(horizontal: 20),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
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
                const SizedBox(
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
                    MyStrings.supportImageFiles,
                    style: MyStyles.semiBold15,
                  ),
                ),
                SizedBox(
                  height: 55,
                  child: Obx(() {
                    return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: imageListSupport.value?.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              CustomImage(
                                  width: 45,
                                  imageUrl:
                                      '${EndPoints.imagePreLink}${imageListSupport.value?[index]!}'),
                              Positioned(
                                left: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    imageListSupport.value?.removeAt(index);
                                    setState(() {});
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
                const SizedBox(
                  height: 80,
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
                  height: 50,
                  width: double.infinity,
                  margin: const EdgeInsets.only(
                      left: 20, right: 20, bottom: 30, top: 10),
                  child: CustomElevatedButton(
                      text: MyStrings.update,
                      loading: supportController.isLoading.value,
                      onPressed: () async {
                        setState(() {});
                        var commentAttach = null;
                        List<dynamic> imagelist = [];
                        if (supportController.imageFileList.isNotEmpty) {
                          imagelist = await supportController.uploadImage(
                              supportController.imageFileList, Uuid().v1());
                        }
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
                        if (imageListSupport.value!.isNotEmpty) {
                          if (commentAttach == null) {
                            commentAttach = "";
                          } else {
                            commentAttach = commentAttach + ",";
                          }
                          for (int i = 0;
                              i < imageListSupport.value!.length;
                              i++) {
                            commentAttach =
                                "${commentAttach + imageListSupport.value![i].replaceAll(EndPoints.imagePreLink, "")}";
                            if (imageListSupport.value!.length - 1 != i) {
                              commentAttach = commentAttach + ",";
                            }
                          }
                        }
                        await supportController.updateSupport(
                            supportId,
                            Globals.storeId,
                            departmentId.value,
                            messageController.text,
                            subjectController.text,
                            commentAttach.toString());
                        // setState(() {});
                      }),
                );
              }),
      ),
    );
  }
}
