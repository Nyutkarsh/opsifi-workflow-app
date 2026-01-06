import 'package:bkd_flutter/model/response/surveyQuestions/surveylist_model.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/enums.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SurveyListWidget extends StatelessWidget {
  const SurveyListWidget(
      {super.key, required this.surveyListData, required this.onClickList});

  final Survey surveyListData;

  final Function() onClickList;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onClickList,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                  color: AppColor.grey.withOpacity(0.3), blurRadius: 10)
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Icon(Icons.file_open_rounded),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                      DateFormat.yMMMMd()
                          .format(surveyListData!.created_at!),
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
                  child: Text(
                    surveyListData.userSubmited! ? UserSubmittedType.SUBMITTED.name
                        : UserSubmittedType.PENDING.name,
                    style: MyStyles.medium10
                       .copyWith(color: AppColor.white, height: 1.5,fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            SizedBox(height: 5,),
            Text(
              surveyListData.title.toString(),
              maxLines: 2,
              style: MyStyles.semiBold14.copyWith(height: 1.5),
            ),
            const SizedBox(
              height: 8,
            ),
            Text(
              surveyListData.description.toString(),
              style: MyStyles.medium12.copyWith(height: 1,fontWeight: FontWeight.w500),
              maxLines: 1,
            ),
            const SizedBox(
              height: 8,
            ),

          ],
        ),
      ),
    );
  }
}
