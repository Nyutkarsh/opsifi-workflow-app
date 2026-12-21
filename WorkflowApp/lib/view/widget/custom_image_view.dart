import 'package:opsifi_flutter/view/widget/showImagedialog.dart';
import 'package:opsifi_flutter/view/widget/toolTipImageWidget.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomImage extends StatelessWidget {
  CustomImage(
      {required this.imageUrl,
      required this.width,
      this.isFileType = false,
      super.key,
      this.height});

  final String? imageUrl;
  final double width;
  final double? height;
  final bool? isFileType;

  @override
  Widget build(BuildContext context) {
    return (imageUrl?.split(".").last == "png" ||
            imageUrl?.split(".").last == "jpg" ||
            imageUrl?.split(".").last == "jpeg")
        ? TooltipWidget(
            width: width,
            height: height,
            imgUrl: imageUrl,
            isImg: true,
            onClick: () {
              showZoomImgDialogWidget(context, imageUrl!.replaceAll("'", ''),
                  isFileType: isFileType);
            },
          )
        : TooltipWidget(
            width: width,
            imgUrl: imageUrl,
            isImg: false,
            onClick: () async {
              print('open file------------------------');
              print(isFileType);

              showZoomImgDialogWidget(
                context,
                imageUrl!,
              );

              // if (isFileType == true) {
              //   OpenFilex.open(imageUrl!);
              // } else {
              //   if (!await launchUrl(url)) {
              //     print(
              //       imageUrl.toString(),
              //     );
              //   }
              // }
            },
          );
  }
}
