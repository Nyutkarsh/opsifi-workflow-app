import 'dart:convert';
import 'dart:developer';

import 'package:opsifi_flutter/controller/main/main_controller.dart';
import 'package:opsifi_flutter/service/endpoints.dart';
import 'package:opsifi_flutter/service/notification_service.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../model/response/login/login_model.dart';

/// Real-time notifications from the workflow service.
///
/// Connects through the API gateway (wss) with the user's access token. The
/// server only sends this user's notifications for their own organisation.
class WebSocketService {
  static const String _wsUrl = '${EndPoints.mainWsUrl}/workflow_api/ws';
  static const Duration _retryDelay = Duration(seconds: 10);

  WebSocketChannel? channel;

  Future<WebSocketChannel?> _connect(SharedPreferences prefs) async {
    final token = prefs.getString('token') ?? Globals.token;
    if (token.isEmpty) return null; // not logged in yet
    return IOWebSocketChannel.connect(
      Uri.parse(_wsUrl),
      headers: {'Authorization': 'Bearer $token'},
      pingInterval: const Duration(seconds: 30),
    );
  }

  void _retryLater() {
    Future.delayed(_retryDelay).then((_) => streamListener());
  }

  streamListener() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    channel = await _connect(prefs);
    if (channel == null) {
      _retryLater();
      return;
    }

    channel!.stream.listen(
      (message) {
        if (message == "Welcome to the WebSocket server!") {
          log(message);
          return;
        }
        try {
          Map data = jsonDecode(message);
          var loginData = prefs.getString('loginData');
          if (loginData == null) return;
          var loginResponse = LoginResponseModel.fromJson(jsonDecode(loginData));
          Globals.userId = loginResponse.data!.userId.toString();
          final userId = int.tryParse(Globals.userId);
          if (userId != null &&
              data["user_id"] != null &&
              data["user_id"].contains(userId)) {
            NotificationService().initNotification();
            NotificationService().showNotification(
              title: data["title"],
              body: data["message"],
              type: data["notification_type"],
              action_id: data["action_id"].toString(),
            );
            MainScreenController().isNotificationComing.value = true;
          }
        } catch (e) {
          log(e.toString());
        }
      },
      onDone: () {
        debugPrint('ws channel closed, reconnecting');
        _retryLater();
      },
      onError: (error) {
        debugPrint('ws error $error, reconnecting');
        _retryLater();
      },
      cancelOnError: true,
    );
  }
}
