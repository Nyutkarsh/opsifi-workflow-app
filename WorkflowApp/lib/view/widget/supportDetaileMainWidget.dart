import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_image_view.dart';
import 'package:opsifi_flutter/view/widget/expandable_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupportDetailMainWidget extends StatelessWidget {
  final dynamic mainSupportData;
  final VoidCallback onCloseButton;

  SupportDetailMainWidget(
      {super.key, this.mainSupportData, required this.onCloseButton});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.greyLightText.withOpacity(0.05),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 10,
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              mainSupportData.subject.toString().capitalize!,
              style: MyStyles.semiBold18.copyWith(
                  height: 1.5,
                  color: AppColor.titleText,
                  fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Row(
            children: [
              FittedBox(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 15),
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.green.withOpacity(0.2)),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: Colors.transparent,
                            border: Border.all(color: Colors.green)),
                        child: Container(
                          margin: EdgeInsets.all(2),
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.green),
                        ),
                      ),
                      Text(
                        ' ${mainSupportData.status.toString()}',
                        style: MyStyles.semiBold12.copyWith(
                            height: 1.5,
                            color: Colors.green,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              Spacer(),
              if (mainSupportData.status.toString() != TicketStatus.CLOSED.name)
                InkWell(
                  onTap: onCloseButton,
                  child: FittedBox(
                      child: Container(
                        margin: const EdgeInsets.only(right: 20),
                        padding: const EdgeInsets.symmetric(
                            vertical: 2, horizontal: 10),
                        decoration: BoxDecoration(
                            color: AppColor.red,
                            borderRadius: BorderRadius.circular(18)),

                    child: Text(
                      MyStrings.close,
                      style: MyStyles.semiBold12
                          .copyWith(color: AppColor.white),
                    ),
                  ),),
                ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          Divider(
            color: Colors.black.withOpacity(0.5),
            height: 3.5,
          ),
          const SizedBox(
            height: 10,
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 15),
            child: ExpandableText(
              mainSupportData.message.toString().capitalize!,
              trimLines: 5,
            ),
          ),
          const SizedBox(
            height: 10,
          ),

          Container(
            margin: EdgeInsets.symmetric(horizontal: 5),
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemCount: mainSupportData.attachments?.split(',').length,
              itemBuilder: (context, index) {
                return CustomImage(
                  width: 45,
                  imageUrl:
                      '${EndPoints.imagePreLink}${mainSupportData.attachments!.split(',')[index]}'
                          .replaceAll("'", ""),
                  isFileType: false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
