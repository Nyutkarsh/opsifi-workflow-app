import 'package:app_settings/app_settings.dart';
import 'package:opsifi_flutter/controller/main/home/home_controller.dart';
import 'package:opsifi_flutter/controller/create_task/create_task_controller.dart';
import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/db_handler/face_embedding_db.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/custom_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:opsifi_flutter/service/firebase_messaging_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../../utils/enums.dart';

class UserDetailsScreen extends StatefulWidget {
  const UserDetailsScreen({super.key});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen>
    with SingleTickerProviderStateMixin {
  HomeScreenController homeScreenController =
      Get.isRegistered<HomeScreenController>()
          ? Get.find<HomeScreenController>()
          : Get.put(HomeScreenController());

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

//homeController
  logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // if (kIsWeb) {
    //   print('🌐 Running on Web - Skipping FCM topic unsubscription');
    //   return;
    // }

    try {
      // Use the new Firebase messaging service
      if (Globals.tenantId.isNotEmpty && Globals.userId.isNotEmpty && !kIsWeb) {
        FirebaseMessagingService().unsubscribeFromTopics(
          tenantId: Globals.tenantId,
          userId: Globals.userId,
        );
      }
    } catch (e) {
      print('Error during FCM topic unsubscription: $e');
    }

    // Clear face embeddings database
    try {
      final faceDb = FaceEmbeddingDb();
      await faceDb.deleteAllEmbeddings();
      print('✅ Cleared all face embeddings from local database');
    } catch (e) {
      print('❌ Error clearing face embeddings: $e');
    }

    // Destroy controllers so new login starts fresh
    try {
      if (Get.isRegistered<CreateTaskController>()) {
        Get.delete<CreateTaskController>(force: true);
      }
    } catch (e) {
      print('Error deleting CreateTaskController: $e');
    }

    try {
      if (Get.isRegistered<TaskDetailController>()) {
        Get.delete<TaskDetailController>(force: true);
      }
    } catch (e) {
      print('Error deleting TaskDetailController: $e');
    }

    try {
      if (Get.isRegistered<HomeScreenController>()) {
        Get.delete<HomeScreenController>(force: true);
      }
    } catch (e) {
      print('Error deleting HomeScreenController: $e');
    }

    // Remove all authentication data
    await prefs.remove("loginData");
    await prefs.remove("token");
    await prefs.remove("db_name");
    await prefs.remove("tenant_id");
    await prefs.remove("username");

    // Clear global variables
    Globals.token = "";
    Globals.dbName = "";
    Globals.tenantId = "";
    Globals.userName = "";
    Globals.name = "";
    Globals.imageLink = "";
    Globals.userType = "";
    Globals.userId = "";
    Globals.email = "";
    Globals.mobile = "";
    Globals.storeName = "";
    Globals.storeId = 0;
    Globals.isPrimary = false;
    Globals.storeList = [];
    Globals.headers = {};
    Globals.headersJson = {};

    Get.offAllNamed(AppRoutes.loginScreen);
  }

