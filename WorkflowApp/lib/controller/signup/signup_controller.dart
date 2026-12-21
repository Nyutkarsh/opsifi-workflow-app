import 'dart:convert';
import 'dart:developer';

import 'package:opsifi_flutter/model/request/signup/signup_request_model.dart';
import 'package:opsifi_flutter/model/response/signup/signup_response_model.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/view/widget/custom_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class SignupController extends GetxController {
  final signupFormKey = GlobalKey<FormState>();

  // Stepper
  var currentStep = 0;

  // Text Controllers for all fields
  var businessNameController = TextEditingController();
  var businessAddressController = TextEditingController();
  var usernameController = TextEditingController();
  var passwordController = TextEditingController();
  var confirmPasswordController = TextEditingController();
  var userEmailController = TextEditingController();
  var userMobileController = TextEditingController();

  // Focus Nodes
  final businessNameFocus = FocusNode();
  final businessAddressFocus = FocusNode();
  final usernameFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();
  final userEmailFocus = FocusNode();
  final userMobileFocus = FocusNode();

  // Dropdown values
  String? selectedBusinessType;
  String? selectedBusinessSubType;
  String? selectedBusinessCountry;

  // Password visibility
  var obscurePassword = true;
  var obscureConfirmPassword = true;

  var loading = false;
  var signupResponse = SignupResponseModel();

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    update();
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword = !obscureConfirmPassword;
    update();
  }

  void setBusinessType(String? value) {
    selectedBusinessType = value;
    update();
  }

  void setBusinessSubType(String? value) {
    selectedBusinessSubType = value;
    update();
  }

  void setBusinessCountry(String? value) {
    selectedBusinessCountry = value;
    update();
  }

  Future<void> signup(Function onSuccess) async {
    try {
      loading = true;
      update();

      final requestModel = SignupRequestModel(
        businessName: businessNameController.text,
        businessAddress: businessAddressController.text,
        businessType: selectedBusinessType,
        businessSubType: selectedBusinessSubType,
        businessCountry: selectedBusinessCountry,
        username: usernameController.text,
        password: passwordController.text,
        userEmail: userEmailController.text,
        userMobile: userMobileController.text,
        userType: "ADMIN",
      );

      print("=======signup ${EndPoints.signup}");
      print("=======signup body ${jsonEncode(requestModel.toJson())}");

      var response = await http.post(
        Uri.parse(EndPoints.signup),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestModel.toJson()),
      );

      print("=======signup response ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        var data = jsonDecode(response.body);
        signupResponse = SignupResponseModel.fromJson(data);

        CustomToast.instance.showMsg(
          signupResponse.message ?? "Account created successfully!",
          isSuccess: true,
        );

        // Clear all fields
        clearFields();

        onSuccess.call();
      } else {
        var errorData = jsonDecode(response.body);
        CustomToast.instance.showMsg(
          errorData['message'] ?? "Signup failed. Please try again.",
        );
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

  void clearFields() {
    businessNameController.clear();
    businessAddressController.clear();
    usernameController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    userEmailController.clear();
    userMobileController.clear();
    selectedBusinessType = null;
    selectedBusinessSubType = null;
    selectedBusinessCountry = null;
    currentStep = 0;
    update();
  }

  void nextStep() {
    if (currentStep < 2) {
      currentStep++;
      update();
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      currentStep--;
      update();
    }
  }

  void goToStep(int step) {
    currentStep = step;
    update();
  }

  bool validateCurrentStep() {
    switch (currentStep) {
      case 0: // User Information
        if (usernameController.text.isEmpty ||
            userEmailController.text.isEmpty ||
            userMobileController.text.isEmpty) {
          return false;
        }
        return true;
      case 1: // Business Information
        if (businessNameController.text.isEmpty ||
            businessAddressController.text.isEmpty ||
            selectedBusinessType == null ||
            selectedBusinessSubType == null ||
            selectedBusinessCountry == null) {
          return false;
        }
        return true;
      case 2: // Password
        if (passwordController.text.isEmpty ||
            confirmPasswordController.text.isEmpty) {
          return false;
        }
        return true;
      default:
        return false;
    }
  }

  @override
  void onClose() {
    businessNameController.dispose();
    businessAddressController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    userEmailController.dispose();
    userMobileController.dispose();
    businessNameFocus.dispose();
    businessAddressFocus.dispose();
    usernameFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
    userEmailFocus.dispose();
    userMobileFocus.dispose();
    super.onClose();
  }
}
