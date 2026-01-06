import 'dart:convert';

IssueDetailModel issueDetailModelFromJson(String str) =>
    IssueDetailModel.fromJson(json.decode(str));

String issueDetailModelToJson(IssueDetailModel data) =>
    json.encode(data.toJson());

class IssueDetailModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  IssueDetailModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory IssueDetailModel.fromJson(Map<String, dynamic> json) =>
      IssueDetailModel(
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
  int? id;
  String? title;
  String? description;
  String? status;
  int? isApprove;
  String? issue_type;
  int? resolvedBy;
  dynamic completedOn;
  dynamic approveBy;
  int? assignByUserId;
  int? assignToUserId;
  DateTime? createdAt;
  AssignUser? assignByUser;
  AssignUser? assignToUser;
  List<IssueImage>? issueImages;
  Store? store;
  Department? department;
  List<Comment>? comment;
  final Store? yourstore;
  final Department? yourdepartment;
  Yoursubdepartment? subdepartment;
  Yoursubdepartment? yoursubdepartment;

  Data(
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
      this.assignToUser,
      this.issueImages,
      this.store,
      this.issue_type,
      this.department,
      this.comment,
      this.yourstore,
      this.subdepartment,
      this.yoursubdepartment,
      this.yourdepartment});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        title: json["title"],
        description: json["description"],
        status: json["status"],
        isApprove: json["is_approve"],
        resolvedBy: json["resolved_by"],
        completedOn: json["completed_on"],
        approveBy: json["approve_by"],
        assignByUserId: json["assign_by_user_id"],
        assignToUserId: json["assign_to_user_id"],
        issue_type: json["issue_type"],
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
        subdepartment: json["subdepartment"] == null
            ? null
            : Yoursubdepartment.fromJson(json["subdepartment"]),
        yoursubdepartment: json["yoursubdepartment"] == null
            ? null
            : Yoursubdepartment.fromJson(json["yoursubdepartment"]),
        comment: json["comment"] == null
            ? []
            : List<Comment>.from(
                json["comment"]!.map((x) => Comment.fromJson(x))),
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
        "issue_type": issue_type,
        "created_at": createdAt?.toIso8601String(),
        "assign_by_user": assignByUser?.toJson(),
        "assign_to_user": assignToUser?.toJson(),
        "issue_images": issueImages == null
            ? []
            : List<dynamic>.from(issueImages!.map((x) => x.toJson())),
        "store": store?.toJson(),
        "department": department?.toJson(),
        "yoursubdepartment": yoursubdepartment?.toJson(),
        "subdepartment": subdepartment?.toJson(),
        "comment": comment == null
            ? []
            : List<dynamic>.from(comment!.map((x) => x.toJson())),
      };
}

class AssignUser {
  String? name;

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

class Comment {
  List<CommentAttachment>? commentAttachment;
  String? commentId;
  int? userId;
  int? taskId;
  int? issueId;
  String? type;
  String? userType;
  String? commentTitle;
  String? commentDescription;
  DateTime? dateTime;
  DateTime? createdAt;
  DateTime? updatedAt;
  User? user;

  Comment(
      {this.commentAttachment,
      this.commentId,
      this.userId,
      this.taskId,
      this.issueId,
      this.type,
      this.userType,
      this.commentTitle,
      this.commentDescription,
      this.dateTime,
      this.createdAt,
      this.updatedAt,
      this.user});

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
      commentAttachment: json["comment_attachment"] == null
          ? []
          : List<CommentAttachment>.from(json["comment_attachment"]!
              .map((x) => CommentAttachment.fromJson(x))),
      commentId: json["comment_id"],
      userId: json["user_id"],
      taskId: json["task_id"],
      issueId: json["issue_id"],
      type: json["type"],
      userType: json["user_type"],
      commentTitle: json["comment_title"],
      commentDescription: json["comment_description"],
      dateTime:
          json["dateTime"] == null ? null : DateTime.parse(json["dateTime"]),
      createdAt: json["created_at"] == null
          ? null
          : DateTime.parse(json["created_at"]),
      updatedAt: json["updated_at"] == null
          ? null
          : DateTime.parse(json["updated_at"]),
      user: json['user'] != null ? new User.fromJson(json['user']) : null);

  Map<String, dynamic> toJson() => {
        "comment_attachment": commentAttachment == null
            ? []
            : List<dynamic>.from(commentAttachment!.map((x) => x.toJson())),
        "comment_id": commentId,
        "user_id": userId,
        "task_id": taskId,
        "issue_id": issueId,
        "type": type,
        "user_type": userType,
        "comment_title": commentTitle,
        "comment_description": commentDescription,
        "dateTime": dateTime?.toIso8601String(),
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
      };
}

class User {
  final String? name;
  final int? userType;
  final String? role;

  User({
    this.name,
    this.userType,
    this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        name: json["name"],
        userType: json["user_type"] != null
            ? (json["user_type"] is int
                ? json["user_type"]
                : int.tryParse(json["user_type"].toString()))
            : null,
        role: json["role"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "user_type": userType,
        "role": role,
      };
}

class CommentAttachment {
  String? commentAttachment;

  CommentAttachment({
    this.commentAttachment,
  });

  factory CommentAttachment.fromJson(Map<String, dynamic> json) =>
      CommentAttachment(
        commentAttachment: json["comment_attachment"],
      );

  Map<String, dynamic> toJson() => {
        "comment_attachment": commentAttachment,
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

class IssueImage {
  String? images;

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

class Yoursubdepartment {
  int? subDepartmentId;
  String? name;

  Yoursubdepartment({this.subDepartmentId, this.name});

  Yoursubdepartment.fromJson(Map<String, dynamic> json) {
    subDepartmentId = json['sub_department_id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['sub_department_id'] = this.subDepartmentId;
    data['name'] = this.name;
    return data;
  }
}

class Yourdepartment {
  int? departmentId;
  String? name;

  Yourdepartment({this.departmentId, this.name});

  Yourdepartment.fromJson(Map<String, dynamic> json) {
    departmentId = json['department_id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['department_id'] = this.departmentId;
    data['name'] = this.name;
    return data;
  }
}
