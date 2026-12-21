import 'package:opsifi_flutter/model/response/home/home_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../model/response/login/login_model.dart';

class CustomZoneGrid extends StatelessWidget {
  CustomZoneGrid({
    required this.grid,
    super.key,
    this.storeData, required this.onTap,
  });

  final List<dynamic> grid;
  final dynamic storeData;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {

    return GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: grid.length /* > 4 ? grid.length - 1 : grid.length*/,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.8),
        itemBuilder: (context, index) {
          return InkWell(
            onTap:onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              decoration: BoxDecoration(
                  color: AppColor.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                        color: AppColor.grey.withOpacity(0.3), blurRadius: 10.0)
                  ]),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          grid[index].value.toString(),
                          style: MyStyles.semiBold28,
                        ),
                        Text(
                          grid[index].key.toString(),
                          maxLines: 2,
                          style: MyStyles.semiBold12
                              .copyWith(color: AppColor.subText),
                        )
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    child: Image.asset(
                      index == 0
                          ? MyImages.overDue
                          : index == 1
                              ? MyImages.onGoing
                              : index == 2
                                  ? MyImages.completed
                                  : index == 3
                                      ? MyImages.newTask
                                      : MyImages.issue,
                      width: 35,
                      color: index == 0
                          ? Colors.red
                          : index == 1
                              ? Colors.orange
                              : index == 2
                                  ? Colors.green
                                  : index == 3
                                      ? Colors.blue
                                      : Colors.teal,
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }
}
