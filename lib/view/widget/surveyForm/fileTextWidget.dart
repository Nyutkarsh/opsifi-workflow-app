import 'dart:io';

import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/custom_image_view.dart';
import 'package:bkd_flutter/view/widget/pickImageWidget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class SurveyFileTextWidget extends StatefulWidget {
  const SurveyFileTextWidget(
      {super.key,
      required this.imglabel,
      required this.onChangedImg,
      required this.onChanged,
      required this.label,
      required this.hintText,
      this.maxLines = 1,
      this.isRequired = false});

  final void Function(List<File> images) onChangedImg;
  final String imglabel;
  final Function(String)? onChanged;
  final String label;
  final String hintText;
  final bool? isRequired;
  final int maxLines;

  @override
  State<SurveyFileTextWidget> createState() => _SurveyFileTextWidgetState();
}

class _SurveyFileTextWidgetState extends State<SurveyFileTextWidget> {
  List<File> imageFileList = [];

  Future<void> selectImages() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      List<File> files = result.paths.map((path) => File(path!)).toList();
      if (files.isNotEmpty) {
        setState(() {
          imageFileList.addAll(files);
        });
      }

      widget.onChangedImg(imageFileList);
    } else {}
  }

  Future<void> pickCamera() async {
    final ImagePicker imagePicker = ImagePicker();
    final XFile? selectedImages =
        (await imagePicker.pickImage(source: ImageSource.camera));
    if (selectedImages != null) {
      imageFileList.add(File(selectedImages.path));
    } else {}
    setState(() {});
    widget.onChangedImg(imageFileList);
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(15),
          border: Border(
            left: BorderSide( //                   <--- right side
              color:AppColor.appPrimary,
              width: 3.0,
            ),
          ),
          boxShadow: [
            BoxShadow(
                color: AppColor.grey.withOpacity(0.3), blurRadius: 10)
          ]),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          (widget.label.isNotEmpty)
              ? Row(
                  children: [
                    Container(
                      width: Get.width * 0.75,
                      child: Text(
                        widget.label,
                        style: MyStyles.semiBold16.copyWith(height: 1.5),
                      ),
                    ),
                    if (widget.isRequired == true)
                      const Text(
                        '* ',
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 15,
                            fontWeight: FontWeight.w600),
                      ),
                  ],
                )
              : const SizedBox(),
          SizedBox(height: 10,),
          TextFormField(
            onChanged: widget.onChanged,
            textInputAction: TextInputAction.next,
            style: MyStyles.medium16,
            maxLines: widget.maxLines,
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: MyStyles.medium16.copyWith(color: AppColor.subText),
              isDense: true,
              filled: false,
              focusColor: AppColor.appPrimary,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      BorderSide(width: 0.95, color: AppColor.titleText)),
              enabled: true,
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(width: 0.95, color: AppColor.appPrimary),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderSide: BorderSide(width: 0.95, color: AppColor.appPrimary),
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            onTapOutside: (event) {
              FocusManager.instance.primaryFocus?.unfocus();
            },
            keyboardType: TextInputType.text,
            onEditingComplete: () {
              FocusScope.of(context).unfocus();
            },
          ),
          SizedBox(
            height: 10,
          ),
          SizedBox(
            height: 60,
            child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: imageFileList.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return pickImageWidget(
                      onTapCamera: () async {
                        Navigator.of(context).pop();

                        await pickCamera();
                      },
                      onTapeFile: () async {
                        Navigator.of(context).pop();

                        await selectImages();
                      },
                    );
                  }
                  return Stack(
                    children: [
                      CustomImage(
                        width: 90,
                        imageUrl: imageFileList[index - 1].path,
                        isFileType: true,
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              imageFileList.removeAt(index - 1);
                            });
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
                }),
          ),
        ],
      ),
    );
  }
}
