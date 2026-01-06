import 'dart:io';

import 'package:bkd_flutter/controller/main/question/questionController.dart';
import 'package:bkd_flutter/model/response/surveyQuestions/question_detail_model.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/enums.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/custom_elevated_button.dart';
import 'package:bkd_flutter/view/widget/custom_toast.dart';
import 'package:bkd_flutter/view/widget/expandable_text.dart';
import 'package:bkd_flutter/view/widget/surveyForm/checkBoxWidget.dart';
import 'package:bkd_flutter/view/widget/surveyForm/datePickerWidget.dart';
import 'package:bkd_flutter/view/widget/surveyForm/dropdownWidget.dart';
import 'package:bkd_flutter/view/widget/surveyForm/fileTextWidget.dart';
import 'package:bkd_flutter/view/widget/surveyForm/fileWidget.dart';
import 'package:bkd_flutter/view/widget/surveyForm/radioButton.dart';
import 'package:bkd_flutter/view/widget/surveyForm/surveyAnswerValueWidget.dart';
import 'package:bkd_flutter/view/widget/surveyForm/textAreaWidget.dart';
import 'package:bkd_flutter/view/widget/surveyForm/textBoxWidget.dart';
import 'package:bkd_flutter/view/widget/surveyForm/timePickerWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    // TODO: implement initState
    super.initState();

    userSubmited = Get.arguments;
    print('userSubmited--------- ${userSubmited}');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) {},
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: Obx(() {
            return InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(
                      text: questionController
                          .questionDetailResponse.value!.data!.id!
                          .toString()));
                  // CustomToast.instance
                  //     .showMsg(MyStrings.surveyIdCopiedSuccessfully);
                },
                child: questionController.questionDetailResponse.value != null
                    ? const Text(
                        "Form Details",
                        style: MyStyles.semiBold16,
                      )
                    : const Text(
                        "Detail",
                        style: MyStyles.semiBold16,
                      ));
          }),
        ),
        body: Obx(() {
          if (questionController.questionDetailResponse.value == null) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColor.appPrimary,
              ),
            );
          }
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin:
                        const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.file_open_rounded),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                  DateFormat.yMMMMd().format(questionController
                                      .questionDetailResponse
                                      .value!
                                      .data!
                                      .createdAt!),
                                  style: MyStyles.semiBold14
                                      .copyWith(color: AppColor.greyText)),
                            ),
                            Spacer(),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: AppColor.blueLight,
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 0, horizontal: 15),
                              margin: const EdgeInsets.only(bottom: 0),
                              child: Text(
                                questionController.questionDetailResponse.value!
                                        .data!.userSubmited!
                                    ? UserSubmittedType.SUBMITTED.name
                                    : UserSubmittedType.PENDING.name,
                                style: MyStyles.semiBold12.copyWith(
                                    color: AppColor.white, height: 1.5),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                questionController
                                    .questionDetailResponse.value!.data!.title!,
                                style: MyStyles.semiBold14,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Container(
                          child: ExpandableText(
                            questionController.questionDetailResponse.value!
                                .data!.description!,
                            trimLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  questionController
                          .questionDetailResponse.value!.data!.userSubmited!
                      ? Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 0),
                          margin: const EdgeInsets.symmetric(vertical: 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Container(
                              //     padding: const EdgeInsets.symmetric(
                              //         vertical: 0, horizontal: 20),
                              //     margin: const EdgeInsets.only(bottom: 20),
                              //     child: Text(
                              //       questionController.questionDetailResponse
                              //               .value!.data!.userSubmited!
                              //           ? "SUBMITTED"
                              //           : "PENDING",
                              //       style: MyStyles.semiBold14.copyWith(
                              //           color: AppColor.blueLight, height: 1.5),
                              //     )),
                              for (int i = 0;
                                  i <
                                      questionController.questionDetailResponse
                                          .value!.data!.questions!.length;
                                  i++) ...[
                                SurveyAnswerValueWidget(
                                  type: questionController
                                      .questionDetailResponse
                                      .value!
                                      .data!
                                      .questions![i]
                                      .quetion_type!,
                                  answer: questionController
                                      .questionDetailResponse
                                      .value!
                                      .data!
                                      .questions![i]
                                      .answers!,
                                  label: questionController
                                      .questionDetailResponse
                                      .value!
                                      .data!
                                      .questions![i]
                                      .question_title!,
                                )
                              ]
                            ],
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 0),
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (int i = 0;
                                  i <
                                      questionController.questionDetailResponse
                                          .value!.data!.questions!.length;
                                  i++) ...[
                                (questionController.questionDetailResponse.value!.data!.questions![i].quetion_type! ==
                                            SurveyType.TextBox.name ||
                                        questionController
                                                .questionDetailResponse
                                                .value!
                                                .data!
                                                .questions![i]
                                                .quetion_type! ==
                                            SurveyType.Textbox.name)
                                    ? SurveyTextBoxWidget(
                                        questionImage: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions?[i]
                                            .questionImage,
                                        isRequired: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions?[i]
                                            .isRequired,
                                        hintText: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        onChanged: (text) => {
                                              questionController
                                                  .questionDetailResponse
                                                  .value!
                                                  .data!
                                                  .questions![i]
                                                  .answers = text
                                            })
                                    : Container(),
                                questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .quetion_type! ==
                                        SurveyType.TextArea.name
                                    ? SurveyTextAreaWidget(
                                        questionImage: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions?[i]
                                            .questionImage,
                                        isRequired: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions?[i]
                                            .isRequired,
                                        hintText: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        onChanged: (text) => {
                                              questionController
                                                  .questionDetailResponse
                                                  .value!
                                                  .data!
                                                  .questions![i]
                                                  .answers = text
                                            })
                                    : Container(),
                                (questionController
                                                .questionDetailResponse
                                                .value!
                                                .data!
                                                .questions![i]
                                                .quetion_type! ==
                                            SurveyType.CheckBox.name ||
                                        questionController
                                                .questionDetailResponse
                                                .value!
                                                .data!
                                                .questions![i]
                                                .quetion_type! ==
                                            SurveyType.Checkbox.name)
                                    ? SurveyCheckBoxWidget(
                                        questionValueImage: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .questionValueImage,
                                        questionImage: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions?[i]
                                            .questionImage,
                                        isRequired: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .isRequired,
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        checkData: questionController
                                                .questionDetailResponse
                                                .value!
                                                .data!
                                                .questions![i]
                                                .values ??
                                            [],
                                        onChanged: (List checkList) => {
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .questions![i]
                                              .answers = checkList.join(","),
                                        },
                                      )
                                    : Container(),
                                questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .quetion_type! ==
                                        SurveyType.Files.name
                                    ? SurveyFileWidget(
                                        isRequired: false,
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        onChanged: (List<File> images) {
                                          List<String> imageString = [];
                                          for (int i = 0;
                                              i < images.length;
                                              i++) {
                                            imageString.add(images[i].path);
                                          }
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .questions![i]
                                              .answers = imageString.join(",");
                                        },
                                      )
                                    : Container(),
                                questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .quetion_type! ==
                                        SurveyType.Dropdown.name
                                    ? SurveyDropDownWidget(
                                        questionImage: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions?[i]
                                            .questionImage,
                                        isRequired: false,
                                        hintText: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        items: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .values,
                                        onChanged: (value) {
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .questions![i]
                                              .answers = value.toString();
                                        },
                                      )
                                    : Container(),
                                (questionController
                                                .questionDetailResponse
                                                .value!
                                                .data!
                                                .questions![i]
                                                .quetion_type! ==
                                            SurveyType.Radiobutton.name ||
                                        questionController
                                                .questionDetailResponse
                                                .value!
                                                .data!
                                                .questions![i]
                                                .quetion_type! ==
                                            SurveyType.Radiobuttons.name)
                                    ? SurveyRadioButtonWidget(
                                        questionImage: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions?[i]
                                            .questionImage,
                                        isRequired: false,
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        radioData: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .values,
                                        questionValueImage: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .questionValueImage,
                                        onChanged: (val) {
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .questions![i]
                                              .answers = val;
                                        },
                                      )
                                    : Container(),
                                questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .quetion_type! ==
                                        SurveyType.DatePicker.name
                                    ? SurveyDatePickerScreen(
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        hintText: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        onChanged: (val) {
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .questions![i]
                                              .answers = val;
                                        },
                                      )
                                    : Container(),
                                (questionController
                                                .questionDetailResponse
                                                .value!
                                                .data!
                                                .questions![i]
                                                .quetion_type! ==
                                            SurveyType.TimePicker.name ||
                                        questionController
                                                .questionDetailResponse
                                                .value!
                                                .data!
                                                .questions![i]
                                                .quetion_type! ==
                                            SurveyType.Timepicker.name)
                                    ? SurveyTimePikerWidget(
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        hintText: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        onChanged: (val) {
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .questions![i]
                                              .answers = val;
                                        },
                                      )
                                    : Container(),
                                questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .quetion_type! ==
                                        SurveyType.FileText.name
                                    ? SurveyFileTextWidget(
                                        isRequired: false,
                                        hintText: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        label: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        onChanged: (text) => {
                                              questionController
                                                  .questionDetailResponse
                                                  .value!
                                                  .data!
                                                  .questions![i]
                                                  .answers = text
                                            },
                                        imglabel: questionController
                                            .questionDetailResponse
                                            .value!
                                            .data!
                                            .questions![i]
                                            .question_title!,
                                        onChangedImg: (List<File> images) {
                                          List<String> imageString = [];
                                          for (int i = 0;
                                              i < images.length;
                                              i++) {
                                            imageString.add(images[i].path);
                                          }
                                          questionController
                                              .questionDetailResponse
                                              .value!
                                              .data!
                                              .questions![i]
                                              .answers = imageString.join(",");
                                        })
                                    : Container()
                              ]
                            ],
                          ),
                        ),
                  const SizedBox(
                    height: 60,
                  ),
                ],
              ),
            ),
          );
        }),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: MediaQuery.of(context).viewInsets.bottom != 0
            ? null
            : Obx(() {
                return questionController.questionDetailResponse.value !=
                            null &&
                        questionController
                            .questionDetailResponse.value!.data!.userSubmited!
                    ? Container(
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        child: CustomElevatedButton(
                          text: 'Already Submitted',
                          onPressed: () {},
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        height: 40,
                        width: 310,
                        child: CustomElevatedButton(
                          loading: questionController.isLoading.value,
                          text: MyStrings.submit,
                          onPressed: () {
                            List<Questions> questionList = questionController
                                .questionDetailResponse.value!.data!.questions!;

                            var isValidate = questionController
                                .isFieldValidated(questionList);

                            print('isValidate==${isValidate}');
                            if (isValidate == false) {
                              return true;
                            } else if (isValidate == true) {
                              questionController.surveySubmit(
                                  questionController.questionDetailResponse
                                      .value!.data!.questions!,
                                  questionController
                                      .questionDetailResponse.value!.data!.id
                                      .toString(),
                                  questionController.questionDetailResponse
                                      .value!.data!.survey_id
                                      .toString());
                            }
                          },
                        ),
                      );
              }),
      ),
    );
  }
}
