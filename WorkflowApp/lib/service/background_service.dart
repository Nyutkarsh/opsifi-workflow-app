import 'dart:isolate';

import 'package:opsifi_flutter/service/websocket_service.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

class WebSocketTaskHandler extends TaskHandler {
  @override
  Future<void> onDestroy(DateTime timestamp, SendPort? sendPort) {
    // TODO: implement onDestroy
    throw UnimplementedError();
  }

  @override
  Future<void> onRepeatEvent(DateTime timestamp, SendPort? sendPort) {
    print('onStart called');
    WebSocketService().streamListener();
    throw UnimplementedError();
  }

  @override
  Future<void> onStart(DateTime timestamp, SendPort? sendPort) {
    print('onStart called');
    WebSocketService().streamListener();
    throw UnimplementedError();
  }
}

class MyTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, SendPort? sendPort) async {
    print("onStart is running");
    // Add your WebSocket initialization logic here
  }

  @override
  Future<void> onEvent(DateTime timestamp, SendPort? sendPort) async {
    print("onEvent is running");
    // Add periodic task logic here
  }

  @override
  Future<void> onDestroy(DateTime timestamp, SendPort? sendPort) async {
    print("onDestroy is running");
    // Cleanup resources here
  }

  @override
  Future<void> onRepeatEvent(DateTime timestamp, SendPort? sendPort) {
    // TODO: implement onRepeatEvent
    throw UnimplementedError();
  }
}
