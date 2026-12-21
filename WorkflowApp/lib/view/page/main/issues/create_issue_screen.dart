import 'package:opsifi_flutter/controller/main/issues/issues_controller.dart';
import 'package:opsifi_flutter/model/response/login/department_list_model.dart';
import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/model/response/login/store_list_model.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/page/main/issues/subDeptBottomSheet.dart';
import 'package:opsifi_flutter/view/widget/customRadioButton.dart';
import 'package:opsifi_flutter/view/widget/custom_dropdown.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_image_view.dart';
import 'package:opsifi_flutter/view/widget/custom_text_form_field_with_label.dart';
import 'package:opsifi_flutter/view/widget/pickImageWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../../widget/custom_toast.dart';

class CreateIssueScreen extends StatefulWidget {
  const CreateIssueScreen({super.key});

  @override
  State<CreateIssueScreen> createState() => _CreateIssueScreenState();
}

class _CreateIssueScreenState extends State<CreateIssueScreen> {
  var selectedYourSubDepartmentName;

  var selectedSubDepartmentName;

  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  RxString storeId = "".obs;
  RxString departmentId = "".obs;

  RxString sourceStoreId = "".obs;
  RxString sourceDepartmentId = "".obs;
  RxString sourceSubYourDepartmentId = "".obs;
  RxString sourceSubDepartmentId = "".obs;
  RxString sourceSubHeadOfficeDepartmentId = "".obs;
  DepartmentData? selectedSourceDestinationDepartment;
  StoresAccess? selectedStore;
  RxString userId = "".obs;
  RxList<DepartmentData> departmentDataList = <DepartmentData>[].obs;
  RxList<StoreUser> storeUserList = <StoreUser>[].obs;
  StoreUser? selectedstoreUserList;
  DepartmentData? selectedDestinationDepartment;
  FocusNode titleFocusNode = FocusNode();
  FocusNode descriptionFocusNode = FocusNode();

  RxList<DepartmentData> departmentListHeadOffice = <DepartmentData>[].obs;

  IssuesController issuesController = Get.isRegistered<IssuesController>()
      ? Get.find<IssuesController>()
      : Get.put(IssuesController());

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      titleFocusNode.addListener(() {
        setState(() {});
      });
      descriptionFocusNode.addListener(() {
        setState(() {});
      });
      issuesController.departmentListResponse.value =
          DeparmentListResponse.fromJson({
        "status": 200,
        "responseCode": 1,
        "success": true,
        "message": "Data successfully",
        "data": {"data": [], "meta": null}
      });
      sourceStoreId.value = Globals.storeId.toString();

