import 'dart:io';
import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_text_form_field_with_label.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';

class CustomComment extends StatelessWidget {
  const CustomComment({
    required this.imageFileList,
    required this.pickImageTap,
    required this.removeImageTap,
    required this.addCommentTap,
    super.key,
    this.descriptionController,
    this.loadding = false,
  });

  final descriptionController;
  final imageFileList;
  final bool? loadding;
  final Function() pickImageTap;
  final Function(int) removeImageTap;
  final Function() addCommentTap;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskDetailController>(builder: (taskDetailController) {
      return PopScope(
        onPopInvoked: (pop) async {
          taskDetailController.emptyImageList();
        },
        child: Container(
          width: double.infinity,
          height: 500,
          padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
          margin: EdgeInsets.only(top: 50),
          decoration: BoxDecoration(
              color: AppColor.white,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16), topRight: Radius.circular(16))),
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: InkWell(
                    onTap: () {
                      Get.back();
                    },
                    child: Container(
                        width: 45,
                        alignment: Alignment.topRight,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: AppColor.appPrimary),
                        child: Center(
                            child: Icon(
                          Icons.close,
                          color: AppColor.white,
                        ))),
                  ),
                ),
                CustomTextFormFieldWithLabel(
                  controller: descriptionController,
                  hintText: "Description",
                  label: "Description",
                  maxLines: 5,
                  focusNode: FocusNode(),
                ),
                const SizedBox(
                  height: 15,
                ),
                GestureDetector(
                    onTap: pickImageTap,
                    child: Container(
                      width: double.infinity,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColor.grey.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Text(
                        MyStrings.addImageFiles,
                        style: MyStyles.semiBold16,
                      ),
                    )),
                const SizedBox(
                  height: 10,
                ),
                SizedBox(
                  height: 130,
                  child: Obx(() {
                    return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: imageFileList.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              (imageFileList[index].path.split(".").last ==
                                          ImageType.png.name.toString() ||
                                      imageFileList[index]
                                              .path
                                              .split(".")
                                              .last ==
                                          ImageType.jpg.name.toString() ||
                                      imageFileList[index]
                                              .path
                                              .split(".")
                                              .last ==
                                          ImageType.jpeg.name.toString())
                                  ? Container(
                                      width: 100,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(18),
                                        image: DecorationImage(
                                          image: FileImage(
                                            File(imageFileList[index].path),
                                          ),
                                        ),
                                      ),
                                    )
                                  : InkWell(
                                      onTap: () {
                                        OpenFilex.open(
                                            imageFileList[index].path);
                                      },
                                      child: Container(
                                        width: 100,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 8),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(18)),
                                        child: Image.asset(
                                          imageFileList[index].path.split(".").last.toLowerCase() ==
                                                  ImageType.pptx.name.toString()
                                              ? MyImages.pptIcon
                                              : imageFileList[index]
                                                          .path
                                                          .split(".")
                                                          .last
                                                          .toLowerCase() ==
                                                      ImageType.pdf.name
                                                          .toString()
                                                  ? MyImages.pdfIcon
                                                  : (imageFileList[index]
                                                                  .path
                                                                  .split(".")
                                                                  .last
                                                                  .toLowerCase() ==
                                                              ImageType.doc.name
                                                                  .toString() ||
                                                          imageFileList[index]
                                                                  .path
                                                                  .split(".")
                                                                  .last
                                                                  .toLowerCase() ==
                                                              'docx' ||
                                                          imageFileList[index]
                                                                  .path
                                                                  .split(".")
                                                                  .last
                                                                  .toLowerCase() ==
                                                              'doc' ||
                                                          imageFileList[index]
                                                                  .path
                                                                  .split(".")
                                                                  .last
                                                                  .toLowerCase() ==
                                                              ImageType.txt.name
                                                                  .toString())
                                                      ? MyImages.wordIcon
                                                      : (imageFileList[index].path.split(".").last.toLowerCase() == 'xls' ||
                                                              imageFileList[index].path.split(".").last.toLowerCase() ==
                                                                  'xlsx')
                                                          ? MyImages.xlsIcon
                                                          : (imageFileList[index].path.split(".").last.toLowerCase() == 'mp4' ||
                                                                  imageFileList[index].path.split(".").last.toLowerCase() == 'avi' ||
                                                                  imageFileList[index].path.split(".").last.toLowerCase() == 'mov' ||
                                                                  imageFileList[index].path.split(".").last.toLowerCase() == 'mkv' ||
                                                                  imageFileList[index].path.split(".").last.toLowerCase() == 'wmv' ||
                                                                  imageFileList[index].path.split(".").last.toLowerCase() == 'flv' ||
                                                                  imageFileList[index].path.split(".").last.toLowerCase() == 'webm')
                                                              ? MyImages.videoIcon
                                                              : MyImages.imageIcon,
                                          width: 45,
                                        ),
                                      ),
                                    ),
                              Positioned(
                                left: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    removeImageTap(index).call();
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
                // const Spacer(),
                // Upload Progress Indicator
                Obx(() {
                  if (taskDetailController.isUploadingFiles.value) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColor.appPrimary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColor.appPrimary.withOpacity(0.3),
                            width: 1),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColor.appPrimary),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      taskDetailController
                                          .uploadStatusMessage.value,
                                      style: MyStyles.medium14.copyWith(
                                        color: AppColor.titleText,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${taskDetailController.uploadingFileIndex.value} of ${taskDetailController.totalFilesToUpload.value} files',
                                      style: MyStyles.medium12.copyWith(
                                        color:
                                            AppColor.titleText.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: taskDetailController
                                          .totalFilesToUpload.value >
                                      0
                                  ? taskDetailController
                                          .uploadingFileIndex.value /
                                      taskDetailController
                                          .totalFilesToUpload.value
                                  : 0,
                              backgroundColor:
                                  AppColor.appPrimary.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColor.appPrimary),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: CustomElevatedButton(
                    loading: loadding!,
                    text: MyStrings.add,
                    onPressed: addCommentTap,
                  ),
                ),
                const SizedBox(height: 30), // Add spacing below button
              ],
            ),
          ),
        ),
      );
    });
  }
}
