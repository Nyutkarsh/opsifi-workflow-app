import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/surveyForm/surveyZoolImageWidget.dart';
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
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(
          horizontal: 20, vertical: 5),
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
                color: AppColor.grey.withOpacity(0.3),
                blurRadius: 10)
          ]),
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
              : surveyZoomImageWidget(questionImg: questionImage,height: 100,width: 100,),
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
