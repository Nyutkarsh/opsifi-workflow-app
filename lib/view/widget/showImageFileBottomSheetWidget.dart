
import 'package:flutter/material.dart';
import 'package:get/get.dart';

showBottomSheetImageFile(
    BuildContext context, String type, {
      VoidCallback? onTapeFile,VoidCallback? onTapCamera
}) {
  showModalBottomSheet(
    // isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(topRight: Radius.circular(20),topLeft: Radius.circular(20)),
    ),
    backgroundColor: Theme.of(context).colorScheme.background,
    context: context,
    builder: (BuildContext context) {

      return Container(
        height: Get.height * 0.45,
        padding: EdgeInsets.symmetric(horizontal: 0, vertical: 10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                  child: Text(
                    'Select Option',
                    textAlign: TextAlign.start,

                  ),
                ),
                IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: Icon(
                      Icons.close,
                      color: Theme.of(context).primaryColor,
                    ))
              ],
            ),
            Divider(
              thickness: 2,
              height: 1.5,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(
              height: Get.height * 0.04,
            ),
            InkWell(
              onTap:onTapCamera/* () {
                Navigator.pop(context);


              }*/,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Row(
                  children: [
                    Icon(
                      Icons.camera_rounded,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    ),
                    SizedBox(
                      width: Get.width * 0.03,
                    ),
                    Text(
                      'Click Photo From Camera',
                      textAlign: TextAlign.start,


                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: Get.height * 0.02,
            ),
            InkWell(
              onTap: onTapeFile/*()async {
                Navigator.pop(context);
                await issuesController.selectImages();
              }*/,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Row(
                  children: [
                    Icon(
                      Icons.file_copy,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    ),
                    SizedBox(
                      width: Get.width * 0.03,
                    ),
                    Text(
                      'Choose from File',
                      textAlign: TextAlign.start,

                    ),
                  ],
                ),
              ),
            ),

            SizedBox(
              height: Get.height * 0.05,
            ),
          ],
        ),
      );
    },
  );
}