      try {
        departmentDataList.value = Globals.storeList
            .where((store) => store.id == Globals.storeId)
            .toList()[0]
            .department!;
        print(
            "stiore list ${Globals.storeList.where((store) => store.id == Globals.storeId).toList()[0].storeName}");
      } catch (e) {}
      issuesController.getStoreList();
      setState(() {});
    });
  }

  bool isSubYourDepartment = false;
  bool isSubDepartment = false;
  bool isSubHeadDepartment = false;
  String? _selectedDropdownValue2;
  String? _selectedDropdownValue1;
  String? _selectedDropdownValue;

  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) async {
        issuesController.emptyImageList();
        setState(() {});
      },
      child: GetBuilder<IssuesController>(builder: (issuesController) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            title: const Text(
              MyStrings.raiseIssue,
              style: MyStyles.semiBold18,
            ),
          ),
          body: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextFormFieldWithLabel(
                      controller: titleController,
                      label: "Title",
                      hintText: "Title",
                      focusNode: titleFocusNode,
                      validator: (value) =>
                          Validator.validateNull('Title', value),
                    ),
                    CustomTextFormFieldWithLabel(
                      controller: descriptionController,
                      label: "Description",
                      hintText: "Description",
                      maxLines: 5,
                      focusNode: descriptionFocusNode,
                      validator: (value) =>
                          Validator.validateNull('Description', value),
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
                            itemCount:
                                issuesController.imageFileList.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return pickImageWidget(
                                  onTapCamera: () async {
                                    Navigator.of(context).pop();
                                    await issuesController.pickCamera();
                                  },
                                  onTapeFile: () async {
                                    Navigator.of(context).pop();
                                    await issuesController.selectImages();
                                  },
                                );
                              }
                              return Stack(
                                children: [
                                  CustomImage(
                                    width: 60,
                                    imageUrl: issuesController
                                        .imageFileList[index - 1].path,
                                    isFileType: true,
                                  ),
                                  Positioned(
                                    left: 0,
                                    top: 0,
                                    child: GestureDetector(
                                      onTap: () {
                                        issuesController.imageFileList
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
                    Obx(() {
                      if (issuesController.departmentListResponse.value ==
                          null) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColor.appPrimary,
                          ),
                        );
                      }
                      return Column(
                        children: [
                          departmentDataList.isEmpty
                              ? Container()
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 2, bottom: 0, top: 12),
                                      child: Text(
                                        "Your Department",
                                        style: MyStyles.medium13.copyWith(
                                          color: AppColor.titleText,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    CustomDropDown(
                                      value:
                                          selectedSourceDestinationDepartment,
                                      hintText: "Select Your Department",
                                      label: "",
                                      items: departmentDataList.map<
                                              DropdownMenuItem<DepartmentData>>(
                                          (DepartmentData value) {
                                        return DropdownMenuItem<DepartmentData>(
                                          value: value,
                                          child: Text(
                                            "${value.name} (${value.departmentId})",
                                            style: MyStyles.semiBold12.copyWith(
                                                color: AppColor.titleText),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        selectedSourceDestinationDepartment =
                                            value;
                                        sourceDepartmentId.value =
                                            value.departmentId.toString();

                                        _selectedDropdownValue2 = null;

                                        issuesController.departmentDetailAPI(
                                            deptId:
                                                value.departmentId.toString(),
                                            type: "yourSub");
                                        setState(() {
                                          isSubYourDepartment = true;
                                          issuesController.selectedGroupVal =
                                              "".obs;
                                          issuesController
                                              .selectedGroupNameVal = "".obs;
                                        });
                                      },
                                      validator: (value) =>
                                          Validator.validateNull(
                                              "Department", value),
                                    ),
                                  ],
                                ),
                          // SubDepartment UI - Not used, sending 0 in API
                          // Obx(
                          //   () {
                          //     return (issuesController
                          //                     .isHasYourSubDepartmentList
                          //                     .value ==
                          //                 true &&
                          //             isSubYourDepartment == true)
                          //         ? InkWell(
                          //             onTap: () {
                          //               subDeptBottomSheet(context,
                          //                   dropval: 1,
                          //                   subDeptList: issuesController
                          //                       .yourSubDeptBottomList);
                          //             },
                          //             child: Container(
                          //               decoration: BoxDecoration(
                          //                 color: Colors.transparent,
                          //                 border: Border.all(
                          //                     color: Theme.of(context)
                          //                         .hintColor
                          //                         .withOpacity(0.5)),
                          //                 borderRadius:
                          //                     BorderRadius.circular(10),
                          //               ),
                          //               child: Row(
                          //                 children: [
                          //                   Container(
                          //                     width: Get.width * 0.78,
                          //                     decoration: BoxDecoration(
                          //                       color: Colors.transparent,
                          //                       border: Border.all(
                          //                           color: AppColor.titleText
                          //                               .withOpacity(0.01)),
                          //                       borderRadius:
                          //                           BorderRadius.circular(15),
                          //                     ),
                          //                     child: SizedBox(
                          //                       // height: Get.height * 0.07,
                          //                       child: Container(
                          //                         margin: const EdgeInsets
                          //                             .symmetric(
                          //                             horizontal: 5,
                          //                             vertical: 0),
                          //                         decoration: BoxDecoration(
                          //                           borderRadius:
                          //                               BorderRadius.circular(
                          //                                   15),
                          //                         ),
                          //                         padding: const EdgeInsets
                          //                             .symmetric(
                          //                             horizontal: 10,
                          //                             vertical: 5),
                          //                         child: TextFormField(
                          //                           validator: (value) =>
                          //                               Validator.validateNull(
                          //                                   "Status Sub Department",
                          //                                   value),
                          //                           readOnly: true,
                          //                           style: MyStyles.medium14
                          //                               .copyWith(),
                          //                           controller: TextEditingController(
                          //                               text: issuesController
                          //                                   .selectedGroupNameVal
                          //                                   .value),
                          //                           decoration: InputDecoration(
                          //                               contentPadding:
                          //                                   EdgeInsets.fromLTRB(
                          //                                       0.0,
                          //                                       5.0,
                          //                                       0.0,
                          //                                       10.0),
                          //                               hintText:
                          //                                   'Select SubDepartment',
                          //                               hintStyle: TextStyle(
                          //                                   height: 0,
                          //                                   color: AppColor
                          //                                       .greyLightText
                          //                                       .withOpacity(
                          //                                           0.8)),
                          //                               border:
                          //                                   InputBorder.none),
                          //                         ),
                          //                       ),
                          //                     ),
                          //                   ),
                          //                   Container(
                          //                     margin:
                          //                         EdgeInsets.only(right: 10),
                          //                     // width: Get.width * 0.1,
                          //                     child: Icon(
                          //                       Icons
                          //                           .keyboard_arrow_down_outlined,
                          //                       size: 22,
                          //                       color: Theme.of(context)
                          //                           .hintColor
                          //                           .withOpacity(0.5),
                          //                     ),
                          //                   )
                          //                 ],
                          //               ),
                          //             ),
                          //           )
                          //         : SizedBox();
                          //   },
                          // ),
                          SizedBox(
                            height: 10,
                          ),
                          CustomRadioButton(
                            label: 'Select Option',
                            onChanged: (val) {
                              issuesController.setSelectedRadio(val);
                              storeId.value = "";
                              departmentId.value = "";
                              issuesController.storeListResponse.value != null;
                              selectedDestinationDepartment = null;
                              selectedstoreUserList = null;
                              storeUserList.value = [];
                              issuesController.departmentListResponse.value =
                                  DeparmentListResponse(
                                status: 200,
                                responseCode: 1,
                                success: true,
                                message: "Data cleared",
                                data: DepartmentDataWrapper(
                                  data: [],
                                  meta: null,
                                ),
                                err: null,
                              );
                              if (val == IssueRadioOption.head_office.name) {
                                issuesController.getDepartmentList();
                              }
                              issuesController.selectedSubId = "".obs;
                              issuesController.selectedSubIdName = "".obs;
                              issuesController.selectedSubHeadId = "".obs;
                              issuesController.selectedSubHeadIdName = "".obs;
                              print(
                                  'zarana----------- ${issuesController.departmentListResponse.value!.data?.data?.length}');
                              print(issuesController.selectedRadio.value);
                              setState(() {});
                            },
                          ),
                          if (IssueRadioOption.to_store.name ==
                                  issuesController.selectedRadio.value
                                      .toString() &&
                              issuesController.selectedRadio.value != "")
                            Column(
                              children: [
                                issuesController.storeListResponse.value == null
                                    ? const SizedBox()
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 2, bottom: 2, top: 12),
                                            child: Text(
                                              "Destination Facility",
                                              style: MyStyles.medium14.copyWith(
                                                color: AppColor.titleText,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          CustomDropDown(
                                            hintText:
                                                "Select Destination Facility",
                                            label: "",
                                            items: issuesController
                                                .storeListResponse.value!.data!
                                                .map<
                                                        DropdownMenuItem<
                                                            StoresAccess?>>(
                                                    (StoresAccess? value) {
                                              return DropdownMenuItem<
                                                  StoresAccess?>(
                                                value: value,
                                                child: Text(
                                                  "${value!.storeName} (${value.id})",
                                                  style: MyStyles.semiBold12
                                                      .copyWith(
                                                          color: AppColor
                                                              .titleText),
                                                ),
                                              );
                                            }).toList(),
                                            onChanged: (value) {
                                              storeId.value =
                                                  value.id.toString();
                                              selectedStore = value;
                                              selectedDestinationDepartment =
                                                  null;
                                              selectedstoreUserList = null;
                                              storeUserList.value = [];
                                              setState(() {});

                                              issuesController
                                                      .departmentListResponse
                                                      .value =
                                                  DeparmentListResponse(
                                                status: 200,
                                                responseCode: 1,
                                                success: true,
                                                message: "Data loaded",
                                                data: DepartmentDataWrapper(
                                                  data: value.department,
                                                  meta: null,
                                                ),
                                                err: null,
                                              );
                                            },
                                            validator: (value) =>
                                                Validator.validateNull(
                                                    "Facility", value),
                                          ),
                                        ],
                                      ),
                                issuesController.departmentListResponse.value!
                                        .data!.data!.isEmpty
                                    ? Container()
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 2, bottom: 2, top: 12),
                                            child: Text(
                                              "Destination Department",
                                              style: MyStyles.medium13.copyWith(
                                                color: AppColor.titleText,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          CustomDropDown(
                                            value:
                                                selectedDestinationDepartment,
                                            hintText:
                                                "Select Destination Department",
                                            label: "",
                                            items: issuesController
                                                .departmentListResponse
                                                .value!
                                                .data!
                                                .data!
                                                .map<
                                                        DropdownMenuItem<
                                                            DepartmentData>>(
                                                    (DepartmentData value) {
                                              return DropdownMenuItem<
                                                  DepartmentData>(
                                                value: value,
                                                child: Text(
                                                  "${value.name} (${value.departmentId})",
                                                  style: MyStyles.semiBold12
                                                      .copyWith(
                                                          color: AppColor
                                                              .titleText),
                                                ),
                                              );
                                            }).toList(),
                                            onChanged: (value) {
                                              selectedDestinationDepartment =
                                                  value;
                                              departmentId.value =
                                                  value.departmentId.toString();
                                              storeUserList.value =
                                                  selectedStore!.storeUser!
                                                      .where((user) => user
                                                          .departments!
                                                          .contains(value
                                                              .departmentId))
                                                      .toList();
                                              selectedstoreUserList = null;
                                              setState(() {
                                                isSubDepartment = true;
                                              });

                                              if (IssueRadioOption
                                                          .to_store.name ==
                                                      issuesController
                                                          .selectedRadio.value
                                                          .toString() &&
                                                  issuesController.selectedRadio
                                                          .value !=
                                                      "") {
                                                setState(() {
                                                  isSubDepartment = true;
                                                });
                                              } else {
                                                setState(() {
                                                  isSubDepartment = false;
                                                });
                                              }
                                              issuesController.selectedSubId =
                                                  "".obs;
                                              issuesController
                                                  .selectedSubIdName = "".obs;
                                              issuesController
                                                  .selectedSubHeadId = "".obs;
                                              issuesController
                                                      .selectedSubHeadIdName =
                                                  "".obs;
                                              issuesController.departmentDetailAPI(
                                                  deptId: value.departmentId
                                                      .toString(),
                                                  type: "sub",
                                                  isHead: IssueRadioOption
                                                                  .to_store
                                                                  .name ==
                                                              issuesController
                                                                  .selectedRadio
                                                                  .value
                                                                  .toString() &&
                                                          issuesController
                                                                  .selectedRadio
                                                                  .value !=
                                                              ""
                                                      ? false
                                                      : true);
                                            },
                                            validator: (value) =>
                                                Validator.validateNull(
                                                    "Department", value),
                                          ),
                                        ],
                                      ),
                                SizedBox(
                                  height: 15,
                                ),
                                // SubDepartment UI - Not used, sending 0 in API
                                // Obx(
                                //   () {
                                //     return (issuesController
                                //                     .isHasSubDepartmentList
                                //                     .value ==
                                //                 true &&
                                //             isSubDepartment == true &&
                                //             issuesController
                                //                 .subDeptBottomList.isNotEmpty)
                                //         ? InkWell(
                                //             onTap: () {
                                //               subDeptBottomSheet(context,
                                //                   dropval: 2,
                                //                   subDeptList: issuesController
                                //                       .subDeptBottomList);
                                //             },
                                //             child: Container(
                                //               decoration: BoxDecoration(
                                //                 color: Colors.transparent,
                                //                 border: Border.all(
                                //                     color: Theme.of(context)
                                //                         .hintColor
                                //                         .withOpacity(0.5)),
                                //                 borderRadius:
                                //                     BorderRadius.circular(10),
                                //               ),
                                //               child: Row(
                                //                 children: [
                                //                   Container(
                                //                     width: Get.width * 0.78,
                                //                     decoration: BoxDecoration(
                                //                       color: Colors.transparent,
                                //                       border: Border.all(
                                //                           color: AppColor
                                //                               .titleText
                                //                               .withOpacity(
                                //                                   0.01)),
                                //                       borderRadius:
                                //                           BorderRadius.circular(
                                //                               15),
                                //                     ),
                                //                     child: SizedBox(
                                //                       // height: Get.height * 0.07,
                                //                       child: Container(
                                //                         margin: const EdgeInsets
                                //                             .symmetric(
                                //                             horizontal: 5,
                                //                             vertical: 0),
                                //                         decoration:
                                //                             BoxDecoration(
                                //                           borderRadius:
                                //                               BorderRadius
                                //                                   .circular(15),
                                //                         ),
                                //                         padding:
                                //                             const EdgeInsets
                                //                                 .symmetric(
                                //                                 horizontal: 10,
                                //                                 vertical: 5),
                                //                         child: TextFormField(
                                //                           validator: (value) =>
                                //                               Validator
                                //                                   .validateNull(
                                //                                       "subDepartment",
                                //                                       value),
                                //                           readOnly: true,
                                //                           style: MyStyles
                                //                               .medium14
                                //                               .copyWith(),
                                //                           controller: TextEditingController(
                                //                               text: issuesController
                                //                                   .selectedSubIdName
                                //                                   .value),
                                //                           decoration: InputDecoration(
                                //                               contentPadding:
                                //                                   EdgeInsets
                                //                                       .fromLTRB(
                                //                                           0.0,
                                //                                           0.0,
                                //                                           0.0,
                                //                                           0.0),
                                //                               hintStyle: TextStyle(
                                //                                   height: 0,
                                //                                   color: AppColor
                                //                                       .greyLightText
                                //                                       .withOpacity(
                                //                                           0.8)),
                                //                               hintText:
                                //                                   'Select SubDepartment',
                                //                               border:
                                //                                   InputBorder
                                //                                       .none),
                                //                         ),
                                //                       ),
                                //                     ),
                                //                   ),
                                //                   Container(
                                //                     margin: EdgeInsets.only(
                                //                         right: 10),
                                //                     // width: Get.width * 0.1,
                                //                     child: Icon(
                                //                       Icons
                                //                           .keyboard_arrow_down_outlined,
                                //                       size: 22,
                                //                       color: Theme.of(context)
                                //                           .hintColor
                                //                           .withOpacity(0.5),
                                //                     ),
                                //                   )
                                //                 ],
                                //               ),
                                //             ),
                                //           )
                                //         : SizedBox();
                                //   },
                                // ),
                              ],
                            ),
                          SizedBox(
                            height: 5,
                          ),
                          issuesController.departmentListResponse.value!.data!
                                      .data!.isNotEmpty &&
                                  issuesController.selectedRadio.value ==
                                      IssueRadioOption.head_office.name
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 2, bottom: 2, top: 12),
                                      child: Text(
                                        "Destination Department",
                                        style: MyStyles.medium13.copyWith(
                                          color: AppColor.titleText,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    CustomDropDown(
                                      value: selectedDestinationDepartment,
                                      hintText: "Select Destination Department",
                                      label: "",
                                      items: issuesController
                                          .departmentListResponse
                                          .value!
                                          .data!
                                          .data!
                                          .map<
                                                  DropdownMenuItem<
                                                      DepartmentData>>(
                                              (DepartmentData value) {
                                        return DropdownMenuItem<DepartmentData>(
                                          value: value,
                                          child: Text(
                                            "${value.name} (${value.departmentId})",
                                            style: MyStyles.semiBold12.copyWith(
                                                color: AppColor.titleText),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        selectedDestinationDepartment = value;
                                        departmentId.value =
                                            value.departmentId.toString();
                                        setState(() {});
                                        print(
                                            'check--------------dept---------------2');

                                        if (IssueRadioOption.to_store.name ==
                                                issuesController
                                                    .selectedRadio.value
                                                    .toString() &&
                                            issuesController
                                                    .selectedRadio.value !=
                                                "") {
                                          setState(() {
                                            isSubHeadDepartment = false;
                                          });
                                        } else {
                                          setState(() {
                                            isSubHeadDepartment = true;
                                          });
                                        }
                                        _selectedDropdownValue1 = null;
                                        _selectedDropdownValue = null;

                                        if (IssueRadioOption.to_store.name ==
                                                issuesController
                                                    .selectedRadio.value
                                                    .toString() &&
                                            issuesController
                                                    .selectedRadio.value !=
                                                "") {
                                          setState(() {
                                            issuesController
                                                    .isHasSubDepartmentList
                                                    .value ==
                                                true;
                                            isSubDepartment = true;
                                            isSubHeadDepartment = false;
                                          });
                                        } else {
                                          setState(() {
                                            issuesController
                                                    .isHasSubHeadDepartmentList
                                                    .value ==
                                                true;
                                            isSubHeadDepartment = true;
                                            isSubDepartment = false;
                                          });
                                        }
                                        issuesController.departmentDetailAPI(
                                            deptId:
                                                value.departmentId.toString(),
                                            type: "sub",
                                            isHead: IssueRadioOption
                                                            .to_store.name ==
                                                        issuesController
                                                            .selectedRadio.value
                                                            .toString() &&
                                                    issuesController
                                                            .selectedRadio
                                                            .value !=
                                                        ""
                                                ? false
                                                : true);
                                      },
                                      validator: (value) =>
                                          Validator.validateNull(
                                              "Department", value),
                                    )
                                  ],
                                )
                              : Container(),
                          storeUserList.isEmpty
                              ? Container()
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 2, bottom: 2, top: 12),
                                      child: Text(
                                        "Select User",
                                        style: MyStyles.medium13.copyWith(
                                          color: AppColor.titleText,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    CustomDropDown(
                                      hintText: "Select User",
                                      label: "",
                                      value: selectedstoreUserList,
                                      items: storeUserList
                                          .map<DropdownMenuItem<StoreUser>>(
                                              (StoreUser value) {
                                        return DropdownMenuItem<StoreUser>(
                                          value: value,
                                          child: Text(
                                            "${value.name} (${value.userId})",
                                            style: MyStyles.semiBold12.copyWith(
                                                color: AppColor.titleText),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        selectedstoreUserList = value;
                                        userId.value = value.userId.toString();
                                        setState(() {});
                                      },
                                      validator: (value) =>
                                          Validator.validateNull(
                                              "User ID", value),
                                    ),
                                  ],
                                ),
                          // SubDepartment UI - Not used, sending 0 in API
                          // Obx(
                          //   () {
                          //     return (issuesController
                          //                     .isHasSubHeadDepartmentList
                          //                     .value ==
                          //                 true &&
                          //             isSubHeadDepartment == true)
                          //         ? InkWell(
                          //             onTap: () {
                          //               subDeptBottomSheet(
                          //                 context,
                          //                 dropval: 3,
                          //                 subDeptList: issuesController
                          //                     .subDeptBottomList,
                          //               );
                          //             },
                          //             child: Container(
                          //               decoration: BoxDecoration(
                          //                 color: Colors.transparent,
                          //                 border: Border.all(
                          //                     color: Theme.of(context)
                          //                         .hintColor
                          //                         .withOpacity(0.5)),
                          //                 borderRadius:
                          //                     BorderRadius.circular(10),
                          //               ),
                          //               child: Row(
                          //                 children: [
                          //                   Container(
                          //                     width: Get.width * 0.78,
                          //                     decoration: BoxDecoration(
                          //                       color: Colors.transparent,
                          //                       border: Border.all(
                          //                           color: AppColor.titleText
                          //                               .withOpacity(0.01)),
                          //                       borderRadius:
                          //                           BorderRadius.circular(15),
                          //                     ),
                          //                     child: SizedBox(
                          //                       // height: Get.height * 0.056,
                          //                       child: Container(
                          //                         margin: const EdgeInsets
                          //                             .symmetric(
                          //                             horizontal: 5,
                          //                             vertical: 0),
                          //                         decoration: BoxDecoration(
                          //                           borderRadius:
                          //                               BorderRadius.circular(
                          //                                   15),
                          //                         ),
                          //                         padding: const EdgeInsets
                          //                             .symmetric(
                          //                             horizontal: 10,
                          //                             vertical: 5),
                          //                         child: TextFormField(
                          //                           validator: (value) =>
                          //                               Validator.validateNull(
                          //                                   "SubDepartment",
                          //                                   value),
                          //                           readOnly: true,
                          //                           style: MyStyles.medium14
                          //                               .copyWith(),
                          //                           controller: TextEditingController(
                          //                               text: issuesController
                          //                                   .selectedSubHeadIdName
                          //                                   .value),
                          //                           decoration: InputDecoration(
                          //                               contentPadding:
                          //                                   EdgeInsets.fromLTRB(
                          //                                       0.0,
                          //                                       0.0,
                          //                                       0.0,
                          //                                       0.0),
                          //                               hintStyle: TextStyle(
                          //                                   height: 0,
                          //                                   color: AppColor
                          //                                       .greyLightText
                          //                                       .withOpacity(
                          //                                           0.8)),
                          //                               hintText:
                          //                                   'Select SubDepartment',
                          //                               border:
                          //                                   InputBorder.none),
                          //                         ),
                          //                       ),
                          //                     ),
                          //                   ),
                          //                   Container(
                          //                     margin:
                          //                         EdgeInsets.only(right: 10),
                          //                     // width: Get.width * 0.1,
                          //                     child: Icon(
                          //                       Icons
                          //                           .keyboard_arrow_down_outlined,
                          //                       size: 22,
                          //                       color: Theme.of(context)
                          //                           .hintColor
                          //                           .withOpacity(0.5),
                          //                     ),
                          //                   )
                          //                 ],
                          //               ),
                          //             ),
                          //           )
                          //         : SizedBox();
                          //   },
                          // ),
                        ],
                      );
                    }),
                    // if (issuesController.departmentListResponse.value != null)
                    //   Obx(() {
                    //     return Column(children: []);
                    //   }),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Obx(() {
            return Container(
              height: 50,
              width: double.infinity,
              margin: const EdgeInsets.only(
                  left: 20, right: 20, bottom: 50, top: 20),
              child: CustomElevatedButton(
                  text: MyStrings.raisedSend,
                  loading: issuesController.isLoading.value,
                  useGradient: true,
                  onPressed: () async {
                    setState(() {});

                    List<dynamic> imagelist = [];
                    if (issuesController.imageFileList.isNotEmpty) {
                      imagelist = await issuesController.uploadImage(
                          issuesController.imageFileList, Uuid().v1());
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

                    // SubDepartment validation - Not used, sending 0 in API
                    // if (issuesController.isHasYourSubDepartmentList.value ==
                    //     true) {
                    //   if (issuesController.subDepartmentSelectedID.value ==
                    //       "") {
                    //     CustomToast.instance
                    //         .showMsg('Please Select Your Sub department');
                    //     return true;
                    //   }
                    // }

                    setState(() {});
                    print('issuesController.subDepartmentSelectedID.value');
                    print(issuesController.selectedRadio.value);
                    if (formKey.currentState!.validate()) {
                      if (issuesController.selectedRadio.value == "0") {
                        CustomToast.instance.showMsg('Please Select Type');
                        return true;
                      }
                      // if (issuesController.isHasSubDepartmentList.value ==
                      //     true) {
                      //   if (issuesController
                      //           .subYourDepartmentSelectedID.value ==
                      //       "") {
                      //     CustomToast.instance
                      //         .showMsg('Please Select Sub department');
                      //     return true;
                      //   }
                      // }

                      // Sending 0 for subdepartments as they are not used
                      await issuesController.createIssue(
                          userId.value.isEmpty ? null : int.parse(userId.value),
                          storeId.value,
                          departmentId.value,
                          sourceStoreId.value,
                          sourceDepartmentId.value,
                          titleController.text,
                          descriptionController.text,
                          issuesController.selectedRadio.value ==
                                  IssueRadioOption.to_store.name
                              ? "TO_STORE"
                              : "HEAD_OFFICE",
                          commentAttach,
                          subDepartmentId: "0",
                          yourSubDepartmentId: "0");
                    }

                    setState(() {});
                  }),
            );
          }),
        );
      }),
    );
  }
}
