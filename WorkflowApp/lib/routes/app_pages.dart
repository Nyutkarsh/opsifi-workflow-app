import 'package:opsifi_flutter/view/page/main/attendance/face_scanner_screen.dart';
import 'package:opsifi_flutter/view/page/main/attendance/monthly_attendance_screen.dart';
import 'package:opsifi_flutter/view/page/login/login_screen.dart';
import 'package:opsifi_flutter/view/page/login/login_type_screen.dart';
import 'package:opsifi_flutter/view/page/login/login_verify_screen.dart';
import 'package:opsifi_flutter/view/page/signup/signup_screen.dart';
import 'package:opsifi_flutter/view/page/main/broadcast/broadcastDetail.dart';
import 'package:opsifi_flutter/view/page/main/broadcast/broadcastList.dart';
import 'package:opsifi_flutter/view/page/main/event/edit_logs_screen.dart';
import 'package:opsifi_flutter/view/page/main/event/event_detail_screen.dart';
import 'package:opsifi_flutter/view/page/main/event/event_work_screen.dart';
import 'package:opsifi_flutter/view/page/main/event/log_screen.dart';
import 'package:opsifi_flutter/view/page/main/issues/create_issue_screen.dart';
import 'package:opsifi_flutter/view/page/main/issues/issue_detail_screen.dart';
import 'package:opsifi_flutter/view/page/main/issues/update_issue_screen.dart';
import 'package:opsifi_flutter/view/page/main/main_screen.dart';
import 'package:opsifi_flutter/view/page/main/notification/notification_detail_screen.dart';
import 'package:opsifi_flutter/view/page/main/notification/notification_screen.dart';
import 'package:opsifi_flutter/view/page/main/supportOption/supportDetailFormScreen.dart';
import 'package:opsifi_flutter/view/page/main/supportOption/supportFormScreen.dart';
import 'package:opsifi_flutter/view/page/main/supportOption/suppotListScreen.dart';
import 'package:opsifi_flutter/view/page/main/supportOption/updateSupportFomrScrren.dart';
import 'package:opsifi_flutter/view/page/main/surveyForm/questionDetailsScreen.dart';
import 'package:opsifi_flutter/view/page/main/surveyForm/surveyListScreen.dart';
import 'package:opsifi_flutter/view/page/main/user/user_details.dart';
import 'package:opsifi_flutter/view/page/splash/splash_screen.dart';
import 'package:opsifi_flutter/view/page/task_detail/assign_to_screen.dart';
import 'package:opsifi_flutter/view/page/task_detail/create_task_screen.dart';
import 'package:opsifi_flutter/view/page/task_detail/newTaskScreen.dart';
import 'package:opsifi_flutter/view/page/task_detail/task_detail_screen.dart';
import 'package:opsifi_flutter/view/page/task_detail/view_task.dart';
import 'package:get/get.dart';

import '../view/page/login/forgotPassword/index.dart';
import '../view/page/login/otp/index.dart';
import '../view/page/main/issues/issue_list_screen.dart';
import '../view/page/main/zone/zoneListScreen.dart';
import '../view/page/task_request/task_request_list_screen.dart';
import '../view/page/task_request/task_request_detail_screen.dart';
import '../view/widget/pdfWidget/pdfScreen.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splashScreen,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.loginScreen,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.signupScreen,
      page: () => const SignupScreen(),
    ),
    GetPage(
      name: AppRoutes.loginVerifyScreen,
      page: () => const LoginVerifyScreen(),
    ),
    GetPage(
      name: AppRoutes.forgotPasswordScreen,
      page: () => const ForgotPasswordScreen(),
    ),
    GetPage(
      name: AppRoutes.otpScreen,
      page: () => const OtpScreen(),
    ),
    GetPage(
      name: AppRoutes.loginTypeScreen,
      page: () => const LoginTypeScreen(),
    ),
    GetPage(
      name: AppRoutes.mainScreen,
      page: () => const MainScreen(),
    ),
    GetPage(
      name: AppRoutes.eventDetailScreen,
      page: () => const EventDetailSceen(),
    ),
    GetPage(
      name: AppRoutes.eventWorkScreen,
      page: () => const EventWorkScreen(),
    ),
    GetPage(
      name: AppRoutes.logsScreen,
      page: () => const LogsScreen(),
    ),
    GetPage(
      name: AppRoutes.editLogsScreen,
      page: () => const EditLogsScreen(),
    ),
    GetPage(
      name: AppRoutes.viewAllTaskScreen,
      page: () => const ViewAllTask(),
    ),
    GetPage(
      name: AppRoutes.newTaskScreen,
      page: () => const NewTaskScreen(),
    ),
    GetPage(
      name: AppRoutes.taskDetailScreen,
      page: () => const TaskDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.createTaskScreen,
      page: () => const CreateTaskScreen(),
    ),
    GetPage(
      name: AppRoutes.pDFScreen,
      page: () => const PDFScreen(),
    ),
    GetPage(
      name: AppRoutes.createIssuesScreen,
      page: () => const CreateIssueScreen(),
    ),
    GetPage(
      name: AppRoutes.issueDetailScreen,
      page: () => const IssueDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.questionDetailScreen,
      page: () => const QuestionDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.notificationDetailScreen,
      page: () => NotificationDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.broadcastDetailScreen,
      page: () => BroadcastDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.assignToScreen,
      page: () => const AssignToScreen(),
    ),
    GetPage(
      name: AppRoutes.updateIssueScreen,
      page: () => const UpdateIssueScreen(),
    ),
    GetPage(
      name: AppRoutes.profileDetailScreen,
      page: () => const UserDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.profileDetailScreen,
      page: () => const UserDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.profileDetailScreen,
      page: () => const UserDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.profileDetailScreen,
      page: () => const UserDetailsScreen(),
    ),
    GetPage(
      name: AppRoutes.notificationScreen,
      page: () => const NotificationScreen(),
    ),
    GetPage(
      name: AppRoutes.broadcastListScreenScreen,
      page: () => const BroadcastListScreen(),
    ),
    GetPage(
      name: AppRoutes.formsScreen,
      page: () => SurveyFormList(),
    ),
    GetPage(
      name: AppRoutes.supportOptionWidget,
      page: () => SupportOptionWidget(),
    ),
    GetPage(
      name: AppRoutes.supportOptionDetailsWidget,
      page: () => const SupportDetailFormScreen(),
    ),
    GetPage(
      name: AppRoutes.supportFormScreen,
      page: () => const SupportFormScreen(),
    ),
    GetPage(
      name: AppRoutes.updateSupportFormScreen,
      page: () => const UpdateSupportFormScreen(),
    ),
    GetPage(
      name: AppRoutes.zoneListScreen,
      page: () => ZoneListScreen(),
    ),
    GetPage(
      name: AppRoutes.issuesListScreen,
      page: () => IssuesListScreen(),
    ),
    GetPage(
      name: AppRoutes.taskRequestListScreen,
      page: () => const TaskRequestListScreen(),
    ),
    GetPage(
      name: AppRoutes.taskRequestDetailScreen,
      page: () => const TaskRequestDetailScreen(),
    ),
    GetPage(
      name: AppRoutes.faceScannerScreen,
      page: () => const FaceScannerScreen(),
    ),
    GetPage(
      name: AppRoutes.monthlyAttendanceScreen,
      page: () => const MonthlyAttendanceScreen(),
    ),
  ];
}
