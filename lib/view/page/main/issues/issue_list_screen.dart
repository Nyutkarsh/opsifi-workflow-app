import 'package:bkd_flutter/controller/main/issues/issues_controller.dart';
import 'package:bkd_flutter/routes/app_routes.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/enums.dart';
import 'package:bkd_flutter/utils/global.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/issueListWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IssuesListScreen extends StatefulWidget {
  IssuesListScreen({super.key});

  @override
  State<IssuesListScreen> createState() => _IssuesListScreenState();
}

class _IssuesListScreenState extends State<IssuesListScreen> {
  IssuesController issuesController = Get.isRegistered<IssuesController>()
      ? Get.find<IssuesController>()
      : Get.put(IssuesController());
  bool? isBack = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    issuesController.getIssuesList();
    if (Get.arguments != null) {
      isBack = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: isBack! ? true : false,
        title: const Text(
          MyStrings.issue,
          style: MyStyles.semiBold18,
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Get.toNamed(AppRoutes.createIssuesScreen);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
              margin: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment(0.707, -0.707), // 135deg
                  end: Alignment(-0.707, 0.707),
                  colors: [
                    Color(0xFFD946EF), // hsl(280, 87%, 65%)
                    Color(0xFFEC4899), // hsl(340, 75%, 55%)
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                MyStrings.createIssue,
                style: MyStyles.semiBold12.copyWith(color: AppColor.white),
              ),
            ),
          )
        ],
      ),
      body: Obx(
        () {
          if (issuesController.issuesListData.value == null) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColor.appPrimary,
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              issuesController.getIssuesList();
            },
            child: (issuesController.issuesListData.value?.data == null)
                ? Container()
                : ListView.builder(
                    itemCount:
                        issuesController.issuesListData.value!.data!.length,
                    itemBuilder: (context, index) {
                      return Column(
                        children: [
                          IssueListWidget(
                            issueListData: issuesController
                                    .issuesListData.value!.data![index] ??
                                [],
                            onClickList: () {
                              Get.toNamed(AppRoutes.issueDetailScreen,
                                  arguments: issuesController
                                      .issuesListData.value!.data![index].id
                                      .toString());
                            },
                          ),
                          if (issuesController
                                      .issuesListData.value!.data!.length ==
                                  index + 1 &&
                              Globals.userType != UserType.event_pi_user.name)
                            const SizedBox(
                              height: 150,
                            )
                        ],
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}
