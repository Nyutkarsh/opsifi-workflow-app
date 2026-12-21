import 'package:opsifi_flutter/controller/main/question/questionController.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/view/widget/surveyListWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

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
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      questionController.getServeyList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: true,
        leading: InkWell(
          onTap: () => Get.back(),
          borderRadius: BorderRadius.circular(8),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: Color(0xFF1F2937)),
        ),
        title: const Text(
          'Survey Forms',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFF3F4F6)),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (questionController.surveyListResponse.value == null) {
            return Center(
              child: Lottie.asset(
                'assets/Loading.json',
                width: 80,
                height: 80,
                fit: BoxFit.contain,
              ),
            );
          }

          final list = questionController.surveyListResponse.value!.data!;

          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5CF6).withOpacity(0.10),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.assignment_outlined,
                        size: 36, color: Color(0xFF8B5CF6)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Forms Found',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'There are no survey forms available.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            );
          }

          return NotificationListener<ScrollNotification>(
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
              color: AppColor.appPrimary,
              onRefresh: () async {
                questionController.setRefereshPage();
              },
              child: CustomScrollView(
                slivers: [
                  // Summary header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        children: [
                          _statChip(
                            label: 'Total',
                            count: list.length.toString(),
                            color: const Color(0xFF8B5CF6),
                          ),
                          const SizedBox(width: 10),
                          _statChip(
                            label: 'Submitted',
                            count: list
                                .where((s) => s.userSubmited == true)
                                .length
                                .toString(),
                            color: const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 10),
                          _statChip(
                            label: 'Pending',
                            count: list
                                .where((s) => s.userSubmited != true)
                                .length
                                .toString(),
                            color: const Color(0xFFF59E0B),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // List
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return SurveyListWidget(
                          surveyListData: list[index],
                          onClickList: () {
                            questionController
                                .getQuestionDetails(list[index].id.toString());
                            Get.toNamed(
                              AppRoutes.questionDetailScreen,
                              arguments: list[index].userSubmited,
                            );
                          },
                        );
                      },
                      childCount: list.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _statChip(
      {required String label, required String count, required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color.withOpacity(0.80),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
