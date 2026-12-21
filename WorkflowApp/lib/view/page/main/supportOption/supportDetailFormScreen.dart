import 'package:opsifi_flutter/controller/main/support/supportController.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:opsifi_flutter/view/widget/showImageFileBottomSheetWidget.dart';
import 'package:opsifi_flutter/view/widget/supportCustomCommentWidget.dart';
import 'package:opsifi_flutter/view/widget/supportDetaileMainWidget.dart';
import 'package:opsifi_flutter/view/widget/supportDetailsReplyListWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupportDetailFormScreen extends StatefulWidget {
  const SupportDetailFormScreen({super.key});

  @override
  State<SupportDetailFormScreen> createState() =>
      _SupportDetailFormScreenState();
}

class _SupportDetailFormScreenState extends State<SupportDetailFormScreen> {
  var supportId = Get.arguments;

  SupportController supportController = Get.isRegistered<SupportController>()
      ? Get.find<SupportController>()
      : Get.put(SupportController());

  @override
  void initState() {
    getDetailsData();
    super.initState();
  }

  Future<bool> _onWillPop(BuildContext context,
      {VoidCallback? onTapYes}) async {
    return (await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(MyStrings.areYouSure),
        content:   Text(MyStrings.doYouWantToCloseTicket),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: onTapYes,
            child: const Text('Yes'),
          ),
        ],
      ),
    )) ??
        false;
  }

  getDetailsData() async {
    await supportController.getSupportDetails(supportId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) {
        supportController.getSupportList();
        setState(() {});
      },
      child: Scaffold(
        appBar: AppBar(
          // leadingWidth: 25,
          backgroundColor: AppColor.greyLightText.withOpacity(0.05),
          automaticallyImplyLeading: true,
          title: Container(
            margin: EdgeInsets.symmetric(horizontal: 0),
            child: Text(
              MyStrings.ticketDetail,
              style: MyStyles.semiBold18.copyWith(
                  height: 1.5,
                  color: AppColor.titleText,
                  fontWeight: FontWeight.w700),
            ),
          ),
          actions: [
            supportController.supportDetailModelResponse.value?.data?.status
                        .toString() ==
                    TicketStatus.CLOSED.name
                ? Container()
                : Obx(() {
                    if (supportController.supportDetailModelResponse.value ==
                        null) {
                      return const SizedBox();
                    }
                    return (supportController
                                .supportDetailModelResponse.value?.data?.user_id
                                .toString() ==
                            Globals.userId.toString())
                        ? GestureDetector(
                            onTap: () {
                              Get.toNamed(AppRoutes.updateSupportFormScreen,
                                  arguments: supportId);
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 20),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 2, horizontal: 10),
                              decoration: BoxDecoration(
                                  color: AppColor.appPrimary,
                                  borderRadius: BorderRadius.circular(18)),
                              child: Text(
                                MyStrings.editSupport,
                                style: MyStyles.semiBold14
                                    .copyWith(color: AppColor.white),
                              ),
                            ),
                          )
                        : Container();
                  })
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            getDetailsData();
          },
          child: Obx(() {
            if (supportController.supportDetailModelResponse.value == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SupportDetailMainWidget(
                    mainSupportData: supportController
                        .supportDetailModelResponse.value!.data,
                    onCloseButton: () {

                      _onWillPop(
                        context,
                        onTapYes: () {
                          Get.back();
                          supportController.supportTicketChange(supportId);
                        },
                      );                    },
                  ),
                  SupportDetailReplyListWidget(
                    mainData: supportController
                        .supportDetailModelResponse.value!.data,
                  ),
                  const SizedBox(
                    height: 60,
                  ),
                ],
              ),
            );
          }),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: Obx(() {
          return (supportController.supportDetailModelResponse.value != null)
              ? supportController.supportDetailModelResponse.value?.data?.status
                          .toString() ==
                      TicketStatus.CLOSED.name
                  ? Container()
                  : SizedBox(
                      height: 40,
                      child: CustomElevatedButton(
                          text: MyStrings.addComment,
                          isIcon: true,
                          icon: Icons.chat,
                          loading: supportController.isLoading.value,
                          onPressed: () {
                            TextEditingController descriptionController =
                                TextEditingController();
                            setState(() {});
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              isDismissible: true,
                              builder: (context) {
                                return Padding(
                                  padding: EdgeInsets.only(
                                      bottom: MediaQuery.of(context)
                                          .viewInsets
                                          .bottom),
                                  child: GetBuilder<SupportController>(
                                      builder: (supportController) {
                                    return CustomSupportCommentIssue(
                                        loadding:
                                            supportController.isLoading.value,
                                        imageFileList:
                                            supportController.imageFileList,
                                        descriptionController:
                                            descriptionController,
                                        pickImageTap: () async {
                                          FocusManager.instance.primaryFocus
                                              ?.unfocus();
                                          showBottomSheetImageFile(context, '',
                                              onTapCamera: () async {
                                            Navigator.of(context).pop();
                                            await supportController
                                                .pickCamera();
                                          }, onTapeFile: () async {
                                            Navigator.of(context).pop();
                                            await supportController
                                                .selectImages();
                                          });
                                        },
                                        removeImageTap: (index) {
                                          supportController.imageFileList
                                              .removeAt(index);
                                        },
                                        addCommentTap: () async {
                                          if (descriptionController
                                                  .text.isEmpty &&
                                              supportController
                                                  .imageFileList.isEmpty) {
                                            setState(() {});
                                            CustomToast.instance.showMsg(
                                                MyStrings
                                                    .pleaseAddAndDescription);
                                          } else {
                                            await supportController.commentCreate(
                                                supportController.imageFileList,
                                                descriptionController.text,
                                                supportController
                                                    .supportDetailModelResponse
                                                    .value!
                                                    .data!
                                                    .id!);
                                          }
                                        });
                                  }),
                                );
                              },
                            );
                            setState(() {});
                          }),
                    )
              : SizedBox();
        }),
      ),
    );
  }
}
