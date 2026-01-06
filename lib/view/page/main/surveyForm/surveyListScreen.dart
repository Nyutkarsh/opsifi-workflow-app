import 'package:bkd_flutter/controller/main/question/questionController.dart';
import 'package:bkd_flutter/routes/app_routes.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/surveyListWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

class SurveyFormList extends StatefulWidget {
  SurveyFormList({super.key});

  @override
  State<SurveyFormList> createState() => _SurveyFormListState();
}

class _SurveyFormListState extends State<SurveyFormList> {
  QuestionController questionController = Get.isRegistered<QuestionController>()
      ? Get.find<QuestionController>()
      : Get.put(QuestionController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      questionController.getServeyList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: true,
        title: const Text(
          MyStrings.surveyForm,
          style: MyStyles.semiBold18,
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (questionController.surveyListResponse.value == null) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColor.appPrimary,
              ),
            );
          }
          return questionController.surveyListResponse.value!.data!.isEmpty
              ? Container(
            height: Get.height*0.25,
                child: const Center(
                    child: Text('Not Found Data'),
                  ),
              )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollEndNotification &&
                          notification.metrics.extentAfter == 0) {
                        if (!questionController.loadSurveyList) {
                          questionController.page = questionController.page + 1;
                          questionController.getServeyList();
                        }
                      }
                      return false;
                    },
                    child: RefreshIndicator(
                      onRefresh: () async {
                        questionController.setRefereshPage();
                      },
                      child: ListView.builder(
                        itemCount: questionController
                            .surveyListResponse.value!.data!.length,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          return SurveyListWidget(
                            surveyListData: questionController
                                .surveyListResponse.value!.data![index],
                            onClickList: () {
                              questionController.getQuestionDetails(
                                  questionController
                                      .surveyListResponse.value!.data![index].id
                                      .toString());
                              Get.toNamed(AppRoutes.questionDetailScreen,
                                  arguments: questionController
                                      .surveyListResponse
                                      .value!
                                      .data![index]
                                      .userSubmited);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                );
        }),
      ),
    );
  }
}
