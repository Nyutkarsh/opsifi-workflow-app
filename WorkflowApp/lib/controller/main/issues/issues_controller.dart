import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:opsifi_flutter/model/response/issues/issue_detail_mdoel.dart';
import 'package:opsifi_flutter/model/response/issues/issues_list_model.dart';
import 'package:opsifi_flutter/model/response/login/department_list_model.dart';
import 'package:opsifi_flutter/model/response/login/store_list_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:mime/mime.dart';

import '../../../model/response/login/departmentDetailModelClass.dart';

class IssuesController extends GetxController {
  Rxn<IssueListModel> issuesListData = Rxn();

  RxList<File> imageFileList = <File>[].obs;
  RxString selectedRadio = "0".obs;

  setSelectedRadio(String? newVal) {
    selectedRadio.value = newVal!;
  }

  Future<void> emptyImageList() async {
    imageFileList = <File>[].obs;
    update();
  }

  RxBool isLoading = false.obs;

  // Progress tracking for file uploads
  RxInt uploadingFileIndex = 0.obs;
  RxInt totalFilesToUpload = 0.obs;
  RxString uploadStatusMessage = ''.obs;
  RxBool isUploadingFiles = false.obs;
  RxString currentUploadingFileName = ''.obs;
  RxDouble uploadProgress = 0.0.obs;

  Future<void> selectImages() async {
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      List<File> files = result.paths.map((path) => File(path!)).toList();
      if (files.isNotEmpty) {
        // Check total file size limit (75 MB)
        int totalSize = 0;
        for (File file in [...imageFileList, ...files]) {
          totalSize += file.lengthSync();
        }

        const int maxSizeInBytes = 75 * 1024 * 1024; // 75 MB
        if (totalSize > maxSizeInBytes) {
          CustomToast.instance.showMsg(
              'Total file size cannot exceed 75 MB. Current size: ${_formatFileSize(totalSize)}',
              isSuccess: false);
          return;
        }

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
      File newFile = File(selectedImages.path);

      // Check total file size limit (75 MB)
      int totalSize = newFile.lengthSync();
      for (File file in imageFileList) {
        totalSize += file.lengthSync();
      }

      const int maxSizeInBytes = 75 * 1024 * 1024; // 75 MB
      if (totalSize > maxSizeInBytes) {
        CustomToast.instance.showMsg(
            'Total file size cannot exceed 75 MB. Current size: ${_formatFileSize(totalSize)}',
            isSuccess: false);
        return;
      }

      imageFileList.add(newFile);
    } else {}
    update();
  }

