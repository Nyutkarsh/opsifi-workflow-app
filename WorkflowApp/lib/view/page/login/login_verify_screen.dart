import 'package:opsifi_flutter/controller/login/login_verify_controller.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class LoginVerifyScreen extends StatefulWidget {
  const LoginVerifyScreen({super.key});

  @override
  State<LoginVerifyScreen> createState() => _LoginVerifyScreenState();
}

class _LoginVerifyScreenState extends State<LoginVerifyScreen> {
  LoginVerifyController loginVerifyController =
      Get.isRegistered<LoginVerifyController>()
          ? Get.find<LoginVerifyController>()
          : Get.put(LoginVerifyController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginVerifyController>(builder: (controller) {
      return Material(
        child: Scaffold(
          backgroundColor: AppColor.white,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Opsifi logo
                Image.asset(
                  MyImages.opsifiLogo,
                  width: MediaQuery.of(context).size.width * 0.4,
                ),
                const SizedBox(height: 60),

                // Loading Animation
                if (controller.errorMessage.isEmpty)
                  Lottie.asset(
                    'assets/Loading.json',
                    width: 120,
                    height: 120,
                    fit: BoxFit.contain,
                  )
                else
                  Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
                  ),
                const SizedBox(height: 30),

                // Loading Text
                Text(
                  controller.errorMessage.isEmpty
                      ? 'Verifying your credentials...'
                      : controller.errorMessage,
                  style: MyStyles.semiBold16.copyWith(
                    color: controller.errorMessage.isEmpty
                        ? AppColor.titleText
                        : Colors.red,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                if (controller.errorMessage.isEmpty)
                  Text(
                    'Please wait',
                    style: MyStyles.medium14.copyWith(
                      color: AppColor.subText,
                    ),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
