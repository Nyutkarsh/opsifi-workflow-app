import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:opsifi_flutter/model/response/home/version_model.dart';
import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class CommonController extends GetxController {
  RxList<XFile> imageFileList = <XFile>[].obs;

  Future<void> selectImages() async {
    final ImagePicker imagePicker = ImagePicker();
    final List<XFile> selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages.isNotEmpty) {
      imageFileList.addAll(selectedImages);
    }
    log("Image List Length:${imageFileList.length}");
  }

  Future<void> uploadImage(List<XFile> fileList) async {
    try {
      var headers = Globals.headers;
      var request =
          http.MultipartRequest('POST', Uri.parse(EndPoints.fileUpload));
      request.fields.addAll({
        'metaData':
            ' {"feature" : "TASK","uniqueID" : "uiweyiouwhc","fileType": "TASK_COMMENT_IMAGE" }'
      });
      for (int i = 0; i < fileList.length; i++) {
        request.files
            .add(await http.MultipartFile.fromPath('files', fileList[i].path));
      }
      request.headers.addAll(headers);

      http.StreamedResponse streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        log("Done");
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

  var savedDir = "";
  Rxn<VersionDetailModel> versionResponse = Rxn();
  TargetPlatform? platform;
  String? _localPath;
  bool? _permissionReady = false;
  RxBool isDownload = false.obs;
  RxString percentage = "".obs;

  Future<bool> _checkPermission() async {
    if (platform == TargetPlatform.android) {
      final status = await Permission.storage.status;
      if (status != PermissionStatus.granted) {
        final result = await Permission.storage.request();
        if (result == PermissionStatus.granted) {
          return true;
        }
      } else {
        return true;
      }
    } else {
      return true;
    }
    return false;
  }

  Future<void> _prepareSaveDir() async {
    _localPath = (await _findLocalPath())!;
    final savedDir = Directory(_localPath!);
    bool hasExisted = await savedDir.exists();
    if (!hasExisted) {
      savedDir.create();
    }
  }

  Future<String?> _findLocalPath() async {
    if (platform == TargetPlatform.android) {
      return "/download/";
    } else {
      var directory = await getApplicationDocumentsDirectory();
      return directory.path + Platform.pathSeparator + 'Download';
    }
  }

  void showDownloadProgress(received, total) {
    if (total != -1) {
      percentage.value = (received / total * 100).toStringAsFixed(0);
    }
  }

  Future<void> updatePopup(BuildContext context) async {
    try {
      // return;
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      getApplicationSupportDirectory().then((value) => savedDir = value.path);
      String version = packageInfo.version;
      var response = await http.get(Uri.parse(EndPoints.checkAppVersion),
          headers: Globals.headers);
      // version = "1.0.2";
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        print("event checkAppVersion ${response.body}");
        versionResponse.value = VersionDetailModel.fromJson(data);
        print(
            "event checkAppVersion ${versionResponse.value!.data!.version_number} ${version} ${versionResponse.value!.data!.version_number != version}");
        if (versionResponse.value!.data!.version_number != version) {
          showDialog(
              context: navigator!.context,
              builder: (context) {
                return Dialog(
                  child: Container(
                    height: 232,
                    padding: const EdgeInsets.all(20),
                    child: Column(children: [
                      const SizedBox(
                        height: 15,
                      ),
                      Text(
                        MyStrings.newVersion +
                            versionResponse.value!.data!.version_number!,
                        style: MyStyles.semiBold16.copyWith(
                            color: AppColor.titleText,
                            fontWeight: FontWeight.w700,
                            height: 1),
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Text(
                        MyStrings.updateString,
                        textAlign: TextAlign.center,
                        style: MyStyles.normal16.copyWith(
                            color: AppColor.titleText,
                            fontWeight: FontWeight.w200,
                            height: 1),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        MyStrings.currentVersion + version,
                        style: MyStyles.normal16.copyWith(
                            color: AppColor.titleText,
                            fontWeight: FontWeight.w700,
                            height: 1),
                      ),
                      Container(
                        width: double.infinity,
                        height: 48,
                        margin: const EdgeInsets.only(top: 20),
                        child: Obx(() {
                          return CustomElevatedButton(
                              text: MyStrings.updateApp,
                              loading: false,
                              isShowPercentage: isDownload.value,
                              percentageInDouble:
                                  double.tryParse(percentage.value),
                              onPressed: () async {
                                if (isDownload.value) {
                                  return;
                                }
                                final Uri url = Uri.parse(versionResponse
                                    .value!.data!.file_path
                                    .toString());
                                _permissionReady = await _checkPermission();
                                if (_permissionReady!) {
                                  await _prepareSaveDir();
                                  isDownload.value = true;
                                  try {
                                    await Dio().download(
                                      url.toString(),
                                      "${_localPath!}/${url.toString().split('/').last}",
                                      onReceiveProgress: showDownloadProgress,
                                      options: Options(
                                          responseType: ResponseType.bytes,
                                          followRedirects: false,
                                          validateStatus: (status) {
                                            return status! < 500;
                                          }),
                                    );
                                    isDownload.value = false;
                                    print(
                                        "asdasd ========  ${_localPath!}/${url.toString().split('/').last}");
                                    OpenFilex.open(
                                        "${_localPath!}/${url.toString().split('/').last}");
                                  } catch (e) {
                                    print("error shoe ${e}");
                                    isDownload.value = false;
                                  }
                                }
                              });
                        }),
                      )
                    ]),
                  ),
                );
              });
        }
      } else {
        // ExceptionHandling().handleError(
        //     response.statusCode, json.decode(response.body)['message']);
        // update();
      }
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  Future<void> selectStore(BuildContext context,
      List<StoresAccess> storesAccess, Function onSuccess) async {
    showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (context) {
          return Dialog(
            backgroundColor: AppColor.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Select Facility".toString(),
                        style: MyStyles.semiBold18
                            .copyWith(color: AppColor.titleText),
                      ),
                    ],
                  ),
                  ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: storesAccess.length,
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () {
                            Get.back();
                            // Globals.token = loginScreenController.loginResponse.data!.token ?? "";
                            // Globals.userName = loginScreenController.loginResponse.data!.username ?? "";
                            // Globals.userType = loginScreenController.loginResponse.data!.userType ?? "";
                            print(
                                "stoers ${storesAccess[index].id} ${storesAccess[index].storeName}");
                            Globals.storeId = storesAccess[index].id ?? 0;
                            Globals.storeName =
                                storesAccess[index].storeName ?? "";
                            Globals.isPrimary =
                                storesAccess[index].isPrimary ?? true;
                            onSuccess();
                          },
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: Column(
                              children: [
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    storesAccess[index].storeName.toString(),
                                    style: MyStyles.semiBold14
                                        .copyWith(color: AppColor.titleText),
                                  ),
                                ),
                                Divider(
                                  color: AppColor.grey.withOpacity(0.5),
                                  height: 0,
                                )
                              ],
                            ),
                          ),
                        );
                      })
                ],
              ),
            ),
          );
        });
  }
}
