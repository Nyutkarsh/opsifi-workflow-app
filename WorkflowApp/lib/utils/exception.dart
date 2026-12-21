import 'dart:convert';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:http/http.dart' as http;

class ExceptionHandling {
  void handleError(int statusCode, String message) {
    print('====== SHOWING ALERT TO USER ======');
    print('Status Code: $statusCode');
    print('Alert Message: $message');
    print('===================================');
    if (message.isEmpty) {
      return;
    }
    if (statusCode == 403) {
      CustomToast.instance.showMsg(message);
    } else {
      CustomToast.instance.showMsg(message);
    }
  }

  /// Handles API errors with logging and safe JSON parsing
  void handleApiError(http.Response response, String apiUrl) {
    print('====== API ERROR ======');
    print('API: $apiUrl');
    print('Status: ${response.statusCode}');
    print('Response: ${response.body}');

    var errorMessage = '';
    if (response.body.isNotEmpty) {
      try {
        var decoded = json.decode(response.body);
        errorMessage = decoded['message'] ?? errorMessage;
      } catch (e) {
        print('JSON Decode Error: $e');
        errorMessage = response.body;
      }
    } else {
      print('Response body is empty!');
    }

    handleError(response.statusCode, errorMessage);
  }
}
