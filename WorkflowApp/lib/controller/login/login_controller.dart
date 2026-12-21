import 'dart:convert';
import 'dart:developer';

import 'package:app_settings/app_settings.dart';
import 'package:opsifi_flutter/model/response/login/auth_login_model.dart';
import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../view/widget/managerNotificationPopup/index.dart';

class LoginScreenController extends GetxController {
  // bool _isShowAlready = false;
  //
  // bool get isShowAlready => _isShowAlready;

  final loginFormKey = GlobalKey<FormState>();
  final forgotFormKey = GlobalKey<FormState>();
  final otpFormKey = GlobalKey<FormState>();

  var forgotUserName = TextEditingController();
  var forgotPasswordController = TextEditingController();
  var forgotOTPNumber = TextEditingController();
  var usernameController = TextEditingController();
  var passwordController = TextEditingController();

  final usernameFocus = FocusNode();
  final forgotUserNameNode = FocusNode();
  final passwordFocus = FocusNode();
  final forgotPasswordFocus = FocusNode();

  var loginResponse = LoginResponseModel();
  var authLoginResponse = AuthLoginResponseModel();

  var loading = false;

  setLogin() {}

  Future<void> login(Function onSuccess) async {
    // _isShowAlready = false;
    update();
    try {
      loading = true;
      update();

      // Call new auth login API for NORMAL login type
      if (Globals.loginType == "NORMAL") {
        print("=======auth login ${EndPoints.authLogin}");
        print("=======auth login body ${{
          "loginInput": usernameController.text,
          "password": passwordController.text,
        }}");

        var response = await http.post(
          Uri.parse(EndPoints.authLogin),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "loginInput": usernameController.text,
            "password": passwordController.text,
          }),
        );

        print("=======auth login response ${response.body}");

