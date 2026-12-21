import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../controller/login/login_controller.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/global.dart';
import '../../../../utils/images.dart';
import '../../../../utils/strings.dart';
import '../../../../utils/styles.dart';
import '../../../../utils/svg.dart';
import '../../../../utils/validator.dart';
import '../../../widget/custom_elevated_button.dart';
import '../../../widget/custom_text_form_field_with_label.dart';
import '../../../widget/custom_toast.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String currentOTP = "";
  var loginController = Get.find<LoginScreenController>();

  void verifyOTP() {
    if (currentOTP.length == 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("OTP Verified Successfully!")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Invalid OTP. Enter 6 digits.")),
      );
    }
  }

  var argument;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (Get.arguments != null) {
      argument = Get.arguments;
    }
    loginController = Get.find<LoginScreenController>();
  }

  TextEditingController forgotOTPNumber = TextEditingController();
  TextEditingController password = TextEditingController();
  final otpFormKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginScreenController>(builder: (loginScreenController) {
      return Scaffold(
        body: Form(
          key: otpFormKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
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
                    "${MyStrings.enterOTP}",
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
                SizedBox(
                  height: 10,
                ),
                Container(
                    margin: EdgeInsets.symmetric(horizontal: 30),
                    alignment: Alignment.topLeft,
                    child: Text(
                      'Enter OTP',
                      style: MyStyles.semiBold16.copyWith(height: 2.5),
                    )),
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: Get.width * 0.1, vertical: 5),
                  child: PinCodeTextField(
                    controller: forgotOTPNumber,
                    appContext: context,
                    validator: (value) =>
                        Validator.validateNull(MyStrings.enterOTP, value),
                    length: 4,
                    keyboardType: TextInputType.number,
                    onChanged: (value) => setState(() => currentOTP = value),
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      activeColor: Theme.of(context).primaryColor,
                      inactiveColor: Theme.of(context).hintColor,
                      borderRadius: BorderRadius.circular(5),
                      fieldHeight: 50,
                      fieldWidth: 50,
                      activeFillColor: Colors.white,
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 30),
                  child: CustomTextFormFieldWithLabel(
                    controller: password,
                    label: MyStrings.password,
                    hintText: MyStrings.password,
                    isPassword: true,
                    prefixSvg: MySvg.password,
                    focusNode: loginScreenController.forgotPasswordFocus,
                    validator: (value) => Validator.validatePassword(value),
                  ),
                ),
                Container(
                    width: double.infinity,
                    height: 50,
                    margin: const EdgeInsets.only(top: 35, left: 20, right: 20),
                    child: CustomElevatedButton(
                      text: MyStrings.submit,
                      loading: loginScreenController.loading,
                      onPressed: () async {
                        if (forgotOTPNumber.text.length < 4) {
                          CustomToast.instance.showMsg("enter otp");
                          return;
                        }
                        if (argument != null) {
                          var body = {
                            "user_id": argument.toString(),
                            "otp": forgotOTPNumber.text,
                            "password": password.text,
                          };
                          print("=BODY==================");
                          print(body);
                          if (loginScreenController.loading) {
                            return;
                          }
                          if (otpFormKey.currentState!.validate()) {
                            await loginScreenController.resetPassword(
                              body: body,
                            );
                            //
                            //   Get.toNamed(AppRoutes.otpScreen);
                          }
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
