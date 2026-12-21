import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:opsifi_flutter/model/response/support/supportDetailModel.dart';
import 'package:opsifi_flutter/model/response/support/supportListModel.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../model/response/login/department_list_model.dart';
import '../../../model/response/login/store_list_model.dart';

class SupportController extends GetxController {
  bool loadSurveyList = false;
  bool loadSurveyDetails = false;
  int page = 1;
  int pageSize = 10;
  RxBool isLoading = false.obs;

  RxList<File> imageFileList = <File>[].obs;

  Rxn<SupportListModel> supportListResponse = Rxn();

  Future<void> emptyImageList() async {
    imageFileList = <File>[].obs;
    update();
  }

  Future<void> selectImages() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      List<File> files = result.paths.map((path) => File(path!)).toList();
      if (files.isNotEmpty) {
        imageFileList.addAll(files);
      }
    } else {}
    update();
  }

  Future<void> pickCamera() async {
    final ImagePicker imagePicker = ImagePicker();
    final XFile? selectedImages =
        (await imagePicker.pickImage(source: ImageSource.camera));
    if (selectedImages != null) {
      imageFileList.add(File(selectedImages.path));
    } else {}
    update();
  }

  Rxn<StoreListResponse> storeListResponse = Rxn();

  Future<void> getStoreList() async {
    var newUrl = addStoreIdWithApi(EndPoints.storeList);

    try {
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headersJson);

      if (response.statusCode == 200) {
        storeListResponse.value =
            StoreListResponse.fromJson(jsonDecode(response.body));
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Rxn<SupportDetailModel> supportDetailModelResponse = Rxn();

  Future<void> getSupportDetails(int supportId, {bool? isBlack = false}) async {
    var newUrl =
        addStoreIdWithApi(EndPoints.supportDetail + supportId.toString());

    if (!isBlack!) {
      supportDetailModelResponse = Rxn();
    }
    try {
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        supportDetailModelResponse.value = SupportDetailModel.fromJson(data);
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> commentCreate(
      List<File> fileList, String comment, int admin_support_ticket_id) async {
    var newUrl = addStoreIdWithApi(EndPoints.supportCommentCreate);

    try {
      isLoading.value = true;
      update();
      List<dynamic> imagelist = await uploadImage(
          fileList, supportDetailModelResponse.value!.data!.id.toString());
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
      try {
        var response = await http.post(Uri.parse(newUrl),
            headers: Globals.headersJson,
            body: json.encode({
              "admin_support_ticket_id": admin_support_ticket_id,
              "admin_user_id": Globals.userId,
              "subject": "Comment",
              "message": comment,
              "attachments": commentAttach,
              "reply_by": "user"
            }));
        if (response.statusCode == 200) {
          Get.back();
          isLoading.value = false;
          update();
          CustomToast.instance
              .showMsg(MyStrings.commentAddedSuccessfully, isSuccess: true);
          getSupportDetails(admin_support_ticket_id, isBlack: true);
        } else {
          isLoading.value = false;
          update();
          ExceptionHandling().handleError(
              response.statusCode, json.decode(response.body)['message']);
        }
      } catch (e) {
        isLoading.value = false;
        update();
        CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
        log(e.toString());
        rethrow;
      }
    } catch (e) {
      isLoading.value = false;
      update();
      rethrow;
    }
  }

  Future<void> updateSupport(
      int supportDetailId,
      int storeId,
      String departmentId,
      String message,
      String subject,
      String? image) async {
    try {
      var newUrl =
          addStoreIdWithApi("${EndPoints.supportUpdate}$supportDetailId");
      var body = json.encode({
        "subject": subject,
        "message": message,
        "department_id": departmentId,
        "store_id": storeId,
        "attachments": image
      });
      isLoading.value = true;
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson, body: body);
      if (response.statusCode == 200) {
        isLoading.value = false;
        Get.back();
        imageFileList.value = [];
        await getSupportDetails(supportDetailId, isBlack: true);
        CustomToast.instance.showMsg(MyStrings.updateIssueSuccessfully);
      } else {
        isLoading.value = false;
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      isLoading.value = false;
      imageFileList.value = [];
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> supportTicketChange(
    int supportDetailId,
  ) async {
    var newUrl = addStoreIdWithApi(EndPoints.supportTicketChange);

    try {
      var body = json.encode({"id": supportDetailId, "status": "CLOSED"});
      isLoading.value = true;
      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson, body: body);
      if (response.statusCode == 200) {
        isLoading.value = false;
        Get.back();
        getSupportDetails(supportDetailId, isBlack: true);
        CustomToast.instance.showMsg(MyStrings.supportTicketSuccessfully);
      } else {
        isLoading.value = false;
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      isLoading.value = false;
      imageFileList.value = [];
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Rxn<DeparmentListResponse> departmentListResponse = Rxn();

  Future<void> getDepartmentList() async {
    var newUrl = addStoreIdWithApi(EndPoints.supportTicketChange);

    try {
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headersJson);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        departmentListResponse.value = DeparmentListResponse.fromJson(data);
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<List<dynamic>> uploadImage(List<File> fileList, String taskId) async {
    var newUrl = addStoreIdWithApi(EndPoints.fileUpload);

    List<dynamic> list = [];
    try {
      var headers = Globals.headers;
      var request = http.MultipartRequest('POST', Uri.parse(newUrl));
      var mainbody = jsonEncode({
        "feature": "SUPPORT",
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
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
    return list;
  }

  Future<void> getSupportList() async {
    var newUrl = addStoreIdWithApi(EndPoints.supportList);

    try {
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headersJson);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        supportListResponse.value = SupportListModel.fromJson(data);
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> createSupport(String subject, String message, int storeId,
      String departmentId, String? image) async {
    var newUrl = addStoreIdWithApi(EndPoints.createSupport);

    try {
      isLoading.value = true;

      var response = await http.post(Uri.parse(newUrl),
          headers: Globals.headersJson,
          body: json.encode({
            "subject": subject,
            "message": message,
            "department_id": departmentId,
            "store_id": storeId,
            "attachments": image ?? ""
          }));

      if (response.statusCode == 200) {
        isLoading.value = false;
        imageFileList.value = [];
        Get.back();
        CustomToast.instance.showMsg(MyStrings.createSupportSuccessfully);
        getSupportList();
      } else {
        isLoading.value = false;
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      isLoading.value = false;
      imageFileList.value = [];
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }
}
