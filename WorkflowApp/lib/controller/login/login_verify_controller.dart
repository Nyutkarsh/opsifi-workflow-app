import 'dart:convert';
import 'dart:developer';

import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/service/firebase_messaging_service.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginVerifyController extends GetxController {
  var loginResponse = LoginResponseModel();
  var loading = false;
  var errorMessage = '';

  @override
  void onInit() {
    super.onInit();
    // Call checkAppLogin when controller initializes
    checkAppLogin();
  }

  Future<void> checkAppLogin() async {
    try {
      loading = true;
      errorMessage = '';
      update();

      print("=======checkAppLogin ${EndPoints.checkAppLogin}");
      print("=======checkAppLogin body ${{
        "username": Globals.userName,
      }}");
      print("=======checkAppLogin token ${Globals.token}");

      var response = await http.post(
        Uri.parse(EndPoints.checkAppLogin),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${Globals.token}',
        },
        body: jsonEncode({
          "username": Globals.userName,
        }),
      );

      print("=======checkAppLogin response ${response.body}");

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        print("=======checkAppLogin success data: $responseData");

        var data = responseData['data'];

        // Store db_name and tenant_id in Globals
        Globals.dbName = data['db_name'] ?? "";
        Globals.tenantId = data['tenant_id'] ?? "";
        Globals.role = data['role'] ?? "";
        Globals.userId = data['user_id'] ?? "";

        print("=======Stored db_name: ${Globals.dbName}");
        print("=======Stored tenant_id: ${Globals.tenantId}");

        // Update headers with new values
        Globals.headers = {
          'requesttoken': '12345678',
          'authorization': 'Bearer ${Globals.token}',
          'x-userdb': Globals.dbName,
          'x-userid': Globals.userId,
          'x-role': Globals.role,
        };
        Globals.headersJson = {
          'requesttoken': '12345678',
          'authorization': 'Bearer ${Globals.token}',
          'x-userdb': Globals.dbName,
          'Content-Type': 'application/json',
          'x-userid': Globals.userId,
          'x-role': Globals.role,
        };

        // Save to SharedPreferences
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', Globals.token);
        await prefs.setString('db_name', Globals.dbName);
        await prefs.setString('tenant_id', Globals.tenantId);
        await prefs.setString('username', Globals.userName);
        await prefs.setString('role', Globals.role);
        await prefs.setString('userId', Globals.userId);

        // Subscribe to Firebase Cloud Messaging topics
        await _subscribeToFCMTopics();

        loading = false;
        update();
        // Navigate to dashboard
        await Future.delayed(const Duration(milliseconds: 500));
        Get.offAllNamed(AppRoutes.mainScreen);
      } else {
        errorMessage =
            json.decode(response.body)['message'] ?? 'Verification failed';
        CustomToast.instance.showMsg(errorMessage);
        loading = false;
        update();

        // Navigate back to login on failure
        await Future.delayed(const Duration(seconds: 2));
        Get.offAllNamed(AppRoutes.loginTypeScreen);
      }
    } catch (e) {
      errorMessage = MyStrings.somethingWentWrong;
      CustomToast.instance.showMsg(MyStrings.somethingWentWrong);
      log(e.toString());
      loading = false;
      update();

      // Navigate back to login on error
      await Future.delayed(const Duration(seconds: 2));
      Get.offAllNamed(AppRoutes.loginTypeScreen);
    }
  }

  void navigateToNextScreen() {
    print(
        'store- storesAccess---------------- ${loginResponse.data!.storesAccess}');

    if (loginResponse.data!.storesAccess!.length > 1 &&
        !loginResponse.data!.multiZone!) {
      // Multiple stores, show store selector
      Get.offAllNamed(AppRoutes.mainScreen);
    } else if (loginResponse.data!.storesAccess!.length > 1 &&
        loginResponse.data!.multiZone!) {
      if (loginResponse.data!.storesAccess!.isNotEmpty) {
        Globals.storeId = loginResponse.data!.storesAccess![0].id ?? 0;
        Globals.storeName =
            loginResponse.data!.storesAccess![0].storeName ?? "";
        Globals.isPrimary =
            loginResponse.data!.storesAccess![0].isPrimary ?? true;
        Globals.storeList = loginResponse.data!.storesAccess!;
      } else {
        Globals.storeId = 0;
        Globals.storeName = "storeName";
        Globals.storeList = [];
        Globals.isPrimary = false;
      }
      Get.offAllNamed(AppRoutes.mainScreen);
    } else {
      if (loginResponse.data!.storesAccess!.isNotEmpty) {
        Globals.storeId = loginResponse.data!.storesAccess![0].id ?? 0;
        Globals.storeName =
            loginResponse.data!.storesAccess![0].storeName ?? "";
        Globals.isPrimary =
            loginResponse.data!.storesAccess![0].isPrimary ?? true;
        Globals.storeList = loginResponse.data!.storesAccess!;
      } else {
        Globals.storeId = 0;
        Globals.storeName = "storeName";
        Globals.storeList = [];
        Globals.isPrimary = false;
      }
      Get.offAllNamed(AppRoutes.mainScreen);
    }
  }

  Future<void> _subscribeToFCMTopics() async {
    try {
      // Skip topic subscription on web
      if (kIsWeb) {
        print('🌐 Running on Web - Skipping FCM topic subscription');
        return;
      }

      // Use the new Firebase messaging service
      await FirebaseMessagingService().subscribeToTopics(
        tenantId: Globals.tenantId,
        userId: Globals.userId,
      );
    } catch (e) {
      print('❌ Error in FCM topic subscription process: $e');

      // Handle specific Firebase errors
      if (e.toString().contains('SERVICE_NOT_AVAILABLE')) {
        print(
            '🔧 Google Play Services not available. FCM notifications will not work.');
        print(
            '💡 This is common on emulators or devices without Google Play Services.');
      } else if (e.toString().contains('NETWORK_ERROR')) {
        print('🌐 Network error. Check internet connectivity.');
      } else if (e.toString().contains('INVALID_PARAMETERS')) {
        print('⚙️ Invalid Firebase configuration. Check your setup.');
      }

      // Don't throw the error to prevent app crash
      // The app should continue working without FCM notifications
    }
  }
}
