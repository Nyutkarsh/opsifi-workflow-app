import 'dart:convert';

DynamicUserListModel dynamicUserListModelFromJson(String str) =>
    DynamicUserListModel.fromJson(json.decode(str));

String dynamicUserListModelToJson(DynamicUserListModel data) =>
    json.encode(data.toJson());

class DynamicUserListModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  DynamicUserListModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory DynamicUserListModel.fromJson(Map<String, dynamic> json) =>
      DynamicUserListModel(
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
  List<UserData>? data;
  Meta? meta;

  Data({
    this.data,
    this.meta,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        data: json["data"] == null
            ? []
            : List<UserData>.from(
                json["data"]!.map((x) => UserData.fromJson(x))),
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "meta": meta?.toJson(),
      };
}

class UserData {
  String? image;
  String? userId;
  int? uniqueId;
  String? email;
  String? username;
  String? name;
  int? phoneCode;
  String? mobile;
  int? storeId;
  int? headOfficeId;
  int? managerId;
  int? supervisorId;
  int? departmentId;
  int? loginType;
  int? multiZone;
  String? userType;
  dynamic otp;
  int? otpVerify;
  int? gender;
  String? address;
  dynamic latitude;
  dynamic longitude;
  dynamic zipcode;
  int? profileComplete;
  int? activeFlag;
  int? approveFlag;
  int? languageId;
  int? notificationStatus;
  dynamic passwordTemp;
  dynamic passwordTempTime;
  dynamic landmark;
  int? createdBy;
  int? primaryStatus;
  int? deleteFlag;
  dynamic deleteReason;
  DateTime? createtime;
  DateTime? updatetime;
  DateTime? mysqltime;
  int? isSuper;
  UserRolePermission? userRolePermission;
  BusinessUserCategory? businessUserCategory;
  dynamic profileImage;
  String? role;
  bool assigned;

  UserData({
    this.image,
    this.userId,
    this.uniqueId,
    this.email,
    this.username,
    this.name,
    this.phoneCode,
    this.mobile,
    this.storeId,
    this.headOfficeId,
    this.managerId,
    this.supervisorId,
    this.departmentId,
    this.loginType,
    this.multiZone,
    this.userType,
    this.otp,
    this.otpVerify,
    this.gender,
    this.address,
    this.latitude,
    this.longitude,
    this.zipcode,
    this.profileComplete,
    this.activeFlag,
    this.approveFlag,
    this.languageId,
    this.notificationStatus,
    this.passwordTemp,
    this.passwordTempTime,
    this.landmark,
    this.createdBy,
    this.primaryStatus,
    this.deleteFlag,
    this.deleteReason,
    this.createtime,
    this.updatetime,
    this.mysqltime,
    this.isSuper,
    this.userRolePermission,
    this.businessUserCategory,
    this.profileImage,
    this.role,
    this.assigned = false,
  });

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
        image: json["image"],
        userId: json["user_id"].toString(),
        uniqueId: json["unique_id"],
        email: json["email"],
        username: json["username"],
        name: json["name"],
        phoneCode: json["phone_code"],
        mobile: json["mobile"],
        storeId: json["store_id"],
        headOfficeId: json["head_office_id"],
        managerId: json["manager_id"],
        supervisorId: json["supervisor_id"],
        departmentId: json["department_id"],
        loginType: json["login_type"],
        multiZone: json["multi_zone"],
        userType: json["user_type"].toString(),
        otp: json["otp"],
        otpVerify: json["otp_verify"],
        gender: json["gender"],
        address: json["address"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        zipcode: json["zipcode"],
        profileComplete: json["profile_complete"],
        activeFlag: json["active_flag"],
        approveFlag: json["approve_flag"],
        languageId: json["language_id"],
        notificationStatus: json["notification_status"],
        passwordTemp: json["password_temp"],
        passwordTempTime: json["password_temp_time"],
        landmark: json["landmark"],
        createdBy: json["created_by"],
        primaryStatus: json["primary_status"],
        deleteFlag: json["delete_flag"],
        deleteReason: json["delete_reason"],
        createtime: json["createtime"] == null
            ? null
            : DateTime.parse(json["createtime"]),
        updatetime: json["updatetime"] == null
            ? null
            : DateTime.parse(json["updatetime"]),
        mysqltime: json["mysqltime"] == null
            ? null
            : DateTime.parse(json["mysqltime"]),
        isSuper: json["isSuper"],
        userRolePermission: json["userRolePermission"] == null
            ? null
            : UserRolePermission.fromJson(json["userRolePermission"]),
        businessUserCategory: json["businessUserCategory"] == null
            ? null
            : BusinessUserCategory.fromJson(json["businessUserCategory"]),
        profileImage: json["profileImage"],
        role: json["role"],
        assigned: json["assigned"] ?? false,
      );

  Map<String, dynamic> toJson() => {
        "image": image,
        "user_id": userId,
        "unique_id": uniqueId,
        "email": email,
        "username": username,
        "name": name,
        "phone_code": phoneCode,
        "mobile": mobile,
        "store_id": storeId,
        "head_office_id": headOfficeId,
        "manager_id": managerId,
        "supervisor_id": supervisorId,
        "department_id": departmentId,
        "login_type": loginType,
        "multi_zone": multiZone,
        "user_type": userType,
        "otp": otp,
        "otp_verify": otpVerify,
        "gender": gender,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
        "zipcode": zipcode,
        "profile_complete": profileComplete,
        "active_flag": activeFlag,
        "approve_flag": approveFlag,
        "language_id": languageId,
        "notification_status": notificationStatus,
        "password_temp": passwordTemp,
        "password_temp_time": passwordTempTime,
        "landmark": landmark,
        "created_by": createdBy,
        "primary_status": primaryStatus,
        "delete_flag": deleteFlag,
        "delete_reason": deleteReason,
        "createtime": createtime?.toIso8601String(),
        "updatetime": updatetime?.toIso8601String(),
        "mysqltime": mysqltime?.toIso8601String(),
        "isSuper": isSuper,
        "userRolePermission": userRolePermission?.toJson(),
        "businessUserCategory": businessUserCategory?.toJson(),
        "profileImage": profileImage,
        "role": role,
        "assigned": assigned,
      };
}

class UserRolePermission {
  String? accessType;
  String? accessModule;
  String? permissions;

  UserRolePermission({
    this.accessType,
    this.accessModule,
    this.permissions,
  });

  factory UserRolePermission.fromJson(Map<String, dynamic> json) =>
      UserRolePermission(
        accessType: json["access_type"],
        accessModule: json["access_module"],
        permissions: json["permissions"],
      );

  Map<String, dynamic> toJson() => {
        "access_type": accessType,
        "access_module": accessModule,
        "permissions": permissions,
      };
}

class BusinessUserCategory {
  String? id;
  String? typeName;
  bool? isActive;
  dynamic isHeadoffice;

  BusinessUserCategory({
    this.id,
    this.typeName,
    this.isActive,
    this.isHeadoffice,
  });

  factory BusinessUserCategory.fromJson(Map<String, dynamic> json) =>
      BusinessUserCategory(
        id: json["id"],
        typeName: json["type_name"],
        isActive: json["is_active"],
        isHeadoffice: json["is_headoffice"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type_name": typeName,
        "is_active": isActive,
        "is_headoffice": isHeadoffice,
      };
}

class Meta {
  int? page;
  int? pageSize;
  int? total;
  int? totalPages;

  Meta({
    this.page,
    this.pageSize,
    this.total,
    this.totalPages,
  });

  factory Meta.fromJson(Map<String, dynamic> json) => Meta(
        page: json["page"],
        pageSize: json["pageSize"],
        total: json["total"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "pageSize": pageSize,
        "total": total,
        "totalPages": totalPages,
      };
}
