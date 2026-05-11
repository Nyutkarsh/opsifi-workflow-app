import 'dart:convert';

IssueListModel issueListModelFromJson(String str) =>
    IssueListModel.fromJson(json.decode(str));

String issueListModelToJson(IssueListModel data) => json.encode(data.toJson());

class IssueListModel {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  final List<Datum>? data;
  final dynamic err;

  IssueListModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory IssueListModel.fromJson(Map<String, dynamic> json) => IssueListModel(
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
  final String? title;
  final String? description;
  final String? status;
  final int? isApprove;
  final int? resolvedBy;
  final dynamic completedOn;
  final dynamic approveBy;
  final String? issue_type;
  final int? assignByUserId;
  final int? assignToUserId;
  final DateTime? createdAt;
  final AssignUser? assignByUser;
  final AssignUser? assignToUser;
  final List<IssueImage>? issueImages;
  final Store? store;
  final Department? department;
  final Store? yourstore;
  final Department? yourdepartment;

  Datum(
      {this.id,
      this.title,
      this.description,
      this.status,
      this.isApprove,
      this.resolvedBy,
      this.completedOn,
      this.approveBy,
      this.assignByUserId,
      this.assignToUserId,
      this.createdAt,
      this.assignByUser,
      this.issue_type,
      this.assignToUser,
      this.issueImages,
      this.store,
      this.department,
      this.yourstore,
      this.yourdepartment});

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        title: json["title"],
        description: json["description"],
        status: json["status"],
        isApprove: json["is_approve"],
        resolvedBy: json["resolved_by"],
        completedOn: json["completed_on"],
        issue_type: json["issue_type"],
        approveBy: json["approve_by"],
        assignByUserId: json["assign_by_user_id"],
        assignToUserId: json["assign_to_user_id"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        assignByUser: json["assign_by_user"] == null
            ? null
            : AssignUser.fromJson(json["assign_by_user"]),
        assignToUser: json["assign_to_user"] == null
            ? null
            : AssignUser.fromJson(json["assign_to_user"]),
        issueImages: json["issue_images"] == null
            ? []
            : List<IssueImage>.from(
                json["issue_images"]!.map((x) => IssueImage.fromJson(x))),
        store: json["store"] == null ? null : Store.fromJson(json["store"]),
        department: json["department"] == null
            ? null
            : Department.fromJson(json["department"]),
        yourstore: json["yourstore"] == null
            ? null
            : Store.fromJson(json["yourstore"]),
        yourdepartment: json["yourdepartment"] == null
            ? null
            : Department.fromJson(json["yourdepartment"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "description": description,
        "status": status,
        "is_approve": isApprove,
        "resolved_by": resolvedBy,
        "completed_on": completedOn,
        "approve_by": approveBy,
        "assign_by_user_id": assignByUserId,
        "assign_to_user_id": assignToUserId,
        "created_at": createdAt?.toIso8601String(),
        "assign_by_user": assignByUser?.toJson(),
        "assign_to_user": assignToUser?.toJson(),
        "issue_type": issue_type,
        "issue_images": issueImages == null
            ? []
            : List<dynamic>.from(issueImages!.map((x) => x.toJson())),
        "store": store?.toJson(),
        "department": department?.toJson(),
      };
}

class AssignUser {
  final String? name;

  AssignUser({
    this.name,
  });

  factory AssignUser.fromJson(Map<String, dynamic> json) => AssignUser(
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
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

class IssueImage {
  final String? images;

  IssueImage({
    this.images,
  });

  factory IssueImage.fromJson(Map<String, dynamic> json) => IssueImage(
        images: json["images"],
      );

  Map<String, dynamic> toJson() => {
        "images": images,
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
