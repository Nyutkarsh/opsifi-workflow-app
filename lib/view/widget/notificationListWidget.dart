import 'dart:convert';

import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/images.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificatonListWidget extends StatelessWidget {
  const NotificatonListWidget(
      {super.key,
      required this.notificationListData,
      required this.onClickList});

  final notificationListData;

  final Function() onClickList;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: AppColor.grey.withOpacity(0.3), blurRadius: 10)
          ]),
      child: ListTile(
        onTap: onClickList,
        contentPadding: const EdgeInsets.all(0),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('dd MMM, yyyy')
                      .format(notificationListData.createdAt!),
                  style: MyStyles.medium12.copyWith(
                      color: AppColor.greyText, fontWeight: FontWeight.w300),
                ),
              ],
            ),
            Text(
              jsonDecode(notificationListData.message.toString())["title"],
              style: MyStyles.semiBold14.copyWith(height: 1.3),
            ),
          ],
        ),
        subtitle: Text(
          jsonDecode(notificationListData.message.toString())["message"],
          maxLines: 1,
          style: MyStyles.semiBold12
              .copyWith(color: AppColor.greyLightText, height: 1.5),
        ),
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (!notificationListData.isRead)
              Text(
                "Not Read",
                style: MyStyles.medium12.copyWith(color: Colors.green),
              ),
            const SizedBox(
              height: 5,
            ),
            Container(
              width: 35,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: AppColor.grey.withOpacity(0.4), blurRadius: 20)
                  ]),
              child: Image.asset(MyImages.bkdLogo),
            ),
          ],
        ),
      ),
    );
  }
}
