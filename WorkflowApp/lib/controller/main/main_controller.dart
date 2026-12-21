import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/view/page/main/event/event_list_screen.dart';
import 'package:opsifi_flutter/view/page/main/home/home_screen.dart';
import 'package:opsifi_flutter/view/page/main/issues/issue_list_screen.dart'; // Commented out
import 'package:opsifi_flutter/view/page/main/new_screen/new_screen.dart'; // New screen
import 'package:opsifi_flutter/view/page/task_detail/view_task.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainScreenController extends GetxController implements GetxService {
  final pages = [
    const HomeScreen(),
    IssuesListScreen(), // Replaced IssuesListScreen() with NewScreen()
    if (Globals.userType != UserType.event_pi_user.name) const ViewAllTask(),
    const NewScreen()
  ];
  var bottomWidgetKey = GlobalKey().obs;
  var _selectedIndex = 0.obs;
  get selectedIndex => _selectedIndex;
  RxBool isNotificationComing = false.obs;
  RxString _selectedScreen = ''.obs;
  RxString get selectedScreen => _selectedScreen;
  void changeFilter(int index) {
    _selectedIndex = index.obs;
    update();
  }

  setSelectedScreen({String? value}) {
    _selectedScreen.value = value!;
    update();
  }
}
