import 'dart:io';

import 'package:opsifi_flutter/controller/main/question/questionController.dart';
import 'package:opsifi_flutter/model/response/surveyQuestions/question_detail_model.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/checkBoxWidget.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/datePickerWidget.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/dropdownWidget.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/fileTextWidget.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/fileWidget.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/radioButton.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/surveyAnswerValueWidget.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/textAreaWidget.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/textBoxWidget.dart';
import 'package:opsifi_flutter/view/widget/surveyForm/timePickerWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class QuestionDetailScreen extends StatefulWidget {
  const QuestionDetailScreen({super.key});

  @override
  State<QuestionDetailScreen> createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  QuestionController questionController = Get.isRegistered<QuestionController>()
      ? Get.find<QuestionController>()
      : Get.put(QuestionController());
  var userSubmited;

  @override
  void initState() {
    super.initState();
    userSubmited = Get.arguments;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) {},
      child: Scaffold(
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
            'Form Details',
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
        body: Obx(() {
          if (questionController.questionDetailResponse.value == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF8B5CF6),
              ),
            );
          }

          final data = questionController.questionDetailResponse.value!.data!;
          final isSubmitted = data.userSubmited ?? false;
          final questions = data.questions ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 72),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Gradient header card ──────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status badge + date row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isSubmitted
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isSubmitted
                                  ? UserSubmittedType.SUBMITTED.name
                                  : UserSubmittedType.PENDING.name,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            DateFormat('dd MMM yyyy').format(data.createdAt!),
                            style: const TextStyle(
                              fontSize: 9,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Title
                      Text(
                        data.title ?? '',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      if ((data.description ?? '').isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          data.description!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                            height: 1.3,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      // Stats row
                      Row(
                        children: [
                          _headerStat(
                              icon: Icons.help_outline_rounded,
                              label: '${questions.length} Q'),
                          const SizedBox(width: 12),
                          _headerStat(
                              icon: Icons.assignment_outlined,
                              label:
                                  isSubmitted ? 'Submitted' : 'Fill & submit'),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Questions section ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (questions.isNotEmpty) ...[
                        Row(
                          children: [
                            Container(
                              width: 3,
                              height: 12,
                              decoration: BoxDecoration(
                                color: const Color(0xFF8B5CF6),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isSubmitted ? 'Your Answers' : 'Questions',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF6B7280),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      ...List.generate(questions.length, (i) {
                        final q = questions[i];
                        return _buildQuestionCard(i, q, isSubmitted, questions);
                      }),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: MediaQuery.of(context).viewInsets.bottom != 0
            ? null
            : Obx(() {
                if (questionController.questionDetailResponse.value == null) {
                  return const SizedBox.shrink();
                }
                final isSubmitted = questionController
                        .questionDetailResponse.value!.data!.userSubmited ??
                    false;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: isSubmitted
                        ? Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: const Color(0xFF10B981), width: 1.5),
                            ),
                            child: const Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_outline,
                                      color: Color(0xFF10B981), size: 15),
                                  SizedBox(width: 6),
                                  Text(
                                    'Already Submitted',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF10B981),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: questionController.isLoading.value
                                ? null
                                : () {
                                    List<Questions> questionList =
                                        questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions!;
                                    var isValidate = questionController
                                        .isFieldValidated(questionList);
                                    if (isValidate == false) {
                                      return;
                                    } else if (isValidate == true) {
                                      questionController.surveySubmit(
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .questions!,
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .id
                                              .toString(),
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .survey_id
                                              .toString());
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6366F1),
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor:
                                  const Color(0xFF6366F1).withOpacity(0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: questionController.isLoading.value
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.send_rounded, size: 14),
                                      SizedBox(width: 6),
                                      Text(
                                        'Submit Form',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                  ),
                );
              }),
      ),
    );
  }

  Widget _headerStat({required IconData icon, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: Colors.white70),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(
      int index, Questions q, bool isSubmitted, List<Questions> questions) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question header
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    q.question_title ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                      height: 1.3,
                    ),
                  ),
                ),
                if (q.isRequired == true) ...[
                  const SizedBox(width: 6),
                  const Text(
                    '* Required',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Divider
          const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
          // Question input/answer
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: isSubmitted
                ? SurveyAnswerValueWidget(
                    type: q.quetion_type!,
                    answer: q.answers ?? '',
                    label: q.question_title!,
                  )
                : _buildInputWidget(index, q, questions),
          ),
        ],
      ),
    );
  }

  Widget _buildInputWidget(int i, Questions q, List<Questions> questions) {
    final type = q.quetion_type ?? '';

    if (type == SurveyType.TextBox.name || type == SurveyType.Textbox.name) {
      return SurveyTextBoxWidget(
        questionImage: q.questionImage,
        isRequired: q.isRequired,
        hintText: q.question_title!,
        label: '',
        onChanged: (text) => {questions[i].answers = text},
      );
    } else if (type == SurveyType.TextArea.name) {
      return SurveyTextAreaWidget(
        questionImage: q.questionImage,
        isRequired: q.isRequired,
        hintText: q.question_title!,
        label: '',
        onChanged: (text) => {questions[i].answers = text},
      );
    } else if (type == SurveyType.CheckBox.name ||
        type == SurveyType.Checkbox.name) {
      return SurveyCheckBoxWidget(
        questionValueImage: q.questionValueImage,
        questionImage: q.questionImage,
        isRequired: q.isRequired,
        label: '',
        checkData: q.values,
        onChanged: (List checkList) => {
          questions[i].answers = checkList.join(","),
        },
      );
    } else if (type == SurveyType.Files.name) {
      return SurveyFileWidget(
        isRequired: false,
        label: '',
        onChanged: (List<File> images) {
          questions[i].answers = images.map((f) => f.path).join(",");
        },
      );
    } else if (type == SurveyType.Dropdown.name) {
      return SurveyDropDownWidget(
        questionImage: q.questionImage,
        isRequired: false,
        hintText: q.question_title!,
        label: '',
        items: q.values,
        onChanged: (value) => {questions[i].answers = value.toString()},
      );
    } else if (type == SurveyType.Radiobutton.name ||
        type == SurveyType.Radiobuttons.name) {
      return SurveyRadioButtonWidget(
        questionImage: q.questionImage,
        isRequired: false,
        label: '',
        radioData: q.values,
        questionValueImage: q.questionValueImage,
        onChanged: (val) => {questions[i].answers = val},
      );
    } else if (type == SurveyType.DatePicker.name) {
      return SurveyDatePickerScreen(
        label: '',
        hintText: q.question_title!,
        onChanged: (val) => {questions[i].answers = val},
      );
    } else if (type == SurveyType.TimePicker.name ||
        type == SurveyType.Timepicker.name) {
      return SurveyTimePikerWidget(
        label: '',
        hintText: q.question_title!,
        onChanged: (val) => {questions[i].answers = val},
      );
    } else if (type == SurveyType.FileText.name) {
      return SurveyFileTextWidget(
        isRequired: false,
        hintText: q.question_title!,
        label: '',
        onChanged: (text) => {questions[i].answers = text},
        imglabel: '',
        onChangedImg: (List<File> images) {
          questions[i].answers = images.map((f) => f.path).join(",");
        },
      );
    }
    return const SizedBox.shrink();
  }
}
