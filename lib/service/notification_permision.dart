import 'package:permission_handler/permission_handler.dart';

Future<void> requestNotificationPermission() async {
  final status = await Permission.notification.status;
  if (status.isDenied) {
    final newStatus = await Permission.notification.request();
    if (newStatus.isGranted) {
      // Permission granted, proceed with sending notifications
    } else {
      if (newStatus.isPermanentlyDenied) {
        // openAppSettings();
      }
    }
  } else if (status.isGranted) {
    // Permission granted, proceed with sending notifications
  }
}
