import 'package:opsifi_flutter/controller/main/support/supportController.dart';
import 'package:opsifi_flutter/model/response/support/supportDetailModel.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_image_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;

class SupportDetailReplyListWidget extends StatelessWidget {
  final dynamic mainData;

  SupportDetailReplyListWidget({super.key, this.mainData});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: mainData.adminSupportTicketReply?.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          margin: EdgeInsets.only(
            top: index == 0 ? 20 : 10,
            bottom: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: AppColor.greyLightText.withOpacity(0.05),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 5,
              ),
              Row(
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: Image.asset(
                        'assets/images/user_avtar.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.fill,
                      )),
                  SizedBox(
                    width: 10,
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(children: [
                          TextSpan(
                              text: mainData.adminSupportTicketReply![index]
                                  .adminUser!.name,
                              style: MyStyles.semiBold15.copyWith(
                                  color: AppColor.titleText, height: 0)),
                          TextSpan(
                            text: "  ●  ",
                            style: MyStyles.semiBold8.copyWith(
                                color: AppColor.greyText, height: 1.5),
                          ),
                          TextSpan(
                            text: timeago.format(DateTime.parse(mainData
                                .adminSupportTicketReply![index].created_at!)),
                            style: MyStyles.semiBold12.copyWith(
                              color: AppColor.greyText.withOpacity(0.5),
                            ),
                          )
                        ]),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 2),
                        margin: const EdgeInsets.only(top: 3),
                        decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15)),
                        child: Center(
                          child: Text(
                            mainData.user_type.toString().capitalize!,
                            style:
                                MyStyles.medium12.copyWith(color: Colors.grey),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(
                height: 5,
              ),
              Text(
                mainData.adminSupportTicketReply![index].message!,
                style: MyStyles.semiBold12.copyWith(
                    color: AppColor.titleText.withOpacity(0.7), height: 1.5),
              ),
              SizedBox(
                height: 60,
                child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: mainData
                        .adminSupportTicketReply![index].attachments
                        ?.split(',')
                        .length,
                    itemBuilder: (context, index1) {
                      return CustomImage(
                        width: 45,
                        imageUrl:
                            '${EndPoints.imagePreLink}${mainData.adminSupportTicketReply?[index].attachments?.split(',')[index1]}'
                                .replaceAll("'", ""),
                        isFileType: false,
                      );
                    }),
              ),
            ],
          ),
        );
      },
    );
  }
}
