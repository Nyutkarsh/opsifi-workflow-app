import 'dart:convert';

AuthLoginResponseModel authLoginResponseModelFromJson(String str) =>
    AuthLoginResponseModel.fromJson(json.decode(str));

String authLoginResponseModelToJson(AuthLoginResponseModel data) =>
    json.encode(data.toJson());

class AuthLoginResponseModel {
  String? token;
  String? username;

  AuthLoginResponseModel({
    this.token,
    this.username,
  });

  factory AuthLoginResponseModel.fromJson(Map<String, dynamic> json) =>
      AuthLoginResponseModel(
        token: json["token"],
        username: json["username"],
      );

  Map<String, dynamic> toJson() => {
        "token": token,
        "username": username,
      };
}
