import 'package:opsifi_flutter/controller/main/issues/issues_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_comment_issue_widget.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_image_view.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:opsifi_flutter/view/widget/expandable_text.dart';
import 'package:opsifi_flutter/view/widget/showImageFileBottomSheetWidget.dart';
import 'package:opsifi_flutter/view/widget/toolTipImageWidget.dart';
import 'package:opsifi_flutter/view/widget/showImagedialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class IssueDetailScreen extends StatefulWidget {
  const IssueDetailScreen({super.key});

  @override
  State<IssueDetailScreen> createState() => _IssueDetailScreenState();
}

class _IssueDetailScreenState extends State<IssueDetailScreen> {
  IssuesController issuesController = Get.isRegistered<IssuesController>()
      ? Get.find<IssuesController>()
      : Get.put(IssuesController());

  dynamic issueId = Get.arguments;

  @override
  void initState() {
    getDetailsData();
    super.initState();
  }

  getDetailsData() async {
    await issuesController.getIssuesDetail(issueId.toString());
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) {
        issuesController.getIssuesList();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(
                    text: issuesController.issueDetailResponse.value!.data!.id
                        .toString()));
                // CustomToast.instance
                //     .showMsg(MyStrings.issueIdCopiedSuccessfully);
              },
              child: Text(
                issuesController.issueDetailResponse.value != null
                    ? "Issue ID: ${issuesController.issueDetailResponse.value!.data!.id} Detail"
                    : "Detail",
                style: MyStyles.semiBold16,
              )),
          actions: [
            Obx(() {
              if (issuesController.issueDetailResponse.value == null) {
                return const SizedBox();
              }
              return (Globals.userId ==
                          issuesController
                              .issueDetailResponse.value!.data!.assignByUserId
                              .toString() &&
                      issuesController
                              .issueDetailResponse.value!.data!.status !=
                          IssueStatus.RESOLVED.name)
                  ? GestureDetector(
                      onTap: () {
                        Get.toNamed(AppRoutes.updateIssueScreen,
                            arguments: issueId);
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 20),
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment(0.707, -0.707),
                            end: Alignment(-0.707, 0.707),
                            colors: [
                              Color(0xFFD946EF),
                              Color(0xFFEC4899),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD946EF).withOpacity(0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Edit",
                              style: MyStyles.semiBold14
                                  .copyWith(color: Colors.white),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.edit,
                              size: 16,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox();
            })
          ],
        ),
        body: Obx(() {
          if (issuesController.issueDetailResponse.value == null) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColor.appPrimary,
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // FIXED DETAILS SECTION (NOT SCROLLABLE)
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                            DateFormat('dd MMM, yyyy').format(issuesController
                                .issueDetailResponse.value!.data!.createdAt!),
                            style: MyStyles.semiBold14
                                .copyWith(color: AppColor.greyText)),
                        Text(
                          issuesController.issueDetailResponse.value!.data!
                                      .status ==
                                  "APPROVED"
                              ? "Raised"
                              : issuesController
                                  .issueDetailResponse.value!.data!.status
                                  .toString(),
                          style: MyStyles.semiBold14
                              .copyWith(color: AppColor.blueLight, height: 1.5),
                        )
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              MyStrings.issueRaisedBy,
                              style: MyStyles.semiBold14.copyWith(
                                  color: AppColor.appPrimary, height: 1.5),
                            ),
                            Text(
                              issuesController.issueDetailResponse.value!.data!
                                  .assignByUser!.name!,
                              style: MyStyles.semiBold14.copyWith(
                                  color: AppColor.titleText, height: 1.5),
                            ),
                            if (issuesController.issueDetailResponse.value!
                                    .data!.yourstore !=
                                null)
                              Text(
                                "(${issuesController.issueDetailResponse.value!.data!.yourstore?.storeName!})",
                                style: MyStyles.semiBold12.copyWith(
                                    color: AppColor.blueLight, height: 1.5),
                              ),
                            if (issuesController.issueDetailResponse.value!
                                    .data!.yourdepartment !=
                                null)
                              Text(
                                "(${issuesController.issueDetailResponse.value!.data!.yourdepartment?.name})",
                                style: MyStyles.semiBold12.copyWith(
                                    color: AppColor.blueLight, height: 1.5),
                              )
                          ],
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              MyStrings.issueAssignedBy,
                              style: MyStyles.semiBold14.copyWith(
                                  color: AppColor.appPrimary, height: 1.5),
                            ),
                            Text(
                              issuesController.issueDetailResponse.value!.data!
                                          .assignToUser ==
                                      null
                                  ? ""
                                  : issuesController.issueDetailResponse.value!
                                      .data!.assignToUser!.name!,
                              style: MyStyles.semiBold14.copyWith(
                                  color: AppColor.titleText, height: 1.5),
                            ),
                            Text(
                              issuesController.issueDetailResponse.value!.data!
                                          .issue_type ==
                                      "HEAD_OFFICE"
                                  ? "(Head Office)"
                                  : issuesController.issueDetailResponse.value!
                                              .data!.store ==
                                          null
                                      ? ""
                                      : "(${issuesController.issueDetailResponse.value!.data!.store?.storeName!})",
                              style: MyStyles.semiBold12.copyWith(
                                  color: AppColor.blueLight, height: 1.5),
                            ),
                            if (issuesController.issueDetailResponse.value!
                                    .data!.department !=
                                null)
                              Text(
                                "(${issuesController.issueDetailResponse.value!.data!.department?.name})",
                                style: MyStyles.semiBold12.copyWith(
                                    color: AppColor.blueLight, height: 1.5),
                              )
                          ],
                        )
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            issuesController
                                .issueDetailResponse.value!.data!.title
                                .toString(),
                            style: MyStyles.semiBold18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    ExpandableText(
                        issuesController
                                .issueDetailResponse.value!.data!.description
                                .toString() ??
                            "",
                        trimLines: 8),
                    const SizedBox(
                      height: 14,
                    ),
                    if (issuesController.issueDetailResponse.value!.data!
                        .issueImages!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Attachments',
                          style: MyStyles.semiBold12.copyWith(
                            color: AppColor.greyText,
                          ),
                        ),
                      ),
                    SizedBox(
                      height: 70,
                      child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: issuesController.issueDetailResponse.value!
                              .data!.issueImages!.length,
                          itemBuilder: (context, index) {
                            if (issuesController.issueDetailResponse.value!
                                    .data!.issueImages![index].images! ==
                                null) {
                              return Container();
                            }
                            return CustomImage(
                              width: 45,
                              imageUrl: issuesController.issueDetailResponse
                                  .value!.data!.issueImages![index].images!,
                            );
                          }),
                    ),
                  ],
                ),
              ),
              // SCROLLABLE COMMENTS SECTION
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      alignment: Alignment.topLeft,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.only(bottom: 8, top: 5),
                      child: Text(
                        MyStrings.comments,
                        style: MyStyles.semiBold16
                            .copyWith(color: AppColor.titleText, height: 1.3),
                      ),
                    ),
                    Divider(
                      color: Colors.black.withOpacity(0.15),
                      height: 1,
                      thickness: 1,
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: issuesController
                            .issueDetailResponse.value!.data!.comment!.length,
                        itemBuilder: (context, i) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            margin: const EdgeInsets.only(
                              bottom: 1,
                            ),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Colors.grey.withOpacity(0.1),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor:
                                          AppColor.appPrimary.withOpacity(0.1),
                                      child: Text(
                                        (issuesController
                                                .issueDetailResponse
                                                .value!
                                                .data!
                                                .comment![i]
                                                .user
                                                ?.name?[0]
                                                .toUpperCase() ??
                                            "U"),
                                        style: MyStyles.semiBold14.copyWith(
                                            color: AppColor.appPrimary),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  issuesController
                                                          .issueDetailResponse
                                                          .value!
                                                          .data!
                                                          .comment![i]
                                                          .user
                                                          ?.name!
                                                          .capitalize ??
                                                      "",
                                                  style: MyStyles.semiBold14
                                                      .copyWith(
                                                          color: AppColor
                                                              .titleText),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                "•",
                                                style: MyStyles.medium12
                                                    .copyWith(
                                                        color: AppColor
                                                            .greyLightText),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                DateFormat(
                                                        'dd MMM, yyyy hh:mm a')
                                                    .format(issuesController
                                                        .issueDetailResponse
                                                        .value!
                                                        .data!
                                                        .comment![i]
                                                        .dateTime!),
                                                style: MyStyles.medium12
                                                    .copyWith(
                                                        color: AppColor
                                                            .greyLightText),
                                              ),
                                            ],
                                          ),
                                          if (issuesController
                                                      .issueDetailResponse
                                                      .value!
                                                      .data!
                                                      .comment![i]
                                                      .user
                                                      ?.role !=
                                                  null &&
                                              issuesController
                                                  .issueDetailResponse
                                                  .value!
                                                  .data!
                                                  .comment![i]
                                                  .user!
                                                  .role!
                                                  .isNotEmpty)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 2),
                                              child: Text(
                                                issuesController
                                                        .issueDetailResponse
                                                        .value!
                                                        .data!
                                                        .comment![i]
                                                        .user
                                                        ?.role ??
                                                    "",
                                                style: MyStyles.medium10
                                                    .copyWith(
                                                        color: AppColor
                                                            .appPrimary),
                                              ),
                                            ),
                                          if (issuesController
                                              .issueDetailResponse
                                              .value!
                                              .data!
                                              .comment![i]
                                              .commentDescription!
                                              .isNotEmpty)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 6),
                                              child: Text(
                                                issuesController
                                                        .issueDetailResponse
                                                        .value!
                                                        .data!
                                                        .comment![i]
                                                        .commentDescription!
                                                        .capitalize ??
                                                    "",
                                                style: MyStyles.medium14
                                                    .copyWith(
                                                        color:
                                                            AppColor.titleText),
                                              ),
                                            ),
                                          if (issuesController
                                              .issueDetailResponse
                                              .value!
                                              .data!
                                              .comment![i]
                                              .commentAttachment!
                                              .isNotEmpty) ...[
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 8),
                                              child: Text(
                                                'Attachments',
                                                style: MyStyles.semiBold12
                                                    .copyWith(
                                                  color: AppColor.greyText,
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(top: 6),
                                              child: Wrap(
                                                spacing: 4,
                                                runSpacing: 4,
                                                children: [
                                                  for (int index = 0;
                                                      index <
                                                          issuesController
                                                              .issueDetailResponse
                                                              .value!
                                                              .data!
                                                              .comment![i]
                                                              .commentAttachment!
                                                              .length;
                                                      index++)
                                                    if (issuesController
                                                            .issueDetailResponse
                                                            .value!
                                                            .data!
                                                            .comment![i]
                                                            .commentAttachment![
                                                                index]
                                                            .commentAttachment !=
                                                        null)
                                                      (issuesController
                                                                      .issueDetailResponse
                                                                      .value!
                                                                      .data!
                                                                      .comment![
                                                                          i]
                                                                      .commentAttachment![
                                                                          index]
                                                                      .commentAttachment!
                                                                      .split(
                                                                          ".")
                                                                      .last
                                                                      .toLowerCase() ==
                                                                  'png' ||
                                                              issuesController
                                                                      .issueDetailResponse
                                                                      .value!
                                                                      .data!
                                                                      .comment![
                                                                          i]
                                                                      .commentAttachment![
                                                                          index]
                                                                      .commentAttachment!
                                                                      .split(
                                                                          ".")
                                                                      .last
                                                                      .toLowerCase() ==
                                                                  'jpg' ||
                                                              issuesController
                                                                      .issueDetailResponse
                                                                      .value!
                                                                      .data!
                                                                      .comment![
                                                                          i]
                                                                      .commentAttachment![
                                                                          index]
                                                                      .commentAttachment!
                                                                      .split(
                                                                          ".")
                                                                      .last
                                                                      .toLowerCase() ==
                                                                  'jpeg')
                                                          ? TooltipWidget(
                                                              width: 45,
                                                              imgUrl: issuesController
                                                                  .issueDetailResponse
                                                                  .value!
                                                                  .data!
                                                                  .comment![i]
                                                                  .commentAttachment![
                                                                      index]
                                                                  .commentAttachment!,
                                                              isImg: true,
                                                              onClick: () {
                                                                showZoomImgDialogWidget(
                                                                  context,
                                                                  issuesController
                                                                      .issueDetailResponse
                                                                      .value!
                                                                      .data!
                                                                      .comment![
                                                                          i]
                                                                      .commentAttachment![
                                                                          index]
                                                                      .commentAttachment!,
                                                                );
                                                              },
                                                            )
                                                          : TooltipWidget(
                                                              width: 45,
                                                              imgUrl: issuesController
                                                                  .issueDetailResponse
                                                                  .value!
                                                                  .data!
                                                                  .comment![i]
                                                                  .commentAttachment![
                                                                      index]
                                                                  .commentAttachment!,
                                                              isImg: false,
                                                              onClick:
                                                                  () async {
                                                                final Uri url = Uri.parse(issuesController
                                                                    .issueDetailResponse
                                                                    .value!
                                                                    .data!
                                                                    .comment![i]
                                                                    .commentAttachment![
                                                                        index]
                                                                    .commentAttachment!);
                                                                try {
                                                                  await launchUrl(
                                                                      url,
                                                                      mode: LaunchMode
                                                                          .externalApplication);
                                                                } catch (e) {
                                                                  print(
                                                                      'Could not launch URL: ${url.toString()}, Error: $e');
                                                                  CustomToast
                                                                      .instance
                                                                      .showMsg(
                                                                          'Could not open file');
                                                                }
                                                              },
                                                            ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
        bottomNavigationBar: null,
        floatingActionButton: (issuesController.issueDetailResponse.value !=
                null)
            ? Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Add Comment FAB
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          TextEditingController commentControlelr =
                              TextEditingController();
                          TextEditingController descriptionController =
                              TextEditingController();
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            isDismissible: true,
                            builder: (contetx) {
                              return Padding(
                                padding: EdgeInsets.only(
                                    bottom: MediaQuery.of(context)
                                            .viewInsets
                                            .bottom +
                                        30),
                                child: GetBuilder<IssuesController>(
                                    builder: (issueController) {
                                  return CustomCommentIssue(
                                      loadding: issueController.isLoading.value,
                                      descriptionController:
                                          descriptionController,
                                      imageFileList:
                                          issueController.imageFileList,
                                      pickImageTap: () async {
                                        showBottomSheetImageFile(context, '',
                                            onTapCamera: () async {
                                          Navigator.of(context).pop();
                                          await issuesController.pickCamera();
                                        }, onTapeFile: () async {
                                          Navigator.of(context).pop();
                                          await issuesController.selectImages();
                                        });
                                      },
                                      removeImageTap: (index) {
                                        issueController.imageFileList
                                            .removeAt(index);
                                      },
                                      addCommentTap: () async {
                                        if (descriptionController
                                                .text.isEmpty &&
                                            issueController
                                                .imageFileList.isEmpty) {
                                          setState(() {});
                                          CustomToast.instance.showMsg(MyStrings
                                              .pleaseAddAndDescription);
                                        } else {
                                          await issueController.commentCreate(
                                              issueController
                                                  .imageFileList.value,
                                              descriptionController.text,
                                              issueId);
                                        }
                                      });
                                }),
                              );
                            },
                          );
                        },
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment(0.707, -0.707),
                              end: Alignment(-0.707, 0.707),
                              colors: [
                                Color(0xFFD946EF),
                                Color(0xFFEC4899),
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFFD946EF).withOpacity(0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.comment_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Resolve Issue FAB (only show if user can resolve)
                    if (Globals.userId ==
                            issuesController
                                .issueDetailResponse.value!.data!.assignByUserId
                                .toString() &&
                        issuesController
                                .issueDetailResponse.value!.data!.status !=
                            IssueStatus.RESOLVED.name)
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return Dialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              begin: Alignment(0.707, -0.707),
                                              end: Alignment(-0.707, 0.707),
                                              colors: [
                                                Color(0xFFD946EF),
                                                Color(0xFFEC4899),
                                              ],
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check_circle_outline,
                                            color: Colors.white,
                                            size: 48,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Are you sure you want to mark this issue as resolved?',
                                          style: MyStyles.normal16.copyWith(
                                            color: AppColor.greyLightText,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 24),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: () {
                                                  Get.back();
                                                },
                                                style: OutlinedButton.styleFrom(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 12),
                                                  side: BorderSide(
                                                    color: AppColor
                                                        .greyLightText
                                                        .withOpacity(0.3),
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                ),
                                                child: Text(
                                                  'No',
                                                  style: MyStyles.semiBold14
                                                      .copyWith(
                                                    color: AppColor.titleText,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  gradient:
                                                      const LinearGradient(
                                                    begin: Alignment(
                                                        0.707, -0.707),
                                                    end: Alignment(
                                                        -0.707, 0.707),
                                                    colors: [
                                                      Color(0xFFD946EF),
                                                      Color(0xFFEC4899),
                                                    ],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: ElevatedButton(
                                                  onPressed: () async {
                                                    Get.back();

                                                    // Log API call parameters
                                                    print(
                                                        '====== RESOLVE ISSUE API CALL ======');
                                                    print(
                                                        'Issue ID: ${issuesController.issueDetailResponse.value!.data!.id}');
                                                    print(
                                                        'assignByUserId: ${issuesController.issueDetailResponse.value!.data!.assignByUserId}');
                                                    print(
                                                        'assignToUserId: ${issuesController.issueDetailResponse.value!.data!.assignToUserId}');
                                                    print(
                                                        'Status: ${IssueStatus.RESOLVED.name}');
                                                    print(
                                                        '====================================');

                                                    try {
                                                      await issuesController
                                                          .issueStatusChange(
                                                        issuesController
                                                            .issueDetailResponse
                                                            .value!
                                                            .data!
                                                            .assignByUserId!,
                                                        issuesController
                                                                .issueDetailResponse
                                                                .value!
                                                                .data!
                                                                .assignToUserId ??
                                                            0,
                                                        IssueStatus
                                                            .RESOLVED.name,
                                                        issuesController
                                                            .issueDetailResponse
                                                            .value!
                                                            .data!
                                                            .id!,
                                                      );
                                                      print(
                                                          '====== RESOLVE ISSUE SUCCESS ======');
                                                    } catch (e) {
                                                      print(
                                                          '====== RESOLVE ISSUE ERROR ======');
                                                      print('Error: $e');
                                                      print(
                                                          '================================');
                                                    }
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    shadowColor:
                                                        Colors.transparent,
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 12),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'Yes',
                                                    style: MyStyles.semiBold14
                                                        .copyWith(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          borderRadius: BorderRadius.circular(28),
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment(0.707, -0.707),
                                end: Alignment(-0.707, 0.707),
                                colors: [
                                  Color(0xFFD946EF),
                                  Color(0xFFEC4899),
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFFD946EF).withOpacity(0.25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              )
            : null,
      ),
    );
  }

  IconData _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case 'png':
      case 'jpg':
      case 'jpeg':
      case 'gif':
      case 'webp':
        return Icons.image_outlined;
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'doc':
      case 'docx':
        return Icons.description_outlined;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart_outlined;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow_outlined;
      case 'zip':
      case 'rar':
      case '7z':
        return Icons.folder_zip_outlined;
      case 'txt':
        return Icons.text_snippet_outlined;
      case 'mp4':
      case 'avi':
      case 'mov':
        return Icons.video_file_outlined;
      case 'mp3':
      case 'wav':
        return Icons.audio_file_outlined;
      default:
        return Icons.attach_file_rounded;
    }
  }
}
