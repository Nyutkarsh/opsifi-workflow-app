import 'package:opsifi_flutter/controller/main/issues/issues_controller.dart';
import 'package:opsifi_flutter/model/response/issues/issue_detail_mdoel.dart';
import 'package:opsifi_flutter/model/response/login/department_list_model.dart';
import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/model/response/login/store_list_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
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
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../../widget/custom_toast.dart';

class UpdateIssueScreen extends StatefulWidget {
  const UpdateIssueScreen({super.key});

  @override
  State<UpdateIssueScreen> createState() => _UpdateIssueScreenState();
}

class _UpdateIssueScreenState extends State<UpdateIssueScreen> {
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  RxString storeId = "".obs;
  RxString departmentId = "".obs;
  RxString subDepartmentId = "".obs;
  RxString yourSubDepartmentId = "".obs;
  RxString userId = "".obs;
  Rxn<StoresAccess> storeData = Rxn();
  Rxn<DepartmentData> departmentData = Rxn();
  RxList<StoreUser> storeUserList = <StoreUser>[].obs;
  StoreUser? selectedstoreUserList;
  Rxn<List<IssueImage>> imageListIssue = Rxn();
  FocusNode titleFocusNode = FocusNode();
  FocusNode descriptionFocusNode = FocusNode();
  IssuesController issuesController = Get.isRegistered<IssuesController>()
      ? Get.find<IssuesController>()
      : Get.put(IssuesController());
  String issueId = Get.arguments.toString();
  RxList<DepartmentData> departmentDataList = <DepartmentData>[].obs;
  RxString sourceStoreId = "".obs;
  RxString sourceDepartmentId = "".obs;
  DepartmentData? selectedSourceDestinationDepartment;
  StoresAccess? selectedStore;
  DepartmentData? selectedDestinationDepartment;

