import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:opsifi_flutter/model/response/login/login_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _typingController;
  late AnimationController _loadingController;

  late Animation<double> _logoFadeAnimation;
  late Animation<double> _logoScaleAnimation;
  late Animation<Offset> _logoSlideAnimation;
  late Animation<double> _typingAnimation;
  late Animation<double> _loadingFadeAnimation;

  String _displayedText = "";
  String _fullText = "Workflow";

  bool _showCursor = true;
  bool _logoAnimationComplete = false;
  bool _typingComplete = false;

  @override
  void initState() {
    super.initState();

    // Logo animation controller
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOut),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _logoSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOutBack,
    ));

    // Typing animation controller
    _typingController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _fullText.length * 80),
    );

    _typingAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _typingController, curve: Curves.easeInOut),
    );

    // Loading animation controller (for final transition)
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _loadingFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.easeOut),
    );

    // Start the animation sequence
    _startAnimationSequence();

    // Start cursor blinking
    _startCursorBlinking();
  }

  void _startAnimationSequence() async {
    // Start logo animation
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      _logoController.forward().then((_) {
        setState(() {
          _logoAnimationComplete = true;
        });
        _startTypingAnimation();
      });
    }
  }

  void _startTypingAnimation() async {
    // Small pause before starting subtitle typing
    await Future.delayed(const Duration(milliseconds: 800));

    // Start typing subtitle directly
    for (int i = 0; i <= _fullText.length; i++) {
      if (mounted) {
        setState(() {
          _displayedText = _fullText.substring(0, i);
        });
        await Future.delayed(const Duration(milliseconds: 80));
      }
    }

    // Mark typing as complete and start final transition
    if (mounted) {
      setState(() {
        _typingComplete = true;
        _showCursor = false;
      });

      // Show decorative line with fade
      _loadingController.forward();

      // Wait a bit then navigate
      await Future.delayed(const Duration(milliseconds: 1500));
      checkLogin();
    }
  }

  void _startCursorBlinking() {
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted && !_typingComplete) {
        setState(() {
          _showCursor = !_showCursor;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _typingController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  checkLogin() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      var loginData = prefs.getString('loginData');

      // Load saved token, db_name, and tenant_id
      var savedToken = prefs.getString('token');
      var savedDbName = prefs.getString('db_name');
      var savedTenantId = prefs.getString('tenant_id');
      var savedUsername = prefs.getString('username');
      var savedUserId = prefs.getString('userId');
      var savedRole = prefs.getString('role');

      if (loginData == null && savedToken == null) {
        Get.offAllNamed(AppRoutes.loginScreen);
      } else {
        // Load from new auth flow if available
        if (savedToken != null && savedToken.isNotEmpty) {
          Globals.token = savedToken;
          Globals.dbName = savedDbName ?? "";
          Globals.tenantId = savedTenantId ?? "";
          Globals.userName = savedUsername ?? "";
          Globals.role = savedRole ?? "";
          Globals.userId = savedUserId ?? "";
          // Set headers after loading saved data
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

          // Set current date
          Globals.date = DateFormat('yyyy-MM-dd').format(DateTime.now());

          log("Loaded from auth: token=${Globals.token}, dbName=${Globals.dbName}, tenantId=${Globals.tenantId}");
        }

        // Load from old login data if available
        if (loginData != null && loginData.isNotEmpty) {
          try {
            var loginResponse = LoginResponseModel();
            loginResponse = LoginResponseModel.fromJson(jsonDecode(loginData));
            Globals.isAuthor =
                loginResponse.data!.eventUserType.toString().toLowerCase() ==
                    "author";
            log(loginResponse.data!.token!);
            Globals.token = loginResponse.data!.token ?? "";
            Globals.userName = loginResponse.data!.username ?? "";
            Globals.name = loginResponse.data!.name ?? "";
            Globals.imageLink = loginResponse.data!.image ?? "";
            Globals.userType = loginResponse.data!.userType ?? "";
            Globals.userId = loginResponse.data!.userId?.toString() ?? "";
            Globals.date = DateFormat('yyyy-MM-dd').format(DateTime.now());
            if (loginResponse.data!.storesAccess!.isNotEmpty) {
              Globals.storeName =
                  loginResponse.data!.storesAccess![0].storeName ?? "";
              Globals.storeId = loginResponse.data!.storesAccess![0].id ?? 0;
              Globals.isPrimary =
                  loginResponse.data!.storesAccess![0].isPrimary ?? true;
              Globals.storeList = List<StoresAccess>.from(loginResponse
                  .data!.storesAccess!
                  .map((x) => StoresAccess.fromJson(x.toJson())));
            }
          } catch (e) {
            log("Error parsing loginData: $e");
            // Clear corrupted data and redirect to login
            await prefs.remove('loginData');
            Get.offAllNamed(AppRoutes.loginScreen);
            return;
          }
        }

        Get.offAllNamed(AppRoutes.mainScreen);
      }
    } catch (e) {
      log("Error in checkLogin: $e");
      Get.offAllNamed(AppRoutes.loginScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFDF7F4),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Subtle background decoration
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.blue.withOpacity(0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -150,
              left: -150,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.purple.withOpacity(0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Main content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo section
                  SlideTransition(
                    position: _logoSlideAnimation,
                    child: FadeTransition(
                      opacity: _logoFadeAnimation,
                      child: ScaleTransition(
                        scale: _logoScaleAnimation,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            MyImages.opsifiLogo,
                            width: screenSize.width * 0.35,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  // Subtitle with typing effect (directly below logo)
                  if (_logoAnimationComplete)
                    Container(
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _displayedText,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF718096),
                              letterSpacing: 1.2,
                            ),
                          ),
                          if (_displayedText.length < _fullText.length &&
                              _showCursor)
                            Container(
                              width: 2,
                              height: 22,
                              margin: const EdgeInsets.only(left: 3),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade400,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 50),

                  // Decorative line (appears after typing is complete)
                  if (_typingComplete)
                    FadeTransition(
                      opacity: _loadingFadeAnimation,
                      child: Column(
                        children: [
                          Container(
                            width: 100,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.shade400,
                                  Colors.purple.shade400,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Text(
                            'Preparing your workspace...',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF718096).withOpacity(0.8),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
