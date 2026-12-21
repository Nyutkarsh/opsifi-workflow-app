import 'package:opsifi_flutter/utils/strings.dart';
import 'package:flutter/material.dart';

import '../../../utils/colors.dart';
import '../../../utils/styles.dart';

void showTwoButtonDialog(
  BuildContext context, {
  VoidCallback? onTapYes,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Column(
          children: [
            Container(
              child: Text(
                'Confirmation',
                style: MyStyles.semiBold16.copyWith(
                    color: AppColor.titleText,
                    fontWeight: FontWeight.w700,
                    height: 1),
              ),
            ),
            Divider(
              color: Theme.of(context).primaryColor,
              thickness: 2,
            ),
          ],
        ),
        content: Text(
          MyStrings.notificationSetting,
          textAlign: TextAlign.justify,
          style: MyStyles.medium14.copyWith(
              color: AppColor.titleText,
              fontWeight: FontWeight.w500,
              height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
              print('Cancel clicked');
            },
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: onTapYes,
            child: Text('OK'),
          ),
        ],
      );
    },
  );
}