  void dataCheckAndSet() async {
    titleFocusNode.addListener(() {
      setState(() {});
    });
    descriptionFocusNode.addListener(() {
      setState(() {});
    });
    titleController.text =
        issuesController.issueDetailResponse.value!.data!.title!;
    descriptionController.text =
        issuesController.issueDetailResponse.value!.data!.description!;
    storeId.value = issuesController.issueDetailResponse.value!.data!.store !=
            null
        ? issuesController.issueDetailResponse.value!.data!.store!.id.toString()
        : "";
    imageListIssue.value = List<IssueImage>.from(issuesController
        .issueDetailResponse.value!.data!.issueImages!
        .map((x) => IssueImage.fromJson(x.toJson())));
    sourceStoreId.value =
        issuesController.issueDetailResponse.value!.data!.yourstore != null
            ? issuesController.issueDetailResponse.value!.data!.yourstore!.id!
                .toString()
            : "";
    userId.value =
        issuesController.issueDetailResponse.value!.data!.assignToUserId != null
            ? issuesController.issueDetailResponse.value!.data!.assignToUserId!
                .toString()
            : "";
    sourceDepartmentId.value = issuesController
        .issueDetailResponse.value!.data!.yourdepartment!.departmentId!
        .toString();

    if (issuesController.issueDetailResponse.value!.data!.department != null) {
      departmentId.value = issuesController
          .issueDetailResponse.value!.data!.department!.departmentId
          .toString();
      issuesController.departmentDetailAPI(
          deptId: issuesController
              .issueDetailResponse.value!.data!.yourdepartment?.departmentId
              .toString(),
          // isHead:
          // issuesController.issueDetailResponse.value?.data?.issue_type ==
          //     IssueRadioOption.head_office.name.toLowerCase()
          //     ? true
          //     : false,
          type: "yourSub");
      print('check --------- sub--------------');

      print(issuesController
          .issueDetailResponse.value?.data?.subdepartment?.subDepartmentId
          .toString());
      issuesController.departmentDetailAPI(
          deptId: issuesController
              .issueDetailResponse.value?.data?.department?.departmentId
              .toString(),
          isHead:
              issuesController.issueDetailResponse.value?.data?.issue_type ==
                      IssueRadioOptionType.HEAD_OFFICE.name
                  ? true
                  : false,
          type: "sub");
    }

    if (issuesController.issueDetailResponse.value!.data!.subdepartment !=
        null) {
      subDepartmentId.value = issuesController
          .issueDetailResponse.value!.data!.subdepartment!.subDepartmentId
          .toString();
      print('check-------- ${IssueRadioOptionType.HEAD_OFFICE.name}');
      if (issuesController.issueDetailResponse.value?.data?.issue_type ==
          IssueRadioOptionType.HEAD_OFFICE.name) {
        issuesController.selectedSubHeadId.value = issuesController
            .issueDetailResponse.value!.data!.subdepartment!.subDepartmentId
            .toString();
        issuesController.selectedSubHeadIdName.value = issuesController
            .issueDetailResponse.value!.data!.subdepartment!.name
            .toString();

        issuesController.isHasSubHeadDepartmentList.value = true;
      } else if (issuesController.issueDetailResponse.value?.data?.issue_type ==
          IssueRadioOptionType.TO_STORE.name) {
        issuesController.selectedSubId.value = issuesController
            .issueDetailResponse.value!.data!.subdepartment!.subDepartmentId
            .toString();
        issuesController.selectedSubIdName.value = issuesController
            .issueDetailResponse.value!.data!.subdepartment!.name
            .toString();

        issuesController.isHasSubDepartmentList.value = true;
        print(
            'name sub mame------ ${issuesController.selectedSubIdName.value}');
      }
    }
    if (issuesController.issueDetailResponse.value!.data!.yoursubdepartment !=
        null) {
      yourSubDepartmentId.value = issuesController
          .issueDetailResponse.value!.data!.yoursubdepartment!.subDepartmentId
          .toString();
      issuesController.selectedGroupNameVal.value = issuesController
          .issueDetailResponse.value!.data!.yoursubdepartment!.name
          .toString();
    }
    print('yousubdepartment-------------------- ${yourSubDepartmentId.value}');
    print('subDepartmentId-------------------- ${subDepartmentId.value}');

    issuesController.departmentListResponse.value =
        DeparmentListResponse.fromJson({
      "status": 200,
      "responseCode": 1,
      "success": true,
      "message": "Data successfully",
      "data": []
    });

    if (issuesController.issueDetailResponse.value!.data!.issue_type ==
        IssueRadioOptionType.TO_STORE.name) {
      issuesController.selectedRadio.value = IssueRadioOption.to_store.name;
    } else {
      await issuesController.getDepartmentList();
      issuesController.departmentListResponse.value!.data!.data!
          .forEach((dement_main) {
        if (dement_main.departmentId ==
            issuesController
                .issueDetailResponse.value!.data!.department!.departmentId) {
          departmentData.value = dement_main;
          setState(() {});
        }
      });
      issuesController.selectedRadio.value = IssueRadioOption.head_office.name;
      sourceStoreId.value = Globals.storeId.toString();
    }
    await issuesController.getStoreList();
    print(
        "ASdasdasdasdasdasdasd ${issuesController.issueDetailResponse.value!.data!.issue_type}");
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
    departmentDataList.forEach((depart_main) {
      if (depart_main.departmentId ==
          issuesController
              .issueDetailResponse.value!.data!.yourdepartment!.departmentId!) {
        selectedSourceDestinationDepartment = depart_main;
      }
    });

    print(
        'sub============= ${issuesController.issueDetailResponse.value!.data!.yoursubdepartment}');
    // getStoreData();
    if (issuesController.issueDetailResponse.value!.data!.issue_type !=
        IssueRadioOptionType.HEAD_OFFICE.name) {
      issuesController.getStoreListEdit(() {
        issuesController.storeListResponse.value!.data!.forEach((depart_main) {
          if (issuesController.issueDetailResponse.value!.data!.store != null) {
            if (depart_main.id ==
                issuesController.issueDetailResponse.value!.data!.store!.id) {
              storeData.value = depart_main;
              issuesController.departmentListResponse.value =
                  DeparmentListResponse(
                status: 200,
                responseCode: 1,
                success: true,
                message: "Data loaded",
                data: DepartmentDataWrapper(
                  data: depart_main.department,
                  meta: null,
                ),
                err: null,
              );
              storeUserList.value = depart_main.storeUser!;
              depart_main.storeUser!.forEach((usermain) {
                if (issuesController
                        .issueDetailResponse.value!.data!.assignToUserId ==
                    usermain.userId) {
                  selectedstoreUserList = usermain;
                }
              });

              depart_main.department!.forEach((dement_main) {
                if (dement_main.departmentId ==
                    issuesController.issueDetailResponse.value!.data!
                        .department!.departmentId) {
                  departmentData.value = dement_main;
                  setState(() {});
                }
              });
              setState(() {});
            }
          }
        });
      });
    }
    setState(() {});
  }

  bool isSubYourDepartment = false;
  bool isSubDepartment = false;
  bool isSubHeadDepartment = false;

