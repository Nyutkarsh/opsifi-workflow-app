import 'dart:convert';
import 'dart:developer';

import 'package:bkd_flutter/controller/main/main_controller.dart';
import 'package:bkd_flutter/service/notification_service.dart';
import 'package:bkd_flutter/utils/global.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../model/response/login/login_model.dart';

class WebSocketService {
  var channel = WebSocketChannel.connect(
    Uri.parse('ws://103.141.90.184:3006'),
  );

  streamListener() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    print('data====1> started tsart ====');
    channel.stream.listen(
      (message) {
        if (message != "Welcome to the WebSocket server!") {
          try {
            String str = message;
            Map data = jsonDecode(str);
            print('data====1> ${data}');
            print('data====2> ${data["user_id"]}');
            var loginData = prefs.getString('loginData');
            var loginResponse = LoginResponseModel();
            loginResponse = LoginResponseModel.fromJson(jsonDecode(loginData!));
            Globals.userId = loginResponse.data!.userId.toString() ?? "";
            print('data====2 userid> ${Globals.userId.toString()}');
            print(
                'data====4> ${data["user_id"].contains(int.parse(Globals.userId.toString()))}');
            if (data["user_id"] != null &&
                data["user_id"]
                    .contains(int.parse(Globals.userId.toString()))) {
              print('data====3>  ${Globals.userId.toString()}');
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
        } else {
          log(message);
        }
      },
      onDone: () {
        debugPrint('ws channel closed');
        debugPrint('connectAndListen');
        channel = WebSocketChannel.connect(
          Uri.parse('ws://103.141.90.184:3006'),
        );

        Future.delayed(const Duration(seconds: 10)).then(
          (value) {
            streamListener();
          },
        );
      },
      onError: (error) {
        debugPrint('ws error $error');
        debugPrint('connectAndListen');
        channel = WebSocketChannel.connect(
          Uri.parse('ws://103.141.90.184:3006'),
        );

        Future.delayed(const Duration(seconds: 10)).then(
          (value) {
            streamListener();
          },
        );
      },
    );
  }
}
