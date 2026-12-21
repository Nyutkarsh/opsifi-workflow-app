class EndPoints {
  // static const String mainUrl = 'http://192.168.29.32:9080';
  // static const String mainUrl = "https://dcc94adaccda.ngrok-free.app";
  static const String mainUrl = "https://api.opsifi.in";
  static const String mainWsUrl = "wss://api.opsifi.in";

  static const String baseUrl = '${mainUrl}/workflow_api/api/v1/';
  static const String surveyBaseUrl = baseUrl;
  static const String authBaseUrl = '${mainUrl}/workflow_api/api/';

  static const String login = "${baseUrl}login";
  static const String authLogin = "${mainUrl}/api/auth/login";
  static const String signup = "${mainUrl}/api/account/onboarding/new";
  static const String checkAppLogin = "${baseUrl}checkAppLogin";
  static const String forgatepass = "${baseUrl}forgatepass";
  static const String resetpassword = "${baseUrl}resetpassword";
  static const String otp = "${baseUrl}forgatepass";
  static const String home = "${baseUrl}user/dashboard";
  static const String eventList = "${baseUrl}event/list";
  static const String eventDetails = "${baseUrl}event/detail/";
  static const String eventProductLogList =
      "${baseUrl}event/event-product-log-list/";
  static const String eventProductLogCreate =
      "${baseUrl}event/product-log-create";
  static const String eventProductLogEdit =
      "${baseUrl}event/product-log-update";

  static const String surveyList = "${surveyBaseUrl}survey/list";
  static const String surveyDetail = "${surveyBaseUrl}survey/detail/";
  static const String surveySubmit = "${surveyBaseUrl}survey/answer-submit/";
  static const String fileUpload = "${baseUrl}user/file-upload";
  static const String profileUpload = "${baseUrl}user/profile-update";
  static const String eventStatusUpate = "${baseUrl}event/status-update";
  static const String issueList = "${baseUrl}issue/list";

  static const String createSupport = "${baseUrl}support-ticket/create";
  static const String supportList = "${baseUrl}support-ticket/list";
  static const String supportDetail = "${baseUrl}support-ticket/detail/";
  static const String supportCommentCreate =
      "${baseUrl}support-ticket/reply-send";
  static const String supportUpdate = "${baseUrl}support-ticket/update/";
  static const String supportTicketChange =
      "${baseUrl}support-ticket/ticker-status-change";

  static const String storeList = "${baseUrl}user/store-list";
  static const String departmentList = "${baseUrl}user/department";
  static const String createIssue = "${baseUrl}issue/create";
  static const String issueDetail = "${baseUrl}issue/detail/";
  static const String issueUpdate = "${baseUrl}issue/update/";
  static const String issueStatusChange = "${baseUrl}issue/issue-status-change";
  static const String issueCommentCreate = "${baseUrl}issue/comment-create";
  static const String issueCommentUpdate = "${baseUrl}issue/comment-update";
  static const String taskList = "${baseUrl}task/list";
  static const String taskDetail = "${baseUrl}task/detail/";
  static const String taskAssignees = "${baseUrl}task/assignees/";
  static const String workflowTaskDetails =
      "${mainUrl}/workflow_api/opsifiapp/api_controller/task/workflow-task-details";
  static const String taskAssignUser = "${baseUrl}task/task-assign-user";
  static const String taskStatusChange = "${baseUrl}task/task-status-change";
  static const String taskUpdateChecklist = "${baseUrl}task/update-checklist";
  static const String taskAssignUserRemove =
      "${baseUrl}task/task-assign-user-remove";
  static const String taskReopen = "${baseUrl}task/task-reopen";
  static const String taskLocationCreate =
      "${baseUrl}task/task-location-create";
  static const String taskLocationUpdate =
      "${baseUrl}task/task-location-update/";
  static const String commentCreate = "${baseUrl}task/comment-create";
  static const String uploadAppCommentFiles = "${baseUrl}task/upload-files";
  static const String generateSignedUrlsFromKeys =
      "${baseUrl}task/generate-signed-urls-from-keys";
  static const String addTaskFiles =
      "${mainUrl}/workflow_api/opsifiapp/api_controller/task/add-task-files";
  static const String notificationList = "${baseUrl}notification/list";
  static const String notificationBroadcastList =
      "${baseUrl}notification/brodcast-list";
  static const String notificationRead = "${baseUrl}notification/read/";
  static const String notificationUnreadCount =
      "${baseUrl}notification/unread-count";
  static const String authorityUpdateList =
      "${baseUrl}event/event-product-log-list/authority-updates/";
  static const String userDetails = "${baseUrl}user/detail";
  static const String zoneDetail = "${baseUrl}user/zone/";
  static const String userListWithTaskId = "${baseUrl}user/user-list?task_id=";
  static const String imagePreLink = "'${mainUrl}/webservice/";
  static const String taskRequestFileBaseUrl =
      "https://media.opsifi.in";
  static const String checkAppVersion =
      "${baseUrl}app-version/check-update-version";
  static const String departmentDetail = "${baseUrl}admin/department/detail/";
  static const String userList = "${mainUrl}/api/user/user/list";
  static const String taskCreate =
      "${mainUrl}/workflow_api/opsifiapp/api_controller/task/create-task";
  static const String businessUserCategoryList =
      "${mainUrl}/api/user/business-user-category/list";
  static const String dynamicUserList = "${mainUrl}/api/user/user/list";
  static const String workflowList =
      "${mainUrl}/workflow_api/opsifiapp/api_controller/task/workflow-list";

  // Attendance / Face Recognition endpoints
  static const String markAttendance = "${mainUrl}/api/checkIn/attendance/mark";
  static const String attendanceUsersBetween =
      "${mainUrl}/api/checkIn/attendance/users-between"; // Get users between dates (same as Android)
  static const String uploadFacePrint =
      "${mainUrl}/api/checkIn/userDetail/upload-face-print";
  static const String saveFacePrintUrls =
      "${mainUrl}/api/checkIn/userDetail/save-urls-face-print";
  static const String attendanceUsers = "${mainUrl}/api/checkIn/user/all";
  static const String employeeDetails =
      "${mainUrl}/api/user/user/employee-details";
}
