import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:opsifi_flutter/model/response/home/home_model.dart';
import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/commonfunction.dart';
import 'package:opsifi_flutter/utils/exception.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:intl/intl.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../model/response/zones/zonesStoreDetailsModelClass.dart';

class HomeScreenController extends GetxController {
  // late TabController tabController;

  List<DateTime> currentWeek = [];
  Rxn<DateTime> currentDate = Rxn();
  Rxn<File> imagefile = Rxn();

  Future<void> pickImage() async {
    final ImagePicker imagePicker = ImagePicker();
    final XFile? selectedImages =
        (await imagePicker.pickImage(source: ImageSource.gallery));
    imagefile.value = File(selectedImages!.path);
    await uploadImage(imagefile.value!);
  }

  Future<List<dynamic>> uploadImage(File fileProfile) async {
    var newApi = addStoreIdWithApi(EndPoints.profileUpload);
    List<dynamic> list = [];
    try {
      var headers = Globals.headers;
      var request = http.MultipartRequest('POST', Uri.parse(newApi));
      var mainbody = jsonEncode({
        "feature": "PROFILE",
        "uniqueID": "${Uuid().v1()}",
      });
      request.fields.addAll({'metaData': mainbody});
      request.files
          .add(await http.MultipartFile.fromPath('image', fileProfile.path));
      request.headers.addAll(headers);

      http.StreamedResponse streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        CustomToast.instance.showMsg(json.decode(response.body)["message"]);
        // list = json.decode(response.body)["data"];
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

  void getWeekData() {
    currentDate.value = DateTime.now();
    DateTime firstDay =
        DateTime.now().subtract(Duration(days: DateTime.now().weekday));
    currentWeek = List.generate(7, (index) {
      firstDay =
          (index != 0) ? firstDay.add(const Duration(days: 1)) : firstDay;
      return firstDay;
    });
  }

  Rxn<HomeResponseModel> homeResponse = Rxn();
  var userDetailsResponse = LoginResponseModel();

  Future<void> getHomeData() async {
    var newApi = addStoreIdWithApi(EndPoints.home);

    try {
      var response = await http.post(Uri.parse(newApi),
          body: {
            "store_id": Globals.storeId.toString(),
            "date": Globals.date.isEmpty
                ? DateFormat('yyyy-MM-dd').format(DateTime.now())
                : Globals.date
          },
          headers: Globals.headers);
      print('newapi-------------- ${Uri.parse(newApi)}');
      print('store_id: ${Globals.storeId}');
      print(
          'date: ${Globals.date.isEmpty ? DateFormat('yyyy-MM-dd').format(DateTime.now()) : Globals.date}');
      print('body    ${response.body}');
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        homeResponse.value = HomeResponseModel.fromJson(data);
      } else {
        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      print(e);
      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }

  Future<void> getUserDetails() async {
    var newApi = addStoreIdWithApi(EndPoints.userDetails);
    // try {
    var response = await http.get(Uri.parse(newApi), headers: Globals.headers);
    print('====== newApi  ====== userDetailsuserDetailsuserDetails');
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      print('====== newApi  ======${response.body}');
      userDetailsResponse = LoginResponseModel.fromJson(data);
      Globals.userName = userDetailsResponse.data!.username ?? "";
      Globals.name = userDetailsResponse.data!.name ?? "";
      Globals.imageLink = userDetailsResponse.data!.image ?? "";
      Globals.userId = userDetailsResponse.data!.userId.toString() ?? "";
      Globals.email = userDetailsResponse.data!.email ?? "";
      Globals.userType = userDetailsResponse.data!.userType ?? "";
      Globals.mobile = userDetailsResponse.data!.mobile.toString() ?? "";
      Globals.role = (userDetailsResponse.data!.role != null &&
              userDetailsResponse.data!.role!.isNotEmpty)
          ? userDetailsResponse.data!.role!
          : "unknown user";
      print('====== userTypeuserType  ======${Globals.userType}');
      if (userDetailsResponse.data!.storesAccess!.isNotEmpty) {
        print('====== inside the array   ======${Globals.userType}');
        if (Globals.storeId == 0 || Globals.storeName == "storeName") {
          print('====== inside the first array 12   ======${Globals.userType}');
          Globals.storeName =
              userDetailsResponse.data!.storesAccess![0].storeName ?? "";
          Globals.storeId = userDetailsResponse.data!.storesAccess![0].id ?? 0;
          Globals.isPrimary =
              userDetailsResponse.data!.storesAccess![0].isPrimary ?? true;
        } else {
          // if (userDetailsResponse.data!.storesAccess!
          //     .where((store) => store.id == Globals.storeId)
          //     .isEmpty) {
          print('====== inside the first array 22   ======${Globals.userType}');
          Globals.storeName =
              userDetailsResponse.data!.storesAccess![0].storeName ?? "";
          Globals.storeId = userDetailsResponse.data!.storesAccess![0].id ?? 0;
          Globals.isPrimary =
              userDetailsResponse.data!.storesAccess![0].isPrimary ?? true;
          getHomeData();
          // }
        }
      }
      print('====== inside the storeId storeId  ======${Globals.storeId}');
      Globals.storeList = List<StoresAccess>.from(userDetailsResponse
          .data!.storesAccess!
          .map((x) => StoresAccess.fromJson(x.toJson())));
    } else {
      if (response.statusCode == 401 || response.statusCode == 403) {
        print('====== 401/403 ERROR in getUserDetails ====== ');
        print('API: $newApi');
        print('Status Code: ${response.statusCode}');
        print('Response: ${response.body}');
        print('Headers: ${Globals.headers}');
        // TODO: Uncomment when authentication is ready
        Validator.logoutUser();
      }
      var errorMessage = 'Request failed';
      if (response.body.isNotEmpty) {
        try {
          errorMessage = json.decode(response.body)['message'] ?? errorMessage;
        } catch (e) {
          errorMessage = response.body;
        }
      }
      // ExceptionHandling().handleError(response.statusCode, errorMessage);
    }
  }

  RxBool isSelectZone = false.obs;

  Rxn<ZoneStoreDetailModelClass> issueStoreDetailModelClass = Rxn();
  RxBool isZoneStoreLoading = false.obs;

  Future<void> getZoneDetails(
    String zoneId,
  ) async {
    try {
      isZoneStoreLoading.value = true;
      // taskDetailResponse = TaskDetailModel().obs;
      var newUrl = addStoreIdWithApi(EndPoints.zoneDetail + zoneId);
      print('getZoneDetails ====================== ${newUrl}');
      print('Globals.headers ====================== ${Globals.headers}');
      var response =
          await http.get(Uri.parse(newUrl), headers: Globals.headers);
      print(newUrl);
      log(response.body);
      if (response.statusCode == 200) {
        isZoneStoreLoading.value = false;

        var data = jsonDecode(response.body);
        issueStoreDetailModelClass.value =
            ZoneStoreDetailModelClass.fromJson(data);

        print(
            'issueStoreDetail============= ${issueStoreDetailModelClass.value?.data?[0].store}');
        print(
            'issueStoreDetail====grid===== ${issueStoreDetailModelClass.value?.data?[0].grid}');
        update();
        if (data['data'] == null) {
          await CustomToast.instance.showMsg(MyStrings.taskNotFound);
          return;
        }

        return;
      } else {
        isZoneStoreLoading.value = false;

        ExceptionHandling().handleError(
            response.statusCode, json.decode(response.body)['message']);
      }
    } catch (e) {
      isZoneStoreLoading.value = false;

      // CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      rethrow;
    }
  }
}
