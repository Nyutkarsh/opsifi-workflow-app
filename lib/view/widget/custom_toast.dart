import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomToast {
  static final CustomToast _singleton = CustomToast._internal();

  CustomToast._internal();

  static CustomToast get instance => _singleton;

  showMsg(String msg, {bool isSuccess = false}) {
    Get.showSnackbar(
      GetSnackBar(
        title: null,
        message: msg,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
        borderRadius: 8,
        margin: const EdgeInsets.only(top: 10, left: 5, right: 5),
        backgroundColor:
            isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        icon: isSuccess
            ? const Icon(Icons.check_circle, color: Colors.white, size: 28)
            : const Icon(Icons.error, color: Colors.white, size: 28),
      ),
    );
  }
}
