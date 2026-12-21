import 'dart:convert';

import 'package:opsifi_flutter/model/response/login/login_model.dart';

SupportListModel supportListModelFromJson(String str) =>
    SupportListModel.fromJson(json.decode(str));

String supportListModelToJson(SupportListModel data) =>
    json.encode(data.toJson());

class SupportListModel {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  final List<Datum>? data;

  final dynamic err;

  SupportListModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory SupportListModel.fromJson(Map<String, dynamic> json) =>
      SupportListModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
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

class Datum {
  final int? id;
  final int? user_id;
  final String? subject;
  final String? message;
  final String? user_type;
  final int? department_id;
  final int? store_id;
  final String? attachments;
  final String? status;
  final DateTime?  created_at;
  final DateTime?  updated_at;
  List? adminSupportTicketReply;
  final Store? store;
  final Department? department;

  Datum(
      { this.id,
        this.user_id,
        this.subject,
        this.message,
        this.user_type,
        this.department_id,
        this.store_id,
        this.attachments,
        this.status,
        this.created_at,
        this.updated_at,
        this.adminSupportTicketReply,
        this.store,
        this.department,                  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    user_id: json["user_id"],
    subject: json["subject"],
    message: json["message"],
    user_type: json["user_type"],
    department_id: json["department_id"],
    store_id: json["store_id"],
    attachments: json["attachments"],
    status: json["status"],
    created_at: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updated_at: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    adminSupportTicketReply: json["adminSupportTicketReply"] == null
        ? []
        : List<AdminSupportTicketReply>.from(
        json["adminSupportTicketReply"]!.map((x) => AdminSupportTicketReply.fromJson(x))),
    store: json["store"] == null ? null : Store.fromJson(json["store"]),
    department: json["department"] == null
        ? null
        : Department.fromJson(json["department"]),

  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": user_id,
    "subject": subject,
    "message": message,
    "user_type": user_type,
    "department_id": department_id,
    "store_id": store_id,
    "attachments": attachments,
    "status": status,
    "created_at": created_at?.toIso8601String(),
    "updated_at": updated_at?.toIso8601String(),
    "adminSupportTicketReply": adminSupportTicketReply == null
        ? []
        : List<dynamic>.from(adminSupportTicketReply!.map((x) => x.toJson())),
    "store": store?.toJson(),
    "department": department?.toJson(),
  };
}

class AdminSupportTicketReply {
  final String? images;

  AdminSupportTicketReply({
    this.images,
  });

  factory AdminSupportTicketReply.fromJson(Map<String, dynamic> json) => AdminSupportTicketReply(
    images: json["images"],
  );

  Map<String, dynamic> toJson() => {
    "images": images,
  };
}

class Department {
  final int? departmentId;
  final String? name;

  Department({
    this.departmentId,
    this.name,
  });

  factory Department.fromJson(Map<String, dynamic> json) => Department(
    departmentId: json["department_id"],
    name: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "department_id": departmentId,
    "name": name,
  };
}



class Store {
  final int? id;
  final String? storeName;

  Store({
    this.id,
    this.storeName,
  });

  factory Store.fromJson(Map<String, dynamic> json) => Store(
    id: json["id"],
    storeName: json["store_name"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "store_name": storeName,
  };
}