        if (response.statusCode == 200) {
          var data = jsonDecode(response.body);
          authLoginResponse = AuthLoginResponseModel.fromJson(data);

          // Store token and username temporarily
          Globals.token = authLoginResponse.token ?? "";
          Globals.userName = authLoginResponse.username ?? "";

          loading = false;
          update();

          // Navigate to loading screen for checkAppLogin
          onSuccess.call();
          return;
        } else {
          // Handle error response
          try {
            var errorData = json.decode(response.body);
            String errorMessage = errorData['message'] ?? response.body;
            CustomToast.instance.showMsg(errorMessage);
          } catch (e) {
            // If response body is plain text or parsing fails
            CustomToast.instance.showMsg(response.body.isNotEmpty
                ? response.body
                : 'Login failed. Please check your credentials.');
          }
          loading = false;
          update();
          return;
        }
      }

      // Old login flow for EVENT_PI_USER
      print("=======ritesg ${EndPoints.login}");
      print("=======ritesg ${{
        "email": usernameController.text,
        "password": passwordController.text,
        "login_type": Globals.loginType
      }}");
      var response = await http.post(Uri.parse(EndPoints.login), body: {
        "email": usernameController.text,
        "password": passwordController.text,
        "login_type": Globals.loginType
      });
      print("=======ritesg body ${response.body}");
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        loginResponse = LoginResponseModel.fromJson(data);
        Globals.isAuthor =
            loginResponse.data!.eventUserType.toString().toLowerCase() ==
                "author";
        Globals.token = loginResponse.data!.token ?? "";
        Globals.userName = loginResponse.data!.username ?? "";
        Globals.name = loginResponse.data!.name ?? "";
        Globals.imageLink = loginResponse.data!.image ?? "";
        Globals.userType = loginResponse.data!.userType ?? "";
        Globals.userId = loginResponse.data!.userId.toString() ?? "";

        Globals.headers = {
          'requesttoken': '12345678',
          'authorization': 'Bearer ${loginResponse.data!.token ?? ""}',
          'x-userdb': Globals.dbName,
        };
        Globals.headersJson = {
          'requesttoken': '12345678',
          'authorization': 'Bearer ${loginResponse.data!.token ?? ""}',
          'x-userdb': Globals.dbName,
          'Content-Type': 'application/json'
        };

        if (loginResponse.data!.storesAccess!.isNotEmpty) {
          if (Globals.storeId == 0 || Globals.storeName == "storeName") {
            Globals.storeName =
                loginResponse.data!.storesAccess![0].storeName ?? "";
            Globals.storeId = loginResponse.data!.storesAccess![0].id ?? 0;
            Globals.isPrimary =
                loginResponse.data!.storesAccess![0].isPrimary ?? true;
          } else {
            if (loginResponse.data!.storesAccess!
                .where((store) => store.id == Globals.storeId)
                .isEmpty) {
              Globals.storeName =
                  loginResponse.data!.storesAccess![0].storeName ?? "";
              Globals.storeId = loginResponse.data!.storesAccess![0].id ?? 0;
              Globals.isPrimary =
                  loginResponse.data!.storesAccess![0].isPrimary ?? true;
            }
          }
        }
        Globals.date = DateFormat('yyyy-MM-dd').format(DateTime.now());
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('loginData', jsonEncode(loginResponse.toJson()));
        onSuccess.call();
      } else {
        CustomToast.instance.showMsg(json.decode(response.body)['message']);
      }
      loading = false;
      update();
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      loading = false;
      update();
      rethrow;
    }
  }

  Future<void> forgotPassword() async {
    // _isShowAlready = false;
    update();
    try {
      loading = true;
      update();
      print("=======forgotPassword ${EndPoints.forgatepass}");
      print("=======body ${{
        "email": forgotUserName.text,
      }}");
      var response = await http.post(Uri.parse(EndPoints.forgatepass), body: {
        "email": forgotUserName.text,
      });
      print("=======response body ${response.body}");
      if (response.statusCode == 200) {
        print('ok');
        print(jsonDecode(response.body)['data']['user_id']);
        Get.offNamed(AppRoutes.otpScreen,
            arguments: jsonDecode(response.body)['data']['user_id']);
      } else {
        CustomToast.instance.showMsg(json.decode(response.body)['message']);
      }
      loading = false;
      update();
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      loading = false;
      update();
      rethrow;
    }
  }

  Future<void> resetPassword({Map? body}) async {
    // _isShowAlready = false;
    update();
    try {
      loading = true;
      update();
      var response =
          await http.post(Uri.parse(EndPoints.resetpassword), body: body);
      print("=======response body ${response.body}");
      if (response.statusCode == 200) {
        print('ok');
        Get.back();
        CustomToast.instance.showMsg(MyStrings.resetPasswordSuccessfully);
      } else {
        CustomToast.instance.showMsg(json.decode(response.body)['message']);
      }
      loading = false;
      update();
    } catch (e) {
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      loading = false;
      update();
      rethrow;
    }
  }

  // Future<void> resetPassword({String? otp, String? password}) async {
  //   // _isShowAlready = false;
  //   update();
  //   try {
  //     loading = true;
  //     update();
  //       var response = await http.post(Uri.parse(EndPoints.resetpassword), body: {
  //        "user_id": Globals.userId,
  //        "otp": otp,
  //        "password": password,
  //     });
  //     print("=======body ${({
  //       "user_id": Globals.userId,
  //       "otp": otp,
  //       "password": password,
  //     })}");
  //
  //     print("=======response body ${response.body}");
  //     if (response.statusCode == 200) {
  //       print('ok');
  //       // Get.toNamed(AppRoutes.);
  //     } else {
  //       CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
  //     }
  //     loading = false;
  //     update();
  //   } catch (e) {
  //     CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
  //     log(e.toString());
  //     loading = false;
  //     update();
  //     rethrow;
  //   }
  // }

  TargetPlatform? platform;

  openNotificationSettings() async {
    Get.back();
    await AppSettings.openAppSettings(type: AppSettingsType.notification);
    update();
  }

  Future<void> getManageNotificationPopup(BuildContext context) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      const String key = MyStrings.isShowedPopup;
      prefs.setBool(key, true);
      update();
      // showTwoButtonDialog(context, onTapYes: openNotificationSettings);
    } on Exception catch (ex) {}
  }

  Future<void> _checkFirstInstall(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isShowAlready = prefs.getBool(MyStrings.isShowedPopup);
    // if (isShowAlready == null || isShowAlready == false) {
    //   showTwoButtonDialog(context, onTapYes: openNotificationSettings);
    //   await prefs.setBool(MyStrings.isShowedPopup, true);
    // }
  }

  setAlreadyShowPopup(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isLoggedIn = await prefs.getBool(MyStrings.isShowedPopup);
    if (isLoggedIn == false || isLoggedIn == null) {
      const String key = MyStrings.isShowedPopup;
      prefs.setBool(key, true);
      getManageNotificationPopup(context);
    } else {
      const String key = MyStrings.isShowedPopup;
      prefs.setBool(key, true);
    }
    update();
  }
}
