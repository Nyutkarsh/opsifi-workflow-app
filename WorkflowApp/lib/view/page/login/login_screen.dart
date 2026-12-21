import 'package:opsifi_flutter/controller/common_controller/common_controller.dart';
import 'package:opsifi_flutter/controller/login/login_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/svg.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:opsifi_flutter/view/widget/custom_text_form_field_with_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:focus_detector/focus_detector.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  LoginScreenController loginScreenController =
      Get.isRegistered<LoginScreenController>()
          ? Get.find<LoginScreenController>()
          : Get.put(LoginScreenController());
  CommonController commonController = Get.isRegistered<CommonController>()
      ? Get.find<CommonController>()
      : Get.put(CommonController());

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();

    SchedulerBinding.instance.addPostFrameCallback((_) {
      loginScreenController.usernameController.clear();
      loginScreenController.passwordController.clear();
      loginScreenController.usernameController = TextEditingController();
      loginScreenController.passwordController = TextEditingController();
      // loginScreenController.usernameController.text = "man010";
      // loginScreenController.passwordController.text = "Light@123";

      loginScreenController.usernameController.text = "";
      loginScreenController.passwordController.text = "";
      loginScreenController.usernameFocus.addListener(() {
        setState(() {});
      });
      loginScreenController.passwordFocus.addListener(() {
        setState(() {});
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loginScreenController;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return GetBuilder<LoginScreenController>(builder: (loginController) {
      return Material(
        child: Scaffold(
          backgroundColor: const Color(0xFFFDF7F4),
          body: FocusDetector(
            onFocusGained: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              bool? isLoggedIn = prefs.getBool(MyStrings.isShowedPopup);
              if (isLoggedIn == false || isLoggedIn == null) {
                loginController.getManageNotificationPopup(context);
              }
            },
            child: SafeArea(
              child: SingleChildScrollView(
                child: Form(
                  key: loginScreenController.loginFormKey,
                  child: SizedBox(
                    height: screenHeight -
                        MediaQuery.of(context).padding.top -
                        MediaQuery.of(context).padding.bottom,
                    child: Column(
                      children: [
                        // Logo Section - 22% of screen
                        Expanded(
                          flex: 22,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Hero(
                                  tag: 'app_logo',
                                  child: Image.asset(
                                    MyImages.opsifiLogo,
                                    width: screenWidth * 0.28,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Form Section - 78% of screen
                        Expanded(
                          flex: 78,
                          child: FadeTransition(
                            opacity: _fadeAnimation,
                            child: SlideTransition(
                              position: _slideAnimation,
                              child: Container(
                                margin:
                                    const EdgeInsets.fromLTRB(24, 0, 24, 24),
                                padding: const EdgeInsets.all(32),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Modern Header
                                    Column(
                                      children: [
                                        Text(
                                          "Sign In",
                                          style: MyStyles.semiBold28.copyWith(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF475569),
                                            letterSpacing: -0.4,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Enter your credentials to access your workflow",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                            color: const Color(0xFF64748B),
                                            letterSpacing: 0.1,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 32),

                                    // Form Fields
                                    CustomTextFormFieldWithLabel(
                                      controller: loginScreenController
                                          .usernameController,
                                      label: "Username or Email",
                                      hintText: "Enter your username or email",
                                      prefixSvg: MySvg.username,
                                      focusNode:
                                          loginScreenController.usernameFocus,
                                      validator: (value) =>
                                          Validator.validateNull(
                                              "Username or Email", value),
                                    ),
                                    const SizedBox(height: 16),
                                    CustomTextFormFieldWithLabel(
                                      controller: loginScreenController
                                          .passwordController,
                                      label: "Password",
                                      hintText: "Enter your password",
                                      isPassword: true,
                                      prefixSvg: MySvg.password,
                                      focusNode:
                                          loginScreenController.passwordFocus,
                                      validator: (value) =>
                                          Validator.validatePassword(value),
                                    ),

                                    const SizedBox(height: 24),

                                    // Gradient Hero Sign In Button
                                    Container(
                                      height: 48,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment(
                                              0.707, -0.707), // 135deg
                                          end: Alignment(-0.707, 0.707),
                                          colors: [
                                            Color(
                                                0xFFD946EF), // hsl(280, 87%, 65%)
                                            Color(
                                                0xFFEC4899), // hsl(340, 75%, 55%)
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFD946EF)
                                                .withOpacity(0.25),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          onTap: loginController.loading
                                              ? null
                                              : () async {
                                                  if (loginScreenController
                                                      .loginFormKey
                                                      .currentState!
                                                      .validate()) {
                                                    await loginScreenController
                                                        .login(onSuccess);
                                                  }
                                                },
                                          child: Container(
                                            width: double.infinity,
                                            height: 48,
                                            alignment: Alignment.center,
                                            child: loginController.loading
                                                ? const SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                              Color>(
                                                        Colors.white,
                                                      ),
                                                    ),
                                                  )
                                                : Text(
                                                    "Sign In",
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                      letterSpacing: 0.5,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    // Sign Up Link
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Don't have an account? ",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: const Color(0xFF64748B),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Get.toNamed(AppRoutes.signupScreen);
                                          },
                                          child: Text(
                                            "Sign Up",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFFD946EF),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 16),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  void onSuccess() async {
    // For NORMAL login type, navigate to verify screen
    if (Globals.loginType == "NORMAL") {
      Get.offNamed(AppRoutes.loginVerifyScreen);
      return;
    }

    // Old flow for EVENT_PI_USER
    // Get.offAndToNamed(AppRoutes.mainScreen);
    // return;
    print('store----------------- ${loginScreenController.loginResponse.data}');

    if (loginScreenController.loginResponse.data!.storesAccess!.length > 1 &&
        !loginScreenController.loginResponse.data!.multiZone!) {
      commonController.selectStore(
          context,
          loginScreenController.loginResponse.data!.storesAccess!,
          () => {
                Globals.storeList =
                    loginScreenController.loginResponse.data!.storesAccess!,
                Get.toNamed(AppRoutes.mainScreen)
              });

      ///wrong
      // Get.offAllNamed(AppRoutes.mainScreen);
    } else if (loginScreenController.loginResponse.data!.storesAccess!.length >
            1 &&
        loginScreenController.loginResponse.data!.multiZone!) {
      if (loginScreenController.loginResponse.data!.storesAccess!.isNotEmpty) {
        Globals.storeId =
            loginScreenController.loginResponse.data!.storesAccess![0].id ?? 0;
        Globals.storeName = loginScreenController
                .loginResponse.data!.storesAccess![0].storeName ??
            "";

        Globals.isPrimary = loginScreenController
                .loginResponse.data!.storesAccess![0].isPrimary ??
            true;

        Globals.storeList =
            loginScreenController.loginResponse.data!.storesAccess!;
      } else {
        Globals.storeId = 0;
        Globals.storeName = "storeName";
        Globals.storeList = [];
        Globals.isPrimary = false;
      }
      Get.offAllNamed(AppRoutes.mainScreen);
      // Get.toNamed(
      //   AppRoutes.zoneListScreen,
      // );
    } else {
      if (loginScreenController.loginResponse.data!.storesAccess!.isNotEmpty) {
        Globals.storeId =
            loginScreenController.loginResponse.data!.storesAccess![0].id ?? 0;
        Globals.storeName = loginScreenController
                .loginResponse.data!.storesAccess![0].storeName ??
            "";

        Globals.isPrimary = loginScreenController
                .loginResponse.data!.storesAccess![0].isPrimary ??
            true;
        Globals.storeList =
            loginScreenController.loginResponse.data!.storesAccess!;
      } else {
        Globals.storeId = 0;
        Globals.storeName = "storeName";
        Globals.storeList = [];
        Globals.isPrimary = false;
      }
      Get.offAllNamed(AppRoutes.mainScreen);
    }
  }
}
