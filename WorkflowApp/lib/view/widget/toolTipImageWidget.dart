import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:flutter/material.dart';
import 'package:super_tooltip/super_tooltip.dart';

class TooltipWidget extends StatelessWidget {
  final String? imgUrl;
  final VoidCallback? onClick;
  final double width;
  final double? height;
  final bool? isImg;

  TooltipWidget(
      {super.key,
      this.imgUrl,
      this.onClick,
      required this.width,
      this.isImg = false,
      this.height});

  final _controller = SuperTooltipController();

  @override
  Widget build(BuildContext context) {
    return SuperTooltip(
      onLongPress: () async {
        await _controller.showTooltip();
      },
      toggleOnTap: false,
      showBarrier: true,
      hideTooltipOnBarrierTap: true,
      borderColor: AppColor.appPrimary,
      shadowColor: Colors.transparent,
      popupDirection: TooltipDirection.up,
      backgroundColor: AppColor.appPrimary,
      arrowTipDistance: 20.0,
      touchThroughAreaShape: ClipAreaShape.rectangle,
      touchThroughAreaCornerRadius: 30,
      barrierColor: Color.fromARGB(26, 47, 45, 47),
      controller: _controller,
      content: Text(
        imgUrl!.split("/").last,
        style: MyStyles.semiBold14.copyWith(color: AppColor.white),
      ),
      child: InkWell(
        onTap: onClick,
        child: Container(
          width: width,
          margin: const EdgeInsets.only(right: 1.5),
          padding: const EdgeInsets.only(top: 10, bottom: 5),
          child: isImg!
              ? Image.asset(
                  MyImages.imageIcon,
                  width: width,
                  height: height ?? 30,
                )
              : Image.asset(
                  imgUrl?.split(".").last == "pdf"
                      ? MyImages.pdfIcon
                      : imgUrl?.split(".").last == "jpg"
                          ? MyImages.pdfIcon
                          : (imgUrl?.split(".").last == "doc" ||
                                  imgUrl?.split(".").last == "docx" ||
                                  imgUrl?.split(".").last == "txt")
                              ? MyImages.wordIcon
                              : (imgUrl?.split(".").last == "ppt" ||
                                      imgUrl?.split(".").last == "pptx")
                                  ? MyImages.pptIcon
                                  : (imgUrl?.split(".").last == "xls" ||
                                          imgUrl?.split(".").last == "xlsx")
                                      ? MyImages.xlsIcon
                                      : (imgUrl?.split(".").last == "mp4" ||
                                              imgUrl?.split(".").last ==
                                                  "avi" ||
                                              imgUrl?.split(".").last ==
                                                  "mov" ||
                                              imgUrl?.split(".").last ==
                                                  "mkv" ||
                                              imgUrl?.split(".").last ==
                                                  "wmv" ||
                                              imgUrl?.split(".").last ==
                                                  "flv" ||
                                              imgUrl?.split(".").last == "webm")
                                          ? MyImages.videoIcon
                                          : MyImages.imageIcon,
                  width: width,
                  height: height ?? 30,
                ),
        ),
      ),
    );
  }
}
