import 'dart:convert';

TaskDetailModel taskDetailModelFromJson(String str) =>
    TaskDetailModel.fromJson(json.decode(str));

String taskDetailModelToJson(TaskDetailModel data) =>
    json.encode(data.toJson());

class TaskDetailModel {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  final Data? data;
  final dynamic err;

  TaskDetailModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory TaskDetailModel.fromJson(Map<String, dynamic> json) =>
      TaskDetailModel(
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
  final int? id;
  final String? task_id;
  final String? task_schedule_id;
  final String? taskDate;
  final String? task_type;
  final TasksList? task;
  final bool? locationStatus;
  final String? subStatus;
  final List<TaskAssignUser>? taskAssignUser;
  TaskAssign? task_assign;
  final List<Comment>? comment;
  String? status;

  Data(
      {this.id,
      this.task_id,
      this.task_schedule_id,
      this.task,
      this.locationStatus,
      this.taskAssignUser,
      this.task_assign,
      this.comment,
      this.taskDate,
      this.task_type,
      this.subStatus,
      this.status});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
      id: json["id"],
      task_id: json["task_id"].toString(),
      task_schedule_id: json["task_schedule_id"],
      task: TasksList.fromJson(json["task"]),
      locationStatus: json["location_status"],
      taskAssignUser: json["taskAssignUser"] == null
          ? []
          : List<TaskAssignUser>.from(
              json["taskAssignUser"]!.map((x) => TaskAssignUser.fromJson(x))),
      task_assign: json["task_assign"] == null
          ? null
          : TaskAssign.fromJson(json["task_assign"]),
      comment: json["comment"] == null
          ? []
          : List<Comment>.from(
              json["comment"]!.map((x) => Comment.fromJson(x))),
      taskDate: json["task_date"],
      task_type: json["task_type"],
      status: json["status"] ?? "",
      subStatus: json["sub_status"]);

  Map<String, dynamic> toJson() => {
        "id": id,
        "task_id": task_id,
        "task_schedule_id": task_schedule_id,
        "task": task,
        "location_status": locationStatus,
        "taskAssignUser": taskAssignUser == null
            ? []
            : List<dynamic>.from(taskAssignUser!.map((x) => x.toJson())),
        "task_assign": task_assign,
        "comment": comment == null
            ? []
            : List<dynamic>.from(comment!.map((x) => x.toJson())),
        "taskDate": taskDate,
        "task_type": task_type,
        "status": status,
        "subStatus": subStatus
      };
}

class TaskAssign {
  final int? id;
  final int? task_id;
  final int? user_id;
  final int? group_id;
  final int? store_id;
  final String? task_schedule_id;
  final String? task_assign_date;
  final String? end_time;
  final String? status;
  final String? sub_status;
  final String? approve_status;
  final String? completed_at;
  final String? closed_at;
  final DateTime? created_at;
  final DateTime? updated_at;
  final bool? isModified;
  final List<ChecklistItem>? checklist;
  User? user;
  User? update_user;

  TaskAssign(
      {this.id,
      this.task_id,
      this.user_id,
      this.group_id,
      this.store_id,
      this.task_schedule_id,
      this.task_assign_date,
      this.end_time,
      this.status,
      this.sub_status,
      this.approve_status,
      this.completed_at,
      this.closed_at,
      this.isModified,
      this.created_at,
      this.updated_at,
      this.checklist,
      this.update_user,
      this.user});

  factory TaskAssign.fromJson(Map<String, dynamic> json) => TaskAssign(
      id: json["id"],
      task_id: json["task_id"],
      user_id: json["user_id"],
      group_id: json["group_id"],
      store_id: json["store_id"],
      task_schedule_id: json["task_schedule_id"],
      task_assign_date: json["task_assign_date"],
      end_time: json["end_time"],
      status: json["status"],
      sub_status: json["sub_status"],
      approve_status: json["approve_status"],
      completed_at: json["completed_at"],
      closed_at: json["closed_at"],
      isModified: json["isModified"] is int
          ? (json["isModified"] == 1)
          : json["isModified"],
      created_at: json["created_at"] == null
          ? null
          : DateTime.parse(json["created_at"]),
      updated_at: json["updated_at"] == null
          ? null
          : DateTime.parse(json["updated_at"]),
      checklist: json["checklist"] == null
          ? null
          : (json["checklist"] is String
              ? List<ChecklistItem>.from(jsonDecode(json["checklist"])
                  .map((x) => ChecklistItem.fromJson(x)))
              : List<ChecklistItem>.from(
                  json["checklist"].map((x) => ChecklistItem.fromJson(x)))),
      user: json['user'] != null ? new User.fromJson(json['user']) : null,
      update_user: json['update_user'] != null
          ? new User.fromJson(json['update_user'])
          : null);

  Map<String, dynamic> toJson() => {
        "id": id,
        "task_id": task_id,
        "user_id": user_id,
        "group_id": group_id,
        "store_id": store_id,
        "task_schedule_id": task_schedule_id,
        "task_assign_date": task_assign_date,
        "end_time": end_time,
        "status": status,
        "sub_status": sub_status,
        "approve_status": approve_status,
        "completed_at": completed_at,
        "closed_at": closed_at,
        "created_at": created_at?.toIso8601String(),
        "updated_at": updated_at?.toIso8601String(),
        "checklist": checklist == null
            ? null
            : List<dynamic>.from(checklist!.map((x) => x.toJson())),
        "user": user?.toJson(),
      };
}

