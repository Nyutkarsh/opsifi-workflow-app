import 'package:opsifi_flutter/controller/main/issues/issues_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/issueListWidget.dart';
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
            child: (issuesController.issuesListData.value?.data == null ||
                    issuesController.issuesListData.value!.data!.isEmpty)
                ? Center(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppColor.appPrimary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.assignment_outlined,
                                size: 60,
                                color: AppColor.appPrimary.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No Issues Found',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1F2937),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'There are no issues to display at the moment.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: const Color(0xFF6B7280),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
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
