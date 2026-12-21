import 'package:opsifi_flutter/controller/login/login_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../utils/global.dart';
import '../../../../utils/images.dart';
import '../../../../utils/styles.dart';
import '../../../../utils/svg.dart';
import '../../../../utils/validator.dart';
import '../../../widget/custom_elevated_button.dart';
import '../../../widget/custom_text_form_field_with_label.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  var loginController = Get.find<LoginScreenController>();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    loginController.forgotUserName.clear();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginScreenController>(builder: (loginScreenController) {
      return Scaffold(
        body: SingleChildScrollView(
          child: Form(
            key: loginScreenController.forgotFormKey,
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    SizedBox(
                      height: 350,
                      child: Image.asset(
                        MyImages.loginBackground,
                        fit: BoxFit.fill,
                      ),
                    ),
                    Container(
                      height: 350.0,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                                color: AppColor.white.withOpacity(0.5),
                                blurRadius: 30.0,
                                spreadRadius: 20.0)
                          ],
                          gradient: LinearGradient(
                              begin: FractionalOffset.topCenter,
                              end: FractionalOffset.bottomCenter,
                              colors: [
                                AppColor.white.withOpacity(0.1),
                                AppColor.white,
                              ],
                              stops: const [
                                0.0,
                                1.0
                              ])),
                      child: Image.asset(
                        MyImages.opsifiLogo,
                        width: MediaQuery.of(context).size.width * 0.35,
                      ),
                    )
                  ],
                ),
                Container(
                  child: const Text(
                    "${MyStrings.forgotPassword}",
                    style: MyStyles.semiBold18,
                    textAlign: TextAlign.center,
                  ),
                ),
                Text(
                  Globals.loginType == "NORMAL"
                      ? "MANAGER/SUPERVISOR/STAFF"
                      : "EVENT PI USER",
                  style: MyStyles.semiBold18.copyWith(color: Colors.blue),
                  textAlign: TextAlign.center,
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: CustomTextFormFieldWithLabel(
                    controller: loginScreenController.forgotUserName,
                    label: MyStrings.username,
                    hintText: MyStrings.enterUserNameToGetOTP,
                    prefixSvg: MySvg.username,
                    focusNode: loginScreenController.forgotUserNameNode,
                    validator: (value) => Validator.validateNull(
                        MyStrings.enterUserNameToGetOTP, value),
                  ),
                ),
                Container(
                    width: double.infinity,
                    height: 50,
                    margin: const EdgeInsets.only(top: 35, left: 20, right: 20),
                    child: CustomElevatedButton(
                      text: MyStrings.sendOtp,
                      loading: loginScreenController.loading,
                      onPressed: () async {
                        if (loginScreenController.forgotFormKey.currentState!
                            .validate()) {
                          await loginScreenController.forgotPassword();

                          // Get.toNamed(AppRoutes.otpScreen);
                        }
                      },
                    )),
              ],
            ),
          ),
        ),
      );
    });
  }
}
