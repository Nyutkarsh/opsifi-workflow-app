import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/view/widget/showImageFileBottomSheetWidget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class pickImageWidget extends StatelessWidget {
  const pickImageWidget(
      {super.key, required this.onTapCamera, required this.onTapeFile});

  final Function() onTapCamera;
  final Function() onTapeFile;

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: () {
        showBottomSheetImageFile(context, '',
            onTapCamera: onTapCamera, onTapeFile: onTapeFile);
      },
      child: Container(
        width: 60,
        height: 50,
        decoration: BoxDecoration(
          color: AppColor.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: AppColor.grey.withOpacity(0.1), blurRadius: 20.0)
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.folder,
              color: AppColor.greyText,
            ),
            // Text(
            //   MyStrings.pickImageFiles,
            //   style: MyStyles.semiBold12.copyWith(color: AppColor.greyText),
            // )
          ],
        ),
      ),
    );
  }
}