  @override
  void initState() {
    dataCheckAndSet();
    super.initState();
  }

  // getStoreData() async {
  //   await issuesController.getStoreList();
  //   await issuesController.getDepartmentList();
  //   for (int i = 0;
  //       i < issuesController.storeListResponse.value!.data!.length;
  //       i++) {
  //     if (issuesController.issueDetailResponse.value!.data!.store!.id ==
  //         issuesController.storeListResponse.value!.data![i].id) {
  //       storeId.value = issuesController
  //           .issueDetailResponse.value!.data!.store!.id
  //           .toString();
  //
  //       storeUserList.value =
  //           issuesController.storeListResponse.value!.data![i]!.storeUser!;
  //       storeData.value = issuesController.storeListResponse.value!.data![i]!;
  //
  //       if (storeUserList.isNotEmpty) {
  //         userId.value = storeUserList[0].userId.toString();
  //       }
  //     }
  //   }
  //   for (int i = 0;
  //       i < issuesController.departmentListResponse.value!.data!.length;
  //       i++) {
  //     if (issuesController
  //             .issueDetailResponse.value!.data!.department!.departmentId ==
  //         issuesController
  //             .departmentListResponse.value!.data![i].departmentId) {
  //       departmentId.value = issuesController
  //           .issueDetailResponse.value!.data!.department!.departmentId
  //           .toString();
  //       departmentData.value =
  //           issuesController.departmentListResponse.value!.data![i];
  //     }
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          MyStrings.updateIssue,
          style: MyStyles.semiBold18,
        ),
      ),
      body: GetBuilder<IssuesController>(builder: (issuesController) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextFormFieldWithLabel(
                    controller: titleController,
                    label: "Title",
                    hintText: "Title",
                    focusNode: titleFocusNode),
                CustomTextFormFieldWithLabel(
                    controller: descriptionController,
                    label: "Description",
                    hintText: "Description",
                    maxLines: 5,
                    focusNode: descriptionFocusNode),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    MyStrings.issueImageFiles,
                    style: MyStyles.semiBold15,
                  ),
                ),
                SizedBox(
                  height: 55,
                  child: Obx(() {
                    return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: imageListIssue.value!.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              CustomImage(
                                  width: 45,
                                  imageUrl:
                                      imageListIssue.value![index].images!),
                              Positioned(
                                left: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    imageListIssue.value!.removeAt(index);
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
                    MyStrings.selectNewImagesFiles,
                    style: MyStyles.semiBold15,
                  ),
                ),
                Obx(() {
                  return Column(
                    children: [
                      SizedBox(
                          height: 65,
                          child: ListView.builder(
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
                                      width: 65,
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
                              })),
                      Column(
                        children: [
                          departmentDataList.isEmpty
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
                                        style: MyStyles.semiBold12.copyWith(
                                            color: AppColor.titleText),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    selectedSourceDestinationDepartment = value;
                                    sourceDepartmentId.value =
                                        value.departmentId.toString();
                                    issuesController.departmentDetailAPI(
                                        deptId: value.departmentId.toString(),
                                        type: "yourSub");
                                    setState(() {
                                      isSubYourDepartment = true;
                                      issuesController.selectedGroupVal =
                                          "".obs;
                                      issuesController.selectedGroupNameVal =
                                          "".obs;
                                    });
                                  },
                                  validator: (value) => Validator.validateNull(
                                      "Department", value),
                                ),
                          SizedBox(
                            height: 15,
                          ),
                          Obx(
                            () {
                              return (issuesController.issueDetailResponse
                                          .value!.data!.yoursubdepartment !=
                                      null)
                                  ? InkWell(
                                      onTap: () {
                                        subDeptBottomSheet(context,
                                            dropval: 1,
                                            subDeptList: issuesController
                                                .yourSubDeptBottomList);
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          border: Border.all(
                                              color: Theme.of(context)
                                                  .hintColor
                                                  .withOpacity(0.5)),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: Get.width * 0.78,
                                              decoration: BoxDecoration(
                                                color: Colors.transparent,
                                                border: Border.all(
                                                    color: AppColor.titleText
                                                        .withOpacity(0.01)),
                                                borderRadius:
                                                    BorderRadius.circular(15),
                                              ),
                                              child: SizedBox(
                                                // height: Get.height * 0.07,
                                                child: Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 5,
                                                      vertical: 0),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            15),
                                                  ),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
                                                  child: TextFormField(
                                                    validator: (value) =>
                                                        Validator.validateNull(
                                                            "Status Sub Department",
                                                            value),
                                                    readOnly: true,
                                                    style: MyStyles.medium14
                                                        .copyWith(),
                                                    controller: TextEditingController(
                                                        text: issuesController
                                                            .selectedGroupNameVal
                                                            .value),
                                                    decoration: InputDecoration(
                                                        contentPadding:
                                                            EdgeInsets.fromLTRB(
                                                                0.0,
                                                                5.0,
                                                                0.0,
                                                                10.0),
                                                        hintText:
                                                            'Select SubDepartment',
                                                        hintStyle: MyStyles
                                                            .medium16
                                                            .copyWith(
                                                                color: AppColor
                                                                    .subText,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400),
                                                        border:
                                                            InputBorder.none),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Container(
                                              margin:
                                                  EdgeInsets.only(right: 10),
                                              // width: Get.width * 0.1,
                                              child: Icon(
                                                Icons
                                                    .keyboard_arrow_down_outlined,
                                                size: 22,
                                                color: Theme.of(context)
                                                    .hintColor
                                                    .withOpacity(0.5),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    )
                                  : SizedBox();
                            },
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          CustomRadioButton(
                            selectedValue: issuesController.selectedRadio.value,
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
                                departmentData.value = null;
                                issuesController.getDepartmentList();
                              }
                              issuesController.selectedSubId = "".obs;
                              issuesController.selectedSubIdName = "".obs;
                              issuesController.selectedSubHeadId = "".obs;
                              issuesController.selectedSubHeadIdName = "".obs;
                              setState(() {});
                              // storeData = Rxn();
                            },
                          ),
                          if (IssueRadioOption.to_store.name ==
                                  issuesController.selectedRadio.value
                                      .toString() &&
                              issuesController.selectedRadio.value != "")
                            Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                issuesController.storeListResponse.value == null
                                    ? SizedBox()
                                    : CustomDropDown(
                                        hintText: "Select Destination Store",
                                        label: "Select Destination Store",
                                        value: storeData.value,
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
                                                      color:
                                                          AppColor.titleText),
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (value) {
                                          storeId.value = value.id.toString();
                                          departmentData.value = null;
                                          selectedstoreUserList = null;
                                          storeUserList.value = [];
                                          setState(() {});
                                          issuesController
                                              .departmentListResponse
                                              .value = DeparmentListResponse(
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
                                                "Store", value),
                                      ),
                                issuesController.departmentListResponse.value ==
                                        null
                                    ? const SizedBox()
                                    : CustomDropDown(
                                        hintText:
                                            "Select Destination Department",
                                        label: "Select Destination Department",
                                        value: departmentData.value,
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
                                                      color:
                                                          AppColor.titleText),
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (value) {
                                          selectedDestinationDepartment = value;
                                          departmentData.value = value;
                                          departmentId.value =
                                              value.departmentId.toString();

                                          selectedstoreUserList = null;
                                          setState(() {});

                                          issuesController.departmentDetailAPI(
                                              deptId: departmentId.value,
                                              type: "sub",
                                              isHead: IssueRadioOption
                                                              .to_store.name ==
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
                                          print('zaranmabbbbbbbbbbbbbb');
                                          print(issuesController
                                              .isHasSubDepartmentList.value);
                                          print(issuesController
                                              .subDeptBottomList.isNotEmpty);

                                          setState(() {});
                                          issuesController.selectedSubId =
                                              "".obs;
                                          issuesController.selectedSubIdName =
                                              "".obs;
                                          issuesController.selectedSubHeadId =
                                              "".obs;
                                          issuesController
                                              .selectedSubHeadIdName = "".obs;
                                          if (storeData.value != null) {
                                            storeUserList.value = storeData
                                                .value!.storeUser!
                                                .where((user) =>
                                                    user.departments!.contains(
                                                        value.departmentId))
                                                .toList();
                                          }
                                        },
                                        validator: (value) =>
                                            Validator.validateNull(
                                                "Select Destination Department",
                                                value),
                                      ),
                                SizedBox(
                                  height: 15,
                                ),
                                Obx(
                                  () {
                                    return (issuesController
                                                    .isHasSubDepartmentList
                                                    .value ==
                                                true /* &&
                          isSubDepartment == true*/
                                            &&
                                            issuesController
                                                .subDeptBottomList.isNotEmpty)
                                        ? InkWell(
                                            onTap: () {
                                              subDeptBottomSheet(context,
                                                  dropval: 2,
                                                  subDeptList: issuesController
                                                      .subDeptBottomList);
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.transparent,
                                                border: Border.all(
                                                    color: Theme.of(context)
                                                        .hintColor
                                                        .withOpacity(0.5)),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: Get.width * 0.78,
                                                    decoration: BoxDecoration(
                                                      color: Colors.transparent,
                                                      border: Border.all(
                                                          color: AppColor
                                                              .titleText
                                                              .withOpacity(
                                                                  0.01)),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                    ),
                                                    child: SizedBox(
                                                      height: Get.height * 0.07,
                                                      child: Container(
                                                        margin: const EdgeInsets
                                                            .symmetric(
                                                            horizontal: 5,
                                                            vertical: 0),
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(15),
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 10,
                                                                vertical: 5),
                                                        child: TextFormField(
                                                          validator: (value) =>
                                                              Validator
                                                                  .validateNull(
                                                                      "Status SubDepartment ",
                                                                      value),
                                                          readOnly: true,
                                                          style: MyStyles
                                                              .medium14
                                                              .copyWith(),
                                                          controller: TextEditingController(
                                                              text: issuesController
                                                                  .selectedSubIdName
                                                                  .value),
                                                          decoration: InputDecoration(
                                                              contentPadding:
                                                                  EdgeInsets
                                                                      .fromLTRB(
                                                                          0.0,
                                                                          0.0,
                                                                          0.0,
                                                                          0.0),
                                                              hintText:
                                                                  'Select SubDepartment',
                                                              hintStyle: TextStyle(
                                                                  height: 0,
                                                                  color: AppColor
                                                                      .greyLightText
                                                                      .withOpacity(
                                                                          0.8)),
                                                              border:
                                                                  InputBorder
                                                                      .none),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    margin: EdgeInsets.only(
                                                        right: 10),
                                                    // width: Get.width * 0.1,
                                                    child: Icon(
                                                      Icons
                                                          .keyboard_arrow_down_outlined,
                                                      size: 22,
                                                      color: Theme.of(context)
                                                          .hintColor
                                                          .withOpacity(0.5),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                          )
                                        : SizedBox();
                                  },
                                ),
                              ],
                            ),
                          // SizedBox(
                          //   height: 15,
                          // ),
                          (issuesController.departmentListResponse.value?.data
                                              ?.data !=
                                          null &&
                                      issuesController.departmentListResponse
                                          .value!.data!.data!.isNotEmpty) &&
                                  issuesController.selectedRadio.value ==
                                      IssueRadioOption.head_office.name
                              ? CustomDropDown(
                                  value: departmentData.value,
                                  hintText: "Select Destination Department",
                                  label: "Select Destination Department",
                                  items: issuesController
                                      .departmentListResponse.value!.data!.data!
                                      .map<DropdownMenuItem<DepartmentData>>(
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
                                    print('check zarana---------');
                                    issuesController.departmentDetailAPI(
                                        deptId: value.departmentId.toString(),
                                        type: "sub",
                                        isHead:
                                            IssueRadioOption.to_store.name ==
                                                        issuesController
                                                            .selectedRadio.value
                                                            .toString() &&
                                                    issuesController
                                                            .selectedRadio
                                                            .value !=
                                                        ""
                                                ? false
                                                : true);
                                    setState(() {});
                                  },
                                  validator: (value) => Validator.validateNull(
                                      "Department", value),
                                )
                              : Container(),
                          if ((issuesController.departmentListResponse.value
                                          ?.data?.data !=
                                      null &&
                                  issuesController.departmentListResponse.value!
                                      .data!.data!.isNotEmpty) &&
                              issuesController.selectedRadio.value ==
                                  IssueRadioOption.head_office.name)
                            SizedBox(
                              height: 15,
                            ),
                        ],
                      ),
                    ],
                  );
                }),
                Obx(
                  () {
                    return (issuesController.isHasSubHeadDepartmentList.value ==
                            true /*&&
                          isSubHeadDepartment == true*/
                        )
                        ? InkWell(
                            onTap: () {
                              subDeptBottomSheet(context,
                                  dropval: 3,
                                  subDeptList:
                                      issuesController.subDeptBottomList);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                border: Border.all(
                                    color: Theme.of(context)
                                        .hintColor
                                        .withOpacity(0.5)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: Get.width * 0.78,
                                    decoration: BoxDecoration(
                                      color: Colors.transparent,
                                      border: Border.all(
                                          color: AppColor.titleText
                                              .withOpacity(0.01)),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: SizedBox(
                                      // height: Get.height * 0.056,
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 0),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        child: TextFormField(
                                          validator: (value) =>
                                              Validator.validateNull(
                                                  "Status SubDepartment",
                                                  value),
                                          readOnly: true,
                                          style: MyStyles.medium14.copyWith(),
                                          controller: TextEditingController(
                                              text: issuesController
                                                  .selectedSubHeadIdName.value),
                                          decoration: InputDecoration(
                                              contentPadding:
                                                  EdgeInsets.fromLTRB(
                                                      0.0, 7.0, 0.0, 0.0),
                                              hintText:
                                                  'Select SubDepartment 2',
                                              hintStyle: TextStyle(
                                                  height: 0,
                                                  color: AppColor.greyLightText
                                                      .withOpacity(0.8)),
                                              border: InputBorder.none),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    margin: EdgeInsets.only(right: 10),
                                    // width: Get.width * 0.1,
                                    child: Icon(
                                      Icons.keyboard_arrow_down_outlined,
                                      size: 22,
                                      color: Theme.of(context)
                                          .hintColor
                                          .withOpacity(0.5),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          )
                        : SizedBox();
                  },
                ),
                Obx(() {
                  if (storeUserList.isEmpty) {
                    return const SizedBox();
                  }

                  return CustomDropDown(
                    hintText: "Select User",
                    label: "Select User",
                    value: selectedstoreUserList,
                    items: storeUserList
                        .map<DropdownMenuItem<StoreUser>>((StoreUser value) {
                      return DropdownMenuItem<StoreUser>(
                        value: value,
                        child: Text(
                          "${value.name} (${value.userId})",
                          style: MyStyles.semiBold12
                              .copyWith(color: AppColor.titleText),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      print('userid-------------- ');
                      selectedstoreUserList = value;
                      userId.value = value.userId.toString();
                      print(userId.value);

                      setState(() {});
                    },
                    validator: (value) =>
                        Validator.validateNull("User ID", value),
                  );
                }),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: Container(
        height: 50,
        width: double.infinity,
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 30, top: 10),
        child: CustomElevatedButton(
            text: MyStrings.update,
            loading: issuesController.isLoading.value,
            onPressed: () async {
              setState(() {});
              var commentAttach = null;
              List<dynamic> imagelist = [];
              if (issuesController.imageFileList.isNotEmpty) {
                imagelist = await issuesController.uploadImage(
                    issuesController.imageFileList, Uuid().v1());
              }
              if (imagelist.isNotEmpty) {
                commentAttach = "";
                for (int i = 0; i < imagelist.length; i++) {
                  commentAttach = "${commentAttach + imagelist[i]["fileName"]}";
                  if (imagelist.length - 1 != i) {
                    commentAttach = commentAttach + ",";
                  }
                }
              }
              if (imageListIssue.value!.isNotEmpty) {
                if (commentAttach == null) {
                  commentAttach = "";
                } else {
                  commentAttach = commentAttach + ",";
                }
                for (int i = 0; i < imageListIssue.value!.length; i++) {
                  commentAttach =
                      "${commentAttach + imageListIssue.value![i].images!.replaceAll(EndPoints.imagePreLink, "")}";
                  if (imageListIssue.value!.length - 1 != i) {
                    commentAttach = commentAttach + ",";
                  }
                }
              }

              print('issuesController.subDepartmentSelectedID.value');
              print(issuesController.subDepartmentSelectedID.value);
              if (issuesController.selectedRadio.value == "0") {
                CustomToast.instance
                    .showMsg('Please Select To Store | Head Office');
                return true;
              }

              if (issuesController.isHasYourSubDepartmentList.value == true) {
                if (issuesController.subDepartmentSelectedID.value == "") {
                  CustomToast.instance
                      .showMsg('Please Select Your Sub department');
                  return true;
                }
              }
              if (issuesController.isHasSubDepartmentList.value == true) {
                if (issuesController.subYourDepartmentSelectedID.value == "") {
                  CustomToast.instance.showMsg('Please Select Sub department');
                  return true;
                }
              }
              // if (loginScreenController
              //     .loginFormKey.currentState!
              //     .validate()) {
              //   await loginScreenController
              //       .login(onSuccess);
              // }

              await issuesController.updateIssue(
                  issueId,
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
                  subDepartmentId:
                      issuesController.subDepartmentSelectedID.value,
                  yourSubDepartmentId:
                      issuesController.subYourDepartmentSelectedID.value);
              setState(() {});
            }),
      ),
    );
  }
}
