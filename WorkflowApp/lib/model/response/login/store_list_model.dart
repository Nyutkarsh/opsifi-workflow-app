import 'dart:convert';

import 'package:opsifi_flutter/model/response/login/login_model.dart';

StoreListResponse storeListResponseFromJson(String str) =>
    StoreListResponse.fromJson(json.decode(str));

String storeListResponseToJson(StoreListResponse data) =>
    json.encode(data.toJson());

class StoreListResponse {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  List<StoresAccess>? data;
  final dynamic err;

  StoreListResponse({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory StoreListResponse.fromJson(Map<String, dynamic> json) =>
      StoreListResponse(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<StoresAccess>.from(
                json["data"]!.map((x) => StoresAccess.fromJson(x))),
        err: json["err"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "responseCode": responseCode,
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "err": err,
      };
}

class StoreData {
  final int? id;
  final String? storeName;
  final String? address;
  final String? landmark;
  final List<StoreUser>? storeUser;

  StoreData({
    this.id,
    this.storeName,
    this.address,
    this.landmark,
    this.storeUser,
  });

  factory StoreData.fromJson(Map<String, dynamic> json) => StoreData(
        id: json["id"],
        storeName: json["store_name"],
        address: json["address"],
        landmark: json["landmark"],
        storeUser: json["storeUser"] == null
            ? []
            : List<StoreUser>.from(
                json["storeUser"]!.map((x) => StoreUser.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "store_name": storeName,
        "address": address,
        "landmark": landmark,
        "storeUser": storeUser == null
            ? []
            : List<dynamic>.from(storeUser!.map((x) => x.toJson())),
      };
}

class StoreUser {
  final int? userId;
  final String? name;
  List<int>? departments;

  StoreUser({this.userId, this.name, this.departments});

  factory StoreUser.fromJson(Map<String, dynamic> json) => StoreUser(
      userId: json["user_id"] is String
          ? int.tryParse(json["user_id"])
          : json["user_id"],
      name: json["name"],
      departments: json["departments"] == null
          ? []
          : List<int>.from(json["departments"]!
              .map((x) => x is String ? int.tryParse(x) ?? x : x)));

  Map<String, dynamic> toJson() =>
      {"user_id": userId, "name": name, "departments": departments};
}