  // New file upload function for issue comments using S3 with custom keys
  Future<List<dynamic>> doFetchUploadIssueCommentFiles(
      List<File> fileList, String issueId, String userId) async {
    var newUrl = addStoreIdWithApi(EndPoints.uploadAppCommentFiles);
    List<dynamic> list = [];
    try {
      var headers = Globals.headers;
      var request = http.MultipartRequest('POST', Uri.parse(newUrl));

      print('========== doFetchUploadIssueCommentFiles ==========');
      print('API URL: $newUrl');
      print('Number of files: ${fileList.length}');

      // Add files with custom S3 keys
      for (int i = 0; i < fileList.length; i++) {
        String fileName = fileList[i].path.split('/').last;
        String fileExtension = fileName.split('.').last;
        String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
        // Add file
        request.files
            .add(await http.MultipartFile.fromPath('files', fileList[i].path));
        // Add custom key for S3 path with issueId, userId, and timestamp
        request.fields['key_$i'] =
            'comments/issue/${issueId}_${userId}_$timestamp.$fileExtension';
        print('File $i: $fileName');
        print(
            'Key $i: comments/issue/${issueId}_${userId}_$timestamp.$fileExtension');
      }

      print('Request Fields: ${request.fields}');
      print('Request Files Count: ${request.files.length}');
      print('Request Headers: $headers');

      request.headers.addAll(headers);

      http.StreamedResponse streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('===================================================');

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        print('Parsed Response Data: $responseData');
        if (responseData["data"] != null) {
          list = responseData["data"];
          print('Extracted list: $list');
        }
      } else {
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      print('ERROR in doFetchUploadIssueCommentFiles: $e');
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
    return list;
  }

  Future<List<String>> uploadFilesWithSignedUrls(
      List<File> fileList, String issueId, String userId) async {
    List<String> uploadedKeys = [];

    try {
      // Initialize progress tracking
      isUploadingFiles.value = true;
      totalFilesToUpload.value = fileList.length;
      uploadingFileIndex.value = 0;
      currentUploadingFileName.value = '';
      uploadProgress.value = 0.0;
      uploadStatusMessage.value = 'Preparing...';

      // Step 1: Generate signed URLs
      var signedUrlApi =
          addStoreIdWithApi(EndPoints.generateSignedUrlsFromKeys);

      print('========== Generating Signed URLs for Issues ==========');
      print('API URL: $signedUrlApi');
      print('Number of files: ${fileList.length}');

      // Prepare request body with keys and content types
      Map<String, String> requestBody = {};
      for (int i = 0; i < fileList.length; i++) {
        String fileName = fileList[i].path.split('/').last;
        String fileExtension = fileName.split('.').last;
        String timestamp = DateTime.now().millisecondsSinceEpoch.toString();

        // Generate key for this file (same format as task controller)
        String key =
            'comments/issue/${issueId}_${userId}_$timestamp.$fileExtension';

        // Get content type based on file extension
        String contentType = _getContentType(fileExtension);

        requestBody['key_$i'] = key;
        requestBody['contentType_$i'] = contentType;

        print('File $i: $fileName, ContentType: $contentType, Key: $key');
      }

      print('Request Body: $requestBody');

      uploadStatusMessage.value = 'Preparing...';

      // Call API to get signed URLs
      var response = await http.post(
        Uri.parse(signedUrlApi),
        headers: Globals.headersJson,
        body: json.encode(requestBody),
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);

        // Access files from nested data structure
        if (responseData['data'] != null &&
            responseData['data']['files'] != null) {
          List<dynamic> files = responseData['data']['files'];

          print('Found ${files.length} files to upload');

          // Step 2: Upload each file to its signed URL
          for (var fileData in files) {
            int index = fileData['index'];
            String signedUrl = fileData['signedUrl'];
            String key = fileData['key']; // Use the key returned from API

            // Update progress
            uploadingFileIndex.value = index + 1;
            String fileName = fileList[index].path.split('/').last;
            currentUploadingFileName.value = fileName;
            uploadProgress.value = (index / fileList.length) * 100;

            print('Uploading file $index to signed URL');
            print('Signed URL: $signedUrl');

            // Read file bytes
            File file = fileList[index];
            List<int> fileBytes = await file.readAsBytes();

            // Simple progress message
            int progressPercentage =
                ((index + 1) / fileList.length * 100).round();
            uploadStatusMessage.value =
                'Upload (${index + 1}/${fileList.length}) $progressPercentage%';

            print('File size: ${fileBytes.length} bytes');

            // Upload to signed URL - Use minimal headers
            var uploadResponse = await http.put(
              Uri.parse(signedUrl),
              headers: {}, // Explicitly empty headers - everything is in the signed URL
              body: fileBytes,
            );

            print(
                'Upload response status for file $index: ${uploadResponse.statusCode}');
            if (uploadResponse.statusCode != 200 &&
                uploadResponse.statusCode != 204) {
              print('Upload failed response body: ${uploadResponse.body}');
            }

            if (uploadResponse.statusCode == 200 ||
                uploadResponse.statusCode == 204) {
              uploadedKeys.add(key); // Use the key returned from API
              print('Successfully uploaded file $index with key: $key');

              // Update progress for successful upload
              int progressPercentage =
                  ((index + 1) / fileList.length * 100).round();
              if (index + 1 == fileList.length) {
                uploadStatusMessage.value = 'Complete 100%';
              } else {
                uploadStatusMessage.value =
                    'Upload (${index + 1}/${fileList.length}) $progressPercentage%';
              }
            } else {
              print(
                  'Failed to upload file $index: ${uploadResponse.statusCode}');
              uploadStatusMessage.value =
                  'Failed (${index + 1}/${fileList.length})';
            }
          }
        }
      } else {
        print('Failed to generate signed URLs: ${response.statusCode}');
        uploadStatusMessage.value = 'Failed. Try again.';
        ExceptionHandling().handleApiError(response, signedUrlApi);
      }
    } catch (e) {
      print('ERROR in uploadFilesWithSignedUrls: $e');
      uploadStatusMessage.value = 'Failed. Try again.';
      log(e.toString());
    } finally {
      // Reset progress tracking
      isUploadingFiles.value = false;
      currentUploadingFileName.value = '';
      uploadProgress.value = 0.0;

      if (uploadedKeys.isNotEmpty) {
        uploadStatusMessage.value = 'Complete';

        // Clear success message after a delay
        Future.delayed(Duration(seconds: 2), () {
          uploadStatusMessage.value = '';
        });
      }
    }

    return uploadedKeys;
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024)
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String _getContentType(String fileExtension) {
    switch (fileExtension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'txt':
        return 'text/plain';
      default:
        return 'application/octet-stream';
    }
  }