  Future<bool> _onWillPop(BuildContext context) async {
    return (await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(MyStrings.areYouSure),
            content: const Text(MyStrings.doYouWantToLogoutFromThisApp),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () async {
                  await logout();
                },
                child: const Text('Yes'),
              ),
            ],
          ),
        )) ??
        false;
  }

  var argumnet;

  @override
  void initState() {
    super.initState();
    fetchAppVersion();
    argumnet = Get.arguments;

    // Initialize animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String appVersion = "";

  Future<void> fetchAppVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      appVersion = "${packageInfo.version}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: argumnet != null ? true : false,
        title: Text(
          argumnet != null
              ? argumnet.toString().capitalize.toString()
              : 'Profile',
          style: MyStyles.semiBold18,
        ),
        centerTitle: false,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: RefreshIndicator(
            onRefresh: () async {
              await homeScreenController.getUserDetails();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Simple Profile Section - No Card
                  Column(
                    children: [
                      // Avatar with circular background
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF6C63FF),
                              Color(0xFFFF6B6B),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: InkWell(
                            onTap: () async {
                              print(Globals.imageLink);
                              await homeScreenController.pickImage();
                              await homeScreenController.getUserDetails();
                              setState(() {});
                            },
                            child: Globals.imageLink != ""
                                ? CircleAvatar(
                                    radius: 50,
                                    backgroundImage:
                                        NetworkImage(Globals.imageLink))
                                : CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.transparent,
                                    child: Text(
                                      Globals.name.isNotEmpty
                                          ? Globals.name[0].toUpperCase()
                                          : 'U',
                                      style: TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Name
                      Text(
                        Globals.name.isNotEmpty ? Globals.name : 'User Name',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Role
                      Text(
                        Globals.role.isNotEmpty ? Globals.role : 'User',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // User Details Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal Information',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2D3748),
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildInfoRow(
                            Icons.person_outline, "Name", Globals.name),
                        const SizedBox(height: 16),
                        _buildInfoRow(Icons.account_circle_outlined, "Username",
                            Globals.userName),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                            Icons.email_outlined, "Email", Globals.email),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                            Icons.phone_outlined, "Mobile", Globals.mobile),
                        const SizedBox(height: 16),
                        _buildInfoRow(Icons.work_outline, "User Type",
                            Globals.role.isNotEmpty ? Globals.role : 'User'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Cards
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Actions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2D3748),
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildModernActionCard(
                              icon: Icons.notifications_outlined,
                              title: 'Notifications',
                              color: Colors.blue,
                              onTap: () async {
                                await AppSettings.openAppSettings(
                                    type: AppSettingsType.notification);
                              },
                            ),
                            if (Globals.userType != UserType.event_pi_user.name)
                              _buildModernActionCard(
                                icon: Icons.account_tree_outlined,
                                title: 'Zones',
                                color: Colors.green,
                                onTap: () async {
                                  await Get.find<HomeScreenController>()
                                      .getUserDetails();
                                  Get.toNamed(AppRoutes.zoneListScreen);
                                },
                              ),
                            _buildModernActionCard(
                              icon: Icons.logout_outlined,
                              title: 'Logout',
                              color: Colors.red,
                              onTap: () {
                                _onWillPop(context);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Support Button
                  InkWell(
                    onTap: () {
                      Get.toNamed(AppRoutes.supportOptionWidget);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF6C63FF),
                            Color(0xFFFF6B6B),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.appPrimary.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Support',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Version info at bottom
                  Text(
                    'v$appVersion',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: null,
    );
  }

  Widget _buildSimpleActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDestructive
                ? Colors.red.withOpacity(0.2)
                : AppColor.appPrimary.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? Colors.red : AppColor.appPrimary,
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDestructive ? Colors.red : const Color(0xFF2D3748),
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: const Color(0xFF718096),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String? value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF6C63FF).withOpacity(0.2),
                Color(0xFFFF6B6B).withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: Color(0xFF6C63FF),
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF718096),
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value?.isNotEmpty == true ? value! : 'Not available',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: value?.isNotEmpty == true
                      ? const Color(0xFF2D3748)
                      : const Color(0xFFA0AEC0),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModernActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  color: color,
                  letterSpacing: 0.2,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatUserType(String userType) {
    if (userType.isEmpty) return 'User';

    switch (userType.toLowerCase()) {
      case 'employee':
        return 'Employee';
      case 'manager':
        return 'Manager';
      case 'supervisor':
        return 'Supervisor';
      case 'worker':
        return 'Worker';
      case 'staff':
        return 'Staff';
      case 'event_pi_user':
        return 'Event PI User';
      case 'admin':
        return 'Administrator';
      default:
        return userType.capitalizeFirst ?? 'User';
    }
  }
}

class iconWidget extends StatelessWidget {
  final VoidCallback? onTap;
  final IconData? iconData;
  final Color? color;
  final String? iconTitle;

  const iconWidget(
      {super.key, this.onTap, this.iconData, this.color, this.iconTitle});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: color ?? Colors.white,
              border: Border.all(
                  color: color != null ? AppColor.white : AppColor.appPrimary),
              boxShadow: [
                BoxShadow(
                    color: AppColor.appSubPrimary.withOpacity(0.05),
                    blurRadius: 10.0,
                    spreadRadius: 0.0)
              ],
            ),
            child: Center(
              child: Icon(
                iconData,
                color: color != null ? AppColor.white : AppColor.appPrimary,
              ),
            ),
          ),
          Text(
            iconTitle.toString(),
            style: MyStyles.semiBold12.copyWith(color: AppColor.appPrimary),
          )
        ],
      ),
    );
  }
}
