import 'dart:convert';

SupportDetailModel supportDetailModelFromJson(String str) =>
    SupportDetailModel.fromJson(json.decode(str));

String supportDetailModelToJson(SupportDetailModel data) =>
    json.encode(data.toJson());

class SupportDetailModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Datum? data;

  dynamic err;

  SupportDetailModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory SupportDetailModel.fromJson(Map<String, dynamic> json) =>
      SupportDetailModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Datum.fromJson(json["data"]),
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
  final DateTime? created_at;
  final DateTime? updated_at;
  final List<AdminSupportTicketReply>? adminSupportTicketReply;
  final Store? store;
  final Department? department;

  Datum({
    this.id,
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
    this.department,
  });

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
                json["adminSupportTicketReply"]!
                    .map((x) => AdminSupportTicketReply.fromJson(x))),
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
            : List<dynamic>.from(
                adminSupportTicketReply!.map((x) => x.toJson())),
        "store": store?.toJson(),
        "department": department?.toJson(),
      };
}

class AdminSupportTicketReply {
  final int? id;
  final int? admin_support_ticket_id;
  final int? admin_user_id;
  final int? user_id;
  final String? subject;
  final String? message;
  final String? attachments;
  final String? user_type;
  final String? reply_by;
  final String? created_at;
  final String? updated_at;
  final AdminUser? adminUser;
  final dynamic? user;

  AdminSupportTicketReply(
      {this.id,
      this.admin_support_ticket_id,
      this.admin_user_id,
      this.user_id,
      this.subject,
      this.message,
      this.attachments,
      this.user_type,
      this.reply_by,
      this.created_at,
      this.updated_at,
      this.adminUser,
      this.user});

  factory AdminSupportTicketReply.fromJson(Map<String, dynamic> json) =>
      AdminSupportTicketReply(
        id: json["id"],
        admin_support_ticket_id: json["admin_support_ticket_id"],
        admin_user_id: json["admin_user_id"],
        user_id: json["user_id"],
        subject: json["subject"],
        message: json["message"],
        attachments: json["attachments"],
        user_type: json["user_type"],
        reply_by: json["reply_by"],
        created_at: json["created_at"],
        updated_at: json["updated_at"],
        adminUser: json["adminUser"] == null
            ? null
            : AdminUser.fromJson(json["adminUser"]),
        user: json["user"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "admin_support_ticket_id": admin_support_ticket_id,
        "admin_user_id": admin_user_id,
        "user_id": user_id,
        "subject": subject,
        "message": message,
        "attachments": attachments,
        "user_type": user_type,
        "reply_by": reply_by,
        "created_at": created_at,
        "updated_at": updated_at,
        "adminUser": adminUser?.toJson(),
        "user": user,
      };
}

class Department {
  int? departmentId;
  String? name;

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

class AdminUser {
  int? user_id;
  String? username;
  String? name;

  AdminUser({
    this.user_id,
    this.username,
    this.name,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) => AdminUser(
        user_id: json["user_id"],
        username: json["username"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "user_id": user_id,
        "username": username,
        "name": name,
      };
}

class Store {
  int? id;
  String? storeName;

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
