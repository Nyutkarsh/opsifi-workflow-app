import 'package:opsifi_flutter/controller/main/issues/issues_controller.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/colors.dart';
import '../../../../utils/styles.dart';

subDeptBottomSheet(BuildContext context, {int? dropval,List<dynamic>? subDeptList}) {
  return showModalBottomSheet(
    isScrollControlled: true,
    context: context,
    builder: (context) {
      return FractionallySizedBox(
        heightFactor: 0.6,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics()),
          child: GetBuilder<IssuesController>(builder: (newTaskController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(
                    vertical: 10,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Sub Department ',
                        style: MyStyles.medium16
                            .copyWith(color: AppColor.titleText),
                      ),
                      IconButton(
                        onPressed: () {
                          Get.back();
                        },
                        icon: Icon(
                          Icons.close,
                          color: AppColor.titleText,
                        ),
                      )
                    ],
                  ),
                ),
                Divider(
                  color: AppColor.appPrimary,
                  thickness: 2,
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  itemCount: subDeptList?.length,
                  itemBuilder: (context, index) {
                    final app = subDeptList?[index];
                    return InkWell(
                      onTap: () {
                        print('onTap -name--------- ${app['name']}');
                        print(
                            'onTap -groupId--------- ${app['sub_department_id']}');
                        if (dropval == 1) {
                          newTaskController
                              .setGroupNameVal(app['name'].toString());
                          newTaskController.setGroupIdVal(
                              app['sub_department_id'].toString());
                        } else if (dropval == 2) {
                          newTaskController
                              .setSubNameVal(app['name'].toString());
                          newTaskController
                              .setSubIdVal(app['sub_department_id'].toString());
                        } else if (dropval == 3) {
                          newTaskController
                              .setSubHeadNameVal(app['name'].toString());
                          newTaskController.setSubHeadIdVal(
                              app['sub_department_id'].toString());
                        }

                        Get.back();
                      },
                      child: Container(
                        margin:
                            EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                        child: Text(
                          app['name'],
                          style: MyStyles.medium16.copyWith(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          }),
        ),
      );
    },
  );
}
