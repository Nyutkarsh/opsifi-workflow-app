import 'dart:convert';

import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_image_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SurveyAnswerValueWidget extends StatelessWidget {
  SurveyAnswerValueWidget(
      {required this.answer, this.label = "", required this.type, super.key});

  final String label;
  final String answer;
  final String type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(15),
          border: Border(
            left: BorderSide(
              //                   <--- right side
              color: AppColor.appPrimary,
              width: 3.0,
            ),
          ),
          boxShadow: [
            BoxShadow(color: AppColor.grey.withOpacity(0.3), blurRadius: 10)
          ]),

      // margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
      // padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: MyStyles.semiBold14.copyWith(height: 1.5),
          ),
          const SizedBox(height: 10),
          (type == SurveyType.Files.name || type == SurveyType.FileText.name)
              ? SizedBox(
                  height: 60,
                  child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: answer.split(",").length,
                      itemBuilder: (context, index) {
                        return Stack(
                          children: [
                            CustomImage(
                              width: 60,
                              imageUrl:
                                  "${EndPoints.imagePreLink}${answer.split(",")[index]}".replaceAll("'", "").trim(),
                              isFileType: false,
                            ),
                          ],
                        );
                      }),
                )
              : type == SurveyType.CheckBox.name
                  ? ListView.builder(
                      shrinkWrap: true,

                      itemCount: answer.split(",").length,
                      scrollDirection: Axis.vertical,
                      itemBuilder: (context, index) {
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Text(
                            answer.split(",")[index],
                            style: MyStyles.semiBold14.copyWith(height: 1),
                          ),
                        );
                      },
                    )
                  : SizedBox(
                      width: Get.width * 0.9,
                      child: Text(
                        answer,
                        style: MyStyles.semiBold14.copyWith(height: 1),
                      ),
                    ),
        ],
      ),
    );
  }
}
