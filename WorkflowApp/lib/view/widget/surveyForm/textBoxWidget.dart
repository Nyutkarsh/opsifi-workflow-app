import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/surveyZoolImageWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SurveyTextBoxWidget extends StatelessWidget {
  const SurveyTextBoxWidget(
      {required this.hintText,
      this.label = "",
      this.maxLines = 1,
      this.onChanged,
      this.questionImage,
      super.key,
      this.isRequired = false});

  final String label;
  final String hintText;
  final String? questionImage;
  final int maxLines;
  final bool? isRequired;
  final Function(String)? onChanged;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          (label.isNotEmpty)
              ? Row(
                  children: [
                    Container(
                      width: Get.width * 0.75,
                      child: Text(
                        label,
                        style: MyStyles.semiBold14.copyWith(height: 1.5),
                      ),
                    ),
                  ],
                )
              : const SizedBox(),
          questionImage == null
              ? Container()
              : surveyZoomImageWidget(
                  questionImg: questionImage,
                  height: 100,
                  width: 100,
                ),
          TextFormField(
            onChanged: onChanged,
            textInputAction: TextInputAction.next,
            style: MyStyles.medium16,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hintText,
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
        ],
      ),
    );
  }
}
