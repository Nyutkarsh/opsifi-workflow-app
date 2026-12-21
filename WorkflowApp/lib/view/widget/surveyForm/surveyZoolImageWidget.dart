import 'package:opsifi_flutter/view/widget/showImagedialog.dart';
import 'package:flutter/material.dart';

class surveyZoomImageWidget extends StatelessWidget {
  final String? questionImg;
  final double? width;
  final double? height;
  final bool? isCircle;

  const surveyZoomImageWidget(
      {super.key,
      required this.questionImg,
      this.width,
      this.height,
      this.isCircle});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showZoomImgDialogWidget(
          context,
          questionImg!,
        );
      },
      child: Container(
        alignment: Alignment.topLeft,
        child: ClipRRect(
          borderRadius:
              isCircle == true ? BorderRadius.circular(50) : BorderRadius.zero,
          child: Image.network(
            questionImg!,
            width: width,
            height: height,
            fit: isCircle == true ? BoxFit.fill : BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container();
            },
          ),
        ),
      ),
    );
  }
}
