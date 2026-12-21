import 'package:opsifi_flutter/model/response/surveyQuestions/surveylist_model.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SupportListWidget extends StatelessWidget {
  const SupportListWidget(
      {super.key, required this.supportListData, required this.onClickList});

  final dynamic supportListData;

  final Function() onClickList;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onClickList,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
        decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                  color: AppColor.grey.withOpacity(0.3), blurRadius: 10)
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [


                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0),
                  child: Text(
                      DateFormat('dd MMM, yyyy hh:mm a')
                          .format(supportListData.created_at!),
                      style: MyStyles.medium14
                          .copyWith(color: AppColor.greyText)),
                ),
                Spacer(),

                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: AppColor.blueLight,

                  ),
                  padding: EdgeInsets.all(5),
                  child: Text( supportListData.status,
                    style: MyStyles.medium10
                        .copyWith(color: AppColor.white, height: 1.5,fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            SizedBox(height: 5,),
            Text(
              supportListData.subject.toString().capitalize!,
              maxLines: 2,
              style: MyStyles.semiBold14.copyWith(height: 1.5),
            ),
            const SizedBox(
              height: 8,
            ),
            Text(
              supportListData.message.toString().capitalize!,
              style: MyStyles.medium12.copyWith(height: 1.5,fontWeight: FontWeight.w500,color: AppColor.grey),
              maxLines:2,
            ),
            const SizedBox(
              height: 8,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  MyStrings.createdBy,
                  style: MyStyles.semiBold12
                      .copyWith(color: AppColor.appPrimary, height: 2),
                ),
                Text(
                    supportListData.store.storeName.toString(),
                  style: MyStyles.semiBold12
                      .copyWith(color: AppColor.titleText, height: 1.5),
                ),

              ],
            ),
            const SizedBox(
              height: 0,
            ),

          ],
        ),
      ),
    );
  }
}
