import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';

class Globals {
  static String userName = "userName";
  static String userId = "6";
  static String userType = "userType";
  static String role = "unknown user";
  static bool isAuthor = false;
  static String storeName = "storeName";
  static String zoneName = "zoneName";
  static String loginType = "NORMAL";
  static String baseUrl = EndPoints.baseUrl;
  static String accessToken = token;
  static String token =
      "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjo1LCJlbWFpbCI6ImpvaG5AbWFpbGluYXRvci5jb20iLCJ1c2VybmFtZSI6bnVsbCwibmFtZSI6IkpvaG4iLCJwaG9uZV9jb2RlIjoxLCJtb2JpbGUiOjQ1Njc4NjUsInVzZXJfdHlwZSI6Im1hbmFnZXIiLCJpbWFnZSI6bnVsbCwiaWF0IjoxNzIxODE2MDk5LCJleHAiOjE3NTMzNTIwOTksImF1ZCI6IiIsImlzcyI6IiE2MTJmQTk0QDlwIiwic3ViIjoiIn0.TWVjcPB7CRAAXoGqcIZOC4wQFovNCROKKB_64HvPWXU";
  static String dbName = "";
  static String tenantId = "";
  static int storeId = 0;
  static bool isPrimary = false;
  static int zoneId = 0;
  static String date = '';
  static List<StoresAccess> storeList = [];
  static String name = "";
  static String imageLink = "";
  static String email = "userName";
  static String mobile = "userName";

  static Map<String, String> headersJson = {
    'requesttoken': '12345678',
    'authorization': 'Bearer $token',
    'x-userdb': dbName,
    'Content-Type': 'application/json'
  };

  static Map<String, String> headers = {
    'requesttoken': '12345678',
    'authorization': 'Bearer $token',
    'x-userdb': dbName,
  };
}
