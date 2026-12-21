import 'dart:convert';

import 'package:opsifi_flutter/model/response/login/department_list_model.dart';
import 'package:opsifi_flutter/model/response/login/store_list_model.dart';

LoginResponseModel loginResponseModelFromJson(String str) =>
    LoginResponseModel.fromJson(json.decode(str));

String loginResponseModelToJson(LoginResponseModel data) =>
    json.encode(data.toJson());

class LoginResponseModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  LoginResponseModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        err: json["err"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "responseCode": responseCode,
        "success": success,
        "message": message,
        "data": data?.toJson(),
        "err": err,
      };
}

class Data {
  String? token;
  int? userId;
  String? email;
  bool? multiZone;
  String? username;
  String? name;
  String? mobile;
  String? userType;
  String? eventUserType;
  String? image;
  String? role;
  List<StoresAccess>? storesAccess;
  List<Zones>? zones;

  Data(
      {this.token,
      this.userId,
      this.email,
      this.multiZone,
      this.username,
      this.name,
      this.mobile,
      this.userType,
      this.eventUserType,
      this.image,
      this.role,
      this.storesAccess,
      this.zones});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        token: json["token"],
        userId: json["user_id"] != null
            ? int.tryParse(json["user_id"].toString())
            : null,
        email: json["email"],
        multiZone: json["multi_zone"] == 1 ? true : false,
        username: json["username"],
        name: json["name"],
        mobile: json["mobile"].toString(),
        userType: json["user_type"],
        eventUserType: json["event_user_type"],
        image: json["image"],
        role: json["role"],
        storesAccess: json["stores_access"] == null
            ? []
            : List<StoresAccess>.from(
                json["stores_access"]!.map((x) => StoresAccess.fromJson(x))),
        zones: json["zones"] == null
            ? []
            : List<Zones>.from(json["zones"]!.map((x) => Zones.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "token": token,
        "user_id": userId,
        "email": email,
        "multiZone": multiZone,
        "username": username,
        "name": name,
        "mobile": mobile,
        "user_type": userType,
        "event_user_type": eventUserType,
        "image": image,
        "role": role,
        "stores_access": storesAccess == null
            ? []
            : List<dynamic>.from(storesAccess!.map((x) => x.toJson())),
        "zones": zones == null
            ? []
            : List<dynamic>.from(zones!.map((x) => x.toJson())),
      };
}

class Zones {
  Store? store;

  Zones({this.store});

  Zones.fromJson(Map<String, dynamic> json) {
    store = json['store'] != null ? new Store.fromJson(json['store']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.store != null) {
      data['store'] = this.store!.toJson();
    }
    return data;
  }
}

class Store {
  int? id;
  String? storeId;
  String? storeName;
  bool? isPrimary;
  Zone? zone;

  Store({this.id, this.storeId, this.storeName, this.zone});

  Store.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    storeId = json['store_id'];
    storeName = json['store_name'];
    isPrimary = json['is_primary'];
    zone = json['zone'] != null ? new Zone.fromJson(json['zone']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['store_id'] = this.storeId;
    data['store_name'] = this.storeName;
    data['is_primary'] = this.isPrimary;
    if (this.zone != null) {
      data['zone'] = this.zone!.toJson();
    }
    return data;
  }
}

class Zone {
  int? id;
  String? zoneId;
  String? zoneName;

  Zone({this.id, this.zoneId, this.zoneName});

  Zone.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    zoneId = json['zone_id'];
    zoneName = json['zone_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['zone_id'] = this.zoneId;
    data['zone_name'] = this.zoneName;
    return data;
  }
}

class StoresAccess {
  int? id;
  String? storeName;
  String? address;
  dynamic latitude;
  dynamic longitude;
  String? landmark;
  String? image;
  List<DepartmentData>? department;
  final List<StoreUser>? storeUser;
  bool? isPrimary;

  StoresAccess(
      {this.id,
      this.storeName,
      this.address,
      this.latitude,
      this.longitude,
      this.landmark,
      this.image,
      this.department,
      this.storeUser,
      this.isPrimary});

  factory StoresAccess.fromJson(Map<String, dynamic> json) => StoresAccess(
        id: json["id"],
        storeName: json["store_name"],
        address: json["address"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        landmark: json["landmark"],
        image: json["image"],
        isPrimary: json['is_primary'],
        department: json["department"] == null
            ? List<DepartmentData>.from(
                json["departments"]!.map((x) => DepartmentData.fromJson(x)))
            : List<DepartmentData>.from(
                json["department"]!.map((x) => DepartmentData.fromJson(x))),
        storeUser: json["storeUser"] == null
            ? []
            : List<StoreUser>.from(
                json["storeUser"]!.map((x) => StoreUser.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "store_name": storeName,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
        "landmark": landmark,
        "image": image,
        "is_primary": isPrimary,
        "department": department == null
            ? []
            : List<dynamic>.from(department!.map((x) => x.toJson())),
        "storeUser": storeUser == null
            ? []
            : List<dynamic>.from(storeUser!.map((x) => x.toJson())),
      };
}

class Department {
  int? departmentId;
  String? name;
  int? deleteFlag;
  DateTime? createtime;
  DateTime? updatetime;
  DateTime? mysqltime;

  Department({
    this.departmentId,
    this.name,
    this.deleteFlag,
    this.createtime,
    this.updatetime,
    this.mysqltime,
  });

  factory Department.fromJson(Map<String, dynamic> json) => Department(
        departmentId: json["department_id"],
        name: json["name"],
        deleteFlag: json["delete_flag"],
        createtime: json["createtime"] == null
            ? null
            : DateTime.parse(json["createtime"]),
        updatetime: json["updatetime"] == null
            ? null
            : DateTime.parse(json["updatetime"]),
        mysqltime: json["mysqltime"] == null
            ? null
            : DateTime.parse(json["mysqltime"]),
      );

  Map<String, dynamic> toJson() => {
        "department_id": departmentId,
        "name": name,
        "delete_flag": deleteFlag,
        "createtime": createtime?.toIso8601String(),
        "updatetime": updatetime?.toIso8601String(),
        "mysqltime": mysqltime?.toIso8601String(),
      };
}
