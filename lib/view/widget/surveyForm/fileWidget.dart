import 'dart:io';

import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/custom_image_view.dart';
import 'package:bkd_flutter/view/widget/pickImageWidget.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class SurveyFileWidget extends StatefulWidget {
  const SurveyFileWidget(
      {super.key,
      required this.label,
      required this.onChanged,
      this.isRequired = false});

  final void Function(List<File> images) onChanged;
  final String label;
  final bool? isRequired;

  @override
  State<SurveyFileWidget> createState() => _SurveyFileWidgetState();
}

class _SurveyFileWidgetState extends State<SurveyFileWidget> {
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
      widget.onChanged(imageFileList);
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
    widget.onChanged(imageFileList);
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
                    Text(
                      widget.label,
                      style: MyStyles.semiBold14.copyWith(height: 1.5),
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
                        width: 60,height: 30,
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