class TasksList {
  final String? taskName;
  final String? taskDescription;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? fromTime;
  final String? toTime;
  final String? intervals;
  final String? intervalCustom;
  final bool? locationStatus;
  final List<TaskImage>? taskImage;
  final int? createdBy;
  final CreatedByUser? createdByUser;
  final String? taskAssigneeType;
  final dynamic validation; // Can be String or List

  TasksList(
      {this.taskName,
      this.taskDescription,
      this.startDate,
      this.taskImage,
      this.endDate,
      this.fromTime,
      this.toTime,
      this.intervals,
      this.locationStatus,
      this.intervalCustom,
      this.createdBy,
      this.createdByUser,
      this.taskAssigneeType,
      this.validation});

  factory TasksList.fromJson(Map<String, dynamic> json) => TasksList(
      taskName: json["task_name"],
      taskDescription: json["task_description"],
      locationStatus: json["location_status"] is int
          ? (json["location_status"] == 1)
          : json["location_status"],
      startDate: json["start_date"] == null
          ? null
          : DateTime.parse(json["start_date"]),
      endDate:
          json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
      fromTime: json["from_time"],
      toTime: json["to_time"],
      intervals: json["intervals"],
      taskImage: json["taskImage"] == null
          ? []
          : List<TaskImage>.from(
              json["taskImage"]!.map((x) => TaskImage.fromJson(x))),
      intervalCustom: json["interval_custom"],
      createdBy: json["created_by"],
      createdByUser: json["created_by_user"] == null
          ? null
          : CreatedByUser.fromJson(json["created_by_user"]),
      taskAssigneeType: json["task_assignee_type"],
      validation: json["validation"]);

  Map<String, dynamic> toJson() => {
        "task_name": taskName,
        "task_description": taskDescription,
        "start_date":
            "${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}",
        "end_date":
            "${endDate!.year.toString().padLeft(4, '0')}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}",
        "from_time": fromTime,
        "to_time": toTime,
        "intervals": intervals,
        "taskImage": taskImage == null
            ? []
            : List<TaskImage>.from(taskImage!.map((x) => x.toJson())),
        "interval_custom": intervalCustom,
        "locationStatus": locationStatus,
        "task_assignee_type": taskAssigneeType,
        "validation": validation
      };
}

class Comment {
  final List<CommentAttachment>? commentAttachment;
  final String? commentId;
  final int? userId;
  final int? taskId;
  final dynamic issueId;
  final String? type;
  final String? userType;
  final String? commentTitle;
  final String? commentDescription;
  final DateTime? dateTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? isValidation;
  final String? parentId;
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
      this.isValidation,
      this.parentId,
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
      isValidation: json["is_validation"] == null
          ? null
          : (json["is_validation"] == 1 || json["is_validation"] == true),
      parentId: json["parent_id"],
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
        "is_validation": isValidation == null ? null : (isValidation! ? 1 : 0),
        "parent_id": parentId,
        "user": user?.toJson(),
      };
}

class CommentAttachment {
  final String? commentAttachment;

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

class TaskAssignUser {
  final int? id;
  final int? taskId;
  final int? userId;
  bool? isRemove;
  final String? userType;
  final dynamic groupId;
  final dynamic status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  String? sub_status;
  User? user;

  TaskAssignUser(
      {this.id,
      this.taskId,
      this.userId,
      this.isRemove,
      this.groupId,
      this.status,
      this.createdAt,
      this.userType,
      this.updatedAt,
      this.user,
      this.sub_status});

  factory TaskAssignUser.fromJson(Map<String, dynamic> json) => TaskAssignUser(
        id: json["id"],
        taskId: json["task_id"],
        userId: json["user_id"],
        isRemove: false,
        groupId: json["group_id"],
        status: json["status"],
        userType: json["user_type"],
        sub_status: json["sub_status"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "task_id": taskId,
        "user_id": userId,
        "isRemove": isRemove,
        "group_id": groupId,
        "status": status,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "sub_status": sub_status,
        "userType": userType
      };
}

class User {
  final String? name;
  final int? userType;
  final String? username;
  final String? role;

  User({this.name, this.userType, this.username, this.role});

  factory User.fromJson(Map<String, dynamic> json) => User(
        name: json["name"],
        userType: json["user_type"] is String
            ? int.tryParse(json["user_type"])
            : json["user_type"],
        username: json["username"] ?? "",
        role: json["role"],
      );

  Map<String, dynamic> toJson() =>
      {"name": name, "user_type": userType, "username": username, "role": role};
}

class TaskImage {
  final String? images;

  TaskImage({this.images});

  factory TaskImage.fromJson(Map<String, dynamic> json) =>
      TaskImage(images: json["images"]);

  Map<String, dynamic> toJson() => {
        "images": images,
      };
}

class CreatedByUser {
  final String? name;
  final int? userType;
  final String? username;
  final String? role;

  CreatedByUser({this.name, this.userType, this.username, this.role});

  factory CreatedByUser.fromJson(Map<String, dynamic> json) => CreatedByUser(
        name: json["name"],
        userType: json["user_type"] is String
            ? int.tryParse(json["user_type"])
            : json["user_type"],
        username: json["username"] ?? "",
        role: json["role"],
      );

  Map<String, dynamic> toJson() =>
      {"name": name, "user_type": userType, "username": username, "role": role};
}

class ChecklistItem {
  final String? name;
  final bool? completed;

  ChecklistItem({this.name, this.completed});

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        name: json["name"],
        completed: json["completed"] ?? false,
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "completed": completed ?? false,
      };
}
