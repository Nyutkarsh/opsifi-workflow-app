import 'dart:io';

import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:photo_view/photo_view.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/validator.dart';

showZoomImgDialogWidget(
  BuildContext context,
  String imgLink, {
  bool? isFileType,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) => Dialog(
      insetPadding: const EdgeInsets.all(30),
      backgroundColor: Theme.of(context).colorScheme.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(
            width: 2, color: Theme.of(context).colorScheme.background),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (imgLink.split(".").last != "pdf" &&
              imgLink.split(".").last != "xlsx")
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              child: PhotoView(
                initialScale: PhotoViewComputedScale.contained * 0.8,
                filterQuality: FilterQuality.high,
                backgroundDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.background),
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 500,
                    padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    decoration: BoxDecoration(color: AppColor.white),
                    child: Opacity(
                        opacity: 0.5, child: Image.asset(MyImages.noImage)),
                  );
                },
                imageProvider: isFileType == true
                    ? FileImage(File(imgLink)) as ImageProvider?
                    : NetworkImage(
                        imgLink,
                      ),
                minScale: PhotoViewComputedScale.contained * 0.8,
                maxScale: PhotoViewComputedScale.covered * 2,
                enableRotation: false,
              ),
            ),
          if (imgLink.split(".").last == "pdf" ||
              imgLink.split(".").last == "xlsx")
            Align(
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 50, bottom: 50),
                    child: Image.asset(
                      imgLink.split(".").last == "pdf"
                          ? MyImages.pdfIcon
                          : MyImages.xlsIcon,
                      height: 200,
                    ),
                  ),
                  CustomElevatedButton(
                      showBorder: true,
                      text:
                          'Open ${imgLink.split(".").last == "pdf" ? "PDF" : "Excel"}',
                      onPressed: () async {
                        if (imgLink.split(".").last == "pdf") {
                          Get.back();
                          if (imgLink != "") {
                            Get.toNamed(AppRoutes.pDFScreen,
                                arguments: imgLink);
                          }

                          // await showDialog(
                          //     context: context,
                          //     builder: (context) {
                          //       return Dialog(
                          //         shape: RoundedRectangleBorder(
                          //             borderRadius: BorderRadius.circular(20)),
                          //         child: Flex(
                          //           direction: Axis.vertical,
                          //           children: [
                          //             SingleChildScrollView(
                          //               physics: NeverScrollableScrollPhysics(),
                          //               child: Column(
                          //                 children: [
                          //                   Row(
                          //                     children: [
                          //                       Container(
                          //                         margin: EdgeInsets.only(
                          //                             left: 15,
                          //                             top: 20,
                          //                             bottom: 20),
                          //                         width: Get.width * 0.56,
                          //                         child: Text(
                          //                           imgLink.split("/").last,
                          //                           maxLines: 2,
                          //                           overflow:
                          //                               TextOverflow.ellipsis,
                          //                           style: MyStyles.semiBold14,
                          //                         ),
                          //                       ),
                          //                       InkWell(
                          //                         onTap: () {
                          //                           Get.back();
                          //                         },
                          //                         child: Align(
                          //                           alignment:
                          //                               Alignment.topRight,
                          //                           child: Container(
                          //                             margin:
                          //                                 EdgeInsets.symmetric(
                          //                                     vertical: 20,
                          //                                     horizontal: 15),
                          //                             width: 15,
                          //                             height: 15,
                          //                             child: Icon(Icons.close),
                          //                           ),
                          //                         ),
                          //                       ),
                          //                     ],
                          //                   ),
                          //                   Center(
                          //                     child: SizedBox(
                          //                         height: MediaQuery.of(context)
                          //                                 .size
                          //                                 .height -
                          //                             200,
                          //                         child: SfPdfViewer.network(
                          //                             imgLink)),
                          //                   ),
                          //                 ],
                          //               ),
                          //             ),
                          //           ],
                          //         ),
                          //       );
                          //     });
                        } else if (imgLink.split(".").last == "xlsx") {
                          //
                          Get.back();
                          print('excel link====');
                          if (imgLink.contains("http://")) {
                            if (!await launchUrl(Uri.parse(imgLink))) {
                              print(imgLink);
                            }
                          } else {
                            OpenFilex.open(imgLink);
                          }
                        }
                      }),
                  SizedBox(
                    height: 5,
                  ),
                  CustomElevatedButton(
                      showBorder: true,
                      text: 'Share File',
                      onPressed: () async {
                        Get.back();
                        print('pdf excel --------------- ${imgLink}');

                        if (imgLink.contains("http://")) {
                          print('check---------------1');
                          Validator.shareFileFromUrl(imgLink);
                        } else {
                          print('check---------------2');

                          await Share.shareXFiles([XFile(imgLink)],
                              text: 'Check out this PDF!');
                        }
                      }),
                ],
              ),
            ),
          Positioned(
            right: 0,
            top: 10,
            child: Row(
              children: [
                if (imgLink.split(".").last != "pdf" &&
                    imgLink.split(".").last != "xlsx")
                  InkWell(
                    onTap: () {
                      Validator.shareFileFromUrl(imgLink);
                    },
                    child: const Icon(
                      Icons.share,
                      size: 25,
                      color: Colors.green,
                    ),
                  ),
                const SizedBox(
                  width: 10,
                ),
                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: Center(
                      child: Icon(
                        Icons.close,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