  // Helper function to check if upload is in progress (for hiding buttons)
  bool get shouldHideActionButtons => isUploadingFiles.value;

  // Helper function to get current total file size
  String get currentFilesSize {
    if (imageFileList.isEmpty) return '0 B';
    int totalSize = 0;
    for (File file in imageFileList) {
      totalSize += file.lengthSync();
    }
    return _formatFileSize(totalSize);
  }

  // Helper function to check if can add more files (under 75MB limit)
  bool get canAddMoreFiles {
    if (imageFileList.isEmpty) return true;
    int totalSize = 0;
    for (File file in imageFileList) {
      totalSize += file.lengthSync();
    }
    const int maxSizeInBytes = 75 * 1024 * 1024; // 75 MB
    return totalSize < maxSizeInBytes;
  }

  // Helper function to get upload progress text
  String get uploadProgressText {
    if (!isUploadingFiles.value) return '';

    if (uploadingFileIndex.value > 0) {
      int progressPercentage = uploadProgress.value.round();
      return 'Upload (${uploadingFileIndex.value}/${totalFilesToUpload.value}) $progressPercentage%';
    }

    return uploadStatusMessage.value;
  }

  Future<List<dynamic>> uploadImage(List<File> fileList, String taskId) async {
    var newApi = addStoreIdWithApi(EndPoints.fileUpload);
    List<dynamic> list = [];
    try {
      var headers = Globals.headers;
      var request = http.MultipartRequest('POST', Uri.parse(newApi));
      var mainbody = jsonEncode({
        "feature": "ISSUE",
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
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
    return list;
  }

  Future<void> getIssuesList() async {
    var newApi = addStoreIdWithApi(EndPoints.issueList);
    try {
      var response =
          await http.get(Uri.parse(newApi), headers: Globals.headersJson);
      print('newAPi ------------- ${Uri.parse(newApi)}');
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        issuesListData.value = IssueListModel.fromJson(data);
      } else {
        // TODO: Uncomment when authentication is ready
        // if (response.statusCode == 401 || response.statusCode == 403) {
        //   Validator.logoutUser();
        // }
        if (response.statusCode == 401 || response.statusCode == 403) {
          print('====== 401/403 ERROR in getIssuesList ====== ');
          print('API: $newApi');
          print('Status Code: ${response.statusCode}');
          print('Response: ${response.body}');
          print('Headers: ${Globals.headersJson}');
        }
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Rxn<StoreListResponse> storeListResponse = Rxn();

  Future<void> getStoreList() async {
    var newApi = addStoreIdWithApi(EndPoints.storeList);
    try {
      var response =
          await http.get(Uri.parse(newApi), headers: Globals.headersJson);

      print('storelist api ---------- ${Uri.parse(newApi)}');
      if (response.statusCode == 200) {
        storeListResponse.value =
            StoreListResponse.fromJson(jsonDecode(response.body));
      } else {
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> getStoreListEdit(dynamic listGet) async {
    var newApi = addStoreIdWithApi(EndPoints.storeList);
    try {
      var response =
          await http.get(Uri.parse(newApi), headers: Globals.headersJson);
      if (response.statusCode == 200) {
        storeListResponse.value =
            StoreListResponse.fromJson(jsonDecode(response.body));
        listGet();
      } else {
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Rxn<DeparmentListResponse> departmentListResponse = Rxn();

  Future<void> getDepartmentList() async {
    var newApi =
        addStoreIdWithApi("${EndPoints.departmentList}?is_head_office=1");
    print('department newApi========== ${newApi}');
    try {
      var response =
          await http.get(Uri.parse(newApi), headers: Globals.headersJson);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        departmentListResponse.value = DeparmentListResponse.fromJson(data);
        print(
            'check list ----------- ${departmentListResponse.value?.data?.data?.length}');
        update();
      } else {
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  var departmentDetailResponse = DepartmentDetailModel().obs;

  RxBool isHasYourSubDepartmentList = false.obs;
  RxBool isHasSubDepartmentList = false.obs;
  RxBool isHasSubHeadDepartmentList = false.obs;

  List<dynamic>? yourSubDepartmentList;
  List<dynamic>? subDepartmentList;
  List<dynamic>? subHeadDepartmentList;

  List<dynamic> subDeptBottomList = [];
  List<dynamic> yourSubDeptBottomList = [];

  Rx<String> selectedGroupVal = "".obs;
  Rx<String> selectedGroupNameVal = "".obs;

  setGroupIdVal(String groupId) {
    selectedGroupVal.value = groupId;
    subYourDepartmentSelectedID.value = groupId;
    update();
  }

  setGroupNameVal(String groupId) {
    selectedGroupNameVal.value = groupId;
    update();
  }

  Rx<String> subDepartmentSelectedID = "".obs;
  Rx<String> subYourDepartmentSelectedID = "".obs;
  Rx<String> selectedSubId = "".obs;
  Rx<String> selectedSubIdName = "".obs;

  setSubIdVal(String groupId) {
    selectedSubId.value = groupId;
    subDepartmentSelectedID.value = groupId;
    update();
  }

  setSubNameVal(String groupId) {
    selectedSubIdName.value = groupId;
    update();
  }

  Rx<String> selectedSubHeadId = "".obs;
  Rx<String> selectedSubHeadIdName = "".obs;

  setSubHeadIdVal(String groupId) {
    selectedSubHeadId.value = groupId;
    subDepartmentSelectedID.value = groupId;
    update();
  }

  setSubHeadNameVal(String groupId) {
    selectedSubHeadIdName.value = groupId;
    update();
  }

  Future<void> departmentDetailAPI(
      {String? deptId, String? type, bool? isHead}) async {
    return;
    subDepartmentList = [];
    yourSubDepartmentList = [];
    subHeadDepartmentList = [];
    subDeptBottomList = [];
    yourSubDeptBottomList = [];
    // isHasSubDepartmentList.value = false;
    // isHasYourSubDepartmentList.value = false;
    var bytes = utf8.encode(deptId!);
    var base64Str = base64.encode(bytes);
    try {
      var response = await http.get(
        Uri.parse(EndPoints.departmentDetail + base64Str),
        headers: Globals.headersJson,
      );
      print(
          'detail api-------------- ${EndPoints.departmentDetail + base64Str}');

      print(jsonDecode(response.body));

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        departmentDetailResponse.value = DepartmentDetailModel.fromJson(data);
        var subDeptList = jsonDecode(response.body)['data']['sub_department'];
        if (type == "yourSub") {
          yourSubDepartmentList = subDeptList;
          yourSubDeptBottomList = yourSubDepartmentList!;
          if (yourSubDepartmentList!.isNotEmpty) {
            isHasYourSubDepartmentList.value = true;
          }
          print(
              'yourSubDepartmentList= ${yourSubDepartmentList?.length}-- ${yourSubDepartmentList.runtimeType}-- ${yourSubDepartmentList}');
        } else if (type == "sub" && isHead == false) {
          isHasSubHeadDepartmentList.value = false;
          subDepartmentList = subDeptList;
          subDeptBottomList = subDepartmentList!;
          if (subDepartmentList!.isNotEmpty) {
            isHasSubDepartmentList.value = true;
            isHasSubHeadDepartmentList.value = false;
          }

          print(
              'subDepartmentList1= ${subDeptBottomList.length}-- ${subDeptBottomList.runtimeType}-- ${subDeptBottomList}');
          print(subDeptBottomList.isNotEmpty);
          print(isHasSubDepartmentList.value);
          update();
        } else if (type == "sub" && isHead == true) {
          isHasSubHeadDepartmentList.value = false;

          subHeadDepartmentList = subDeptList;
          subDeptBottomList = subHeadDepartmentList!;
          if (subHeadDepartmentList!.isNotEmpty) {
            isHasSubDepartmentList.value = false;
            isHasSubHeadDepartmentList.value = true;
            update();
          }
          print(
              'subDepartmentList2= ${subHeadDepartmentList?.length}-- ${subHeadDepartmentList.runtimeType}-- ${subHeadDepartmentList}');
        }

        print(
            'departmentDetailResponse.value-- ${departmentDetailResponse.value.data?.name}');

        update();
      } else {
        var newUrl = EndPoints.departmentDetail + base64Str;
        ExceptionHandling().handleApiError(response, newUrl);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> createIssue(
    int? userId,
    String storeId,
    String departmentId,
    String sourceStoreId,
    String sourceDepartmentId,
    String title,
    String description,
    String type,
    String? image, {
    String? yourSubDepartmentId,
    String? subDepartmentId,
  }) async {
    var newApi = addStoreIdWithApi(EndPoints.createIssue);
    try {
      print(newApi);
      print(jsonEncode({
        "assign_by_user_id": int.parse(Globals.userId),
        "assign_to_user_id": userId,
        "issue_type": type,
        "store_id": storeId,
        "department_id": departmentId,
        "your_store_id": sourceStoreId,
        "your_department_id": sourceDepartmentId,
        "your_sub_department_id": yourSubDepartmentId,
        "sub_department_id": subDepartmentId,
        "title": title,
        "description": description,
        "images": image
      }));
      print(Globals.headersJson);
      isLoading.value = true;
      var body = json.encode({
        "assign_by_user_id": int.parse(Globals.userId),
        "assign_to_user_id": userId,
        "issue_type": type,
        "store_id": storeId,
        "department_id": departmentId,
        "your_store_id": sourceStoreId,
        "your_department_id": sourceDepartmentId,
        "your_sub_department_id": yourSubDepartmentId,
        "sub_department_id": subDepartmentId,
        "title": title,
        "description": description,
        "images": image
      });

      print('body=================== ${body}');
      var response = await http.post(Uri.parse(newApi),
          headers: Globals.headersJson,
          body: json.encode({
            "assign_by_user_id": int.parse(Globals.userId),
            "assign_to_user_id": userId,
            "issue_type": type,
            "store_id": storeId,
            "department_id": departmentId,
            "your_store_id": sourceStoreId,
            "your_department_id": sourceDepartmentId,
            "your_sub_department_id": yourSubDepartmentId,
            "sub_department_id": subDepartmentId,
            "title": title,
            "description": description,
            "images": image
          }));
      if (response.statusCode == 200) {
        isLoading.value = false;
        imageFileList.value = [];
        Get.back();
        CustomToast.instance
            .showMsg(MyStrings.issueRaisedSuccessfully, isSuccess: true);
        getIssuesList();
      } else {
        isLoading.value = false;
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      isLoading.value = false;
      imageFileList.value = [];
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> updateIssue(
    String issueId,
    int? userId,
    String storeId,
    String departmentId,
    String sourceStoreId,
    String sourceDepartmentId,
    String title,
    String description,
    String type,
    String? image, {
    String? yourSubDepartmentId,
    String? subDepartmentId,
  }) async {
    try {
      var newApi = addStoreIdWithApi("${EndPoints.issueUpdate}$issueId");
      var body = json.encode({
        "assign_by_user_id": int.parse(Globals.userId),
        "assign_to_user_id": userId,
        "store_id": storeId,
        "department_id": departmentId,
        "your_store_id": sourceStoreId,
        "your_department_id": sourceDepartmentId,
        "title": title,
        "issue_type": type,
        "description": description,
        "status": "open",
        "images": image,
        "your_sub_department_id": yourSubDepartmentId,
        "sub_department_id": subDepartmentId,
      });

      print('update body-------------- ${body}');
      print('issuedetainewApil ========== ${newApi}');
      isLoading.value = true;
      var response = await http.post(Uri.parse(newApi),
          headers: Globals.headersJson, body: body);

      if (response.statusCode == 200) {
        isLoading.value = false;
        Get.back();
        imageFileList.value = [];
        getIssuesDetailRef(issueId);
        CustomToast.instance.showMsg(MyStrings.updateIssueSuccessfully);
      } else {
        isLoading.value = false;
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      isLoading.value = false;
      imageFileList.value = [];
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Rxn<IssueDetailModel> issueDetailResponse = Rxn();

  Future<void> getIssuesDetail(String issueId) async {
    var newApi = addStoreIdWithApi(EndPoints.issueDetail + issueId);
    print('issuedetail ========== ${EndPoints.issueDetail + issueId}');
    try {
      issueDetailResponse = Rxn();
      var response =
          await http.get(Uri.parse(newApi), headers: Globals.headersJson);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        issueDetailResponse.value = IssueDetailModel.fromJson(data);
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

  Future<void> getIssuesDetailRef(String issueId) async {
    var newApi = addStoreIdWithApi(EndPoints.issueDetail + issueId);
    try {
      var response =
          await http.get(Uri.parse(newApi), headers: Globals.headersJson);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        issueDetailResponse.value = IssueDetailModel.fromJson(data);
      } else {
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> commentCreate(
      List<File> fileList, String comment, String issueId) async {
    var newApi = addStoreIdWithApi(EndPoints.issueCommentCreate);
    try {
      isLoading.value = true;
      update();

      var commentAttach = null;

      // Use signed URL upload to get S3 keys only if there are files
      if (fileList.isNotEmpty) {
        print(
            '=========== Starting issue file upload with signed URLs ===========');
        List<String> uploadedKeys =
            await uploadFilesWithSignedUrls(fileList, issueId, Globals.userId);

        print('Upload result: $uploadedKeys');

        // If upload failed, return early
        if (uploadedKeys.isEmpty) {
          isLoading.value = false;
          update();
          CustomToast.instance.showMsg('File upload failed', isSuccess: false);
          return;
        }

        // Join keys with commas
        if (uploadedKeys.isNotEmpty) {
          commentAttach = uploadedKeys.join(",");
          print('Comment attachment keys: $commentAttach');
        }
      }

      var response = await http.post(Uri.parse(newApi),
          headers: Globals.headersJson,
          body: json.encode([
            {
              "uuid": Uuid().v1(),
              "user_id": Globals.userId,
              "task_id": issueId,
              "user_type": Globals.userType,
              "comment_title": "title",
              "comment_description": comment,
              "comment_attachment": commentAttach,
              "dateTime": DateTime.now().toString()
            }
          ]));
      if (response.statusCode == 200) {
        Get.back();
        isLoading.value = false;
        imageFileList.clear(); // Clear uploaded files
        update();
        CustomToast.instance
            .showMsg(MyStrings.commentAddedSuccessfully, isSuccess: true);
        getIssuesDetailRef(issueDetailResponse.value!.data!.id.toString());
      } else {
        isLoading.value = false;
        update();
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      isLoading.value = false;
      update();
      print('ERROR in commentCreate: $e');
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
    }
  }

  Future<void> commentUpdate(List<XFile> fileList, String commentId,
      String comment, String issueId) async {
    var newApi = addStoreIdWithApi(EndPoints.issueCommentUpdate);
    try {
      var commentAttach = "";
      for (int i = 0; i < fileList.length; i++) {
        commentAttach = commentAttach + fileList[i].name + ", ";
      }
      try {
        var response = await http.post(Uri.parse(newApi),
            headers: Globals.headersJson,
            body: json.encode({
              "comment_id": commentId,
              "user_id": Globals.userId,
              "task_id": issueId,
              "user_type": Globals.userType,
              "comment_title": comment,
              "comment_description": "description",
              "comment_attachment": commentAttach,
              "dateTime": DateTime.now().toString()
            }));
        if (response.statusCode == 200) {
          Get.back();
          imageFileList.clear();
          CustomToast.instance.showMsg(MyStrings.commentUpdatedSuccessfully);
        } else {
          ExceptionHandling().handleApiError(response, newApi);
        }
      } catch (e) {
        CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
        log(e.toString());
        rethrow;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> issueStatusChange(int assign_by_user_id, int assign_to_user_id,
      String status, int issue_id) async {
    var newApi = addStoreIdWithApi(EndPoints.issueStatusChange);
    try {
      isLoading.value = true;
      var body = {
        "assign_by_user_id": assign_by_user_id,
        "assign_to_user_id": assign_to_user_id,
        "status": status,
        "issue_id": issue_id
      };
      var response = await http.post(Uri.parse(newApi),
          headers: Globals.headersJson, body: json.encode(body));
      if (response.statusCode == 200) {
        isLoading.value = false;
        getIssuesDetailRef(issueDetailResponse.value!.data!.id.toString());
        CustomToast.instance
            .showMsg(MyStrings.issueStatusUpdatedSuccessfully, isSuccess: true);
      } else {
        isLoading.value = false;
        ExceptionHandling().handleApiError(response, newApi);
      }
    } catch (e) {
      isLoading.value = false;
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }
}
