import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:opsifi_flutter/model/response/surveyQuestions/question_detail_model.dart';
import 'package:opsifi_flutter/model/response/surveyQuestions/surveylist_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class QuestionController extends GetxController {
  Rxn<QuestionDetailModelModel> questionDetailResponse = Rxn();
  Rxn<SurveyListModel> surveyListResponse = Rxn();
  bool loadSurveyList = false;
  bool loadSurveyDetails = false;
  int page = 1;
  int pageSize = 10;

  setRefereshPage() {
    page = 1;
    getServeyList();
  }

  RxList<File> imageFileList = <File>[].obs;

  Future<void> emptyImageList() async {
    imageFileList = <File>[].obs;
    update();
  }

  bool isFieldValidated(List<Questions> temp) {
    bool isValidate = false;
    for (int i = 0; i < temp.length; i++) {
      print(temp[i].values);
      print(temp[i].quetion_type);
      if (temp[i].isRequired!) {
        if (temp[i].answers == '' || temp[i].answers!.isEmpty) {
          CustomToast.instance.showMsg('Please Fill ${temp[i].question_title}');
          isValidate = false;
          break;
        } else {
          isValidate = true;
        }
      } else {
        isValidate = true;
      }
    }
    update();
    return isValidate;
  }

  Future getServeyList() async {
    try {
      loadSurveyList = true;
      var url = "${EndPoints.surveyList}?page=${page}&pageSize=${pageSize}";
      var newUrl = addStoreIdWithApi(url, isAmpersand: true);
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print('newUrl-------- ${newUrl}');
      print('Globals.headers-------- ${Globals.headers}');
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        var tempLog = SurveyListModel.fromJson(data);
        if (page == 1) {
          surveyListResponse.value = SurveyListModel.fromJson(data);
        } else {
          surveyListResponse.value!.data = [
            ...?surveyListResponse.value!.data,
            ...?tempLog.data
          ];
        }
        if (tempLog.data!.isEmpty) {
          return true;
        }
        update();
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
      loadSurveyList = false;
    } catch (e) {
      loadSurveyList = false;
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      update();
      rethrow;
    }
  }

  Rxn<QuestionDetailModelModel> surveyDetails = Rxn();

  Future<void> getQuestionDetails(String survetId) async {
    var newUrl =
        addStoreIdWithApi(EndPoints.surveyDetail + survetId.toString());
    try {
      questionDetailResponse = Rxn();

      print(' getQuestionDetails api ---${newUrl}');
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print(response.body);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        questionDetailResponse.value = QuestionDetailModelModel.fromJson(data);
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  RxBool isLoading = false.obs;

  Future<String> getUplodedString(List<File> fileList) async {
    List<dynamic> imagelist = await uploadImage(
        fileList, questionDetailResponse.value!.data!.id.toString());
    var commentAttach = null;
    if (imagelist.isNotEmpty) {
      commentAttach = "";
      for (int i = 0; i < imagelist.length; i++) {
        commentAttach = "${commentAttach + imagelist[i]["fileName"]}";
        if (imagelist.length - 1 != i) {
          commentAttach = commentAttach + ",";
        }
      }
    }
    return commentAttach ?? "";
  }

  Future<List<dynamic>> uploadImage(List<File> fileList, String taskId) async {
    List<dynamic> list = [];
    try {
      var newUrl = addStoreIdWithApi(EndPoints.fileUpload);

      var headers = Globals.headers;
      var request = http.MultipartRequest('POST', Uri.parse(newUrl));
      var mainbody = jsonEncode({
        "feature": "FORMS",
        "uniqueID": "${Uuid().v1()}",
        "task_id": "${taskId}",
        "fileType": "TASK_COMMENT_IMAGE"
      });
      request.fields.addAll({'metaData': mainbody});
      for (int i = 0; i < fileList.length; i++) {
        request.files
            .add(await http.MultipartFile.fromPath('files', fileList[i].path));
      }
      request.headers.addAll(headers);
      http.StreamedResponse streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        list = json.decode(response.body)["data"];
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
    return list;
  }

  Future<void> surveySubmit(
      List<Questions> answer, String id, String survetId) async {
    var newUrl = addStoreIdWithApi(EndPoints.surveySubmit + id.toString());
    try {
      isLoading.value = true;
      for (int i = 0; i < answer.length; i++) {
        if (answer[i].quetion_type == SurveyType.Files.name) {
          List<File> filesString =
              answer[i].answers!.split(",").map((file) => File(file)).toList();
          answer[i].answers = await getUplodedString(filesString);
        }
      }
      var body = {
        "survey_id": survetId.toString(),
        "user_id": Globals.userId,
        "answer": answer,
      };
      answer.forEach((ans) {
        print(" ${ans.toJson()}");
      });
      print('body================== ${body}');
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson, body: json.encode(body));
      print(response.statusCode);
      if (response.statusCode == 200) {
        isLoading.value = false;
        Get.back();
        CustomToast.instance
            .showMsg(MyStrings.surveyDetailUploadSuccessfully, isSuccess: true);
        setRefereshPage();
      } else {
        isLoading.value = false;
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      isLoading.value = false;
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }
}
