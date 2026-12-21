// To parse this JSON data, do
//
//     final taskListModel = taskListModelFromJson(jsonString);

import 'dart:convert';

import 'package:opsifi_flutter/model/response/task_detail/task_detail_model.dart';

TaskListModel taskListModelFromJson(String str) =>
    TaskListModel.fromJson(json.decode(str));

String taskListModelToJson(TaskListModel data) => json.encode(data.toJson());

class TaskListModel {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  final Data? data;
  final dynamic err;

  TaskListModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory TaskListModel.fromJson(Map<String, dynamic> json) => TaskListModel(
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

class IrregularTasksList {
  List<TasksList>? data;
  IrregularTasksList({
    this.data,
  });
}

class Data {
  List<TasksItem>? irregularTasksList;
  List<TasksItem>? regularTasksList;
  int? totalIrregularTasks;
  int? totalRegularTasks;
  Data({
    this.irregularTasksList,
    this.regularTasksList,
    this.totalIrregularTasks,
    this.totalRegularTasks,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
      irregularTasksList: json["irregularTasksList"]["data"] == null
          ? []
          : List<TasksItem>.from(json["irregularTasksList"]["data"]!
              .map((x) => TasksItem.fromJson(x))),
      regularTasksList: json["regularTasksList"]["data"] == null
          ? []
          : List<TasksItem>.from(json["regularTasksList"]["data"]!
              .map((x) => TasksItem.fromJson(x))),
      totalIrregularTasks: json["irregularTasksList"]["pagination"] == null
          ? 0
          : json["irregularTasksList"]["pagination"]["total"],
      totalRegularTasks: json["regularTasksList"]["pagination"] == null
          ? 0
          : json["regularTasksList"]["pagination"]["total"]);

  Map<String, dynamic> toJson() => {
        "irregularTasksList": irregularTasksList == null
            ? []
            : List<dynamic>.from(irregularTasksList!.map((x) => x.toJson())),
        "regularTasksList": regularTasksList == null
            ? []
            : List<dynamic>.from(regularTasksList!.map((x) => x.toJson())),
        "totalIrregularTasks": totalIrregularTasks,
        "totalRegularTasks": totalRegularTasks
      };
}

class TasksItem {
  final int? id;
  final int? task_id;
  final String? task_schedule_id;
  final String? task_date;
  final String? end_time;
  final String? task_type;
  final String? status;
  final String? sub_status;
  List<TaskAssignUser>? taskAssignUser;
  TaskAssign? task_assign;
  TasksList? task;

  TasksItem(
      {this.id,
      this.task_id,
      this.task_schedule_id,
      this.task_date,
      this.end_time,
      this.task_type,
      this.status,
      this.sub_status,
      this.taskAssignUser,
      this.task_assign,
      this.task});
  factory TasksItem.fromJson(Map<String, dynamic> json) => TasksItem(
        id: json["id"],
        task_id: json["task_id"],
        task_schedule_id: json["task_schedule_id"],
        task_date: json["task_date"],
        end_time: json["end_time"],
        task_type: json["task_type"],
        status: json["status"],
        sub_status: json["sub_status"],
        taskAssignUser: json["taskAssignUser"] == null
            ? []
            : List<TaskAssignUser>.from(
                json["taskAssignUser"]!.map((x) => TaskAssignUser.fromJson(x))),
        task_assign: json["task_assign"] == null
            ? null
            : TaskAssign.fromJson(json["task_assign"]),
        task: json["task"] == null ? null : TasksList.fromJson(json["task"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "task_id": task_id,
        "task_schedule_id": task_schedule_id,
        "task_date": task_date,
        "end_time": end_time,
        "task_type": task_type,
        "status": status,
        "sub_status": sub_status,
        "taskAssignUser": taskAssignUser == null
            ? []
            : List<dynamic>.from(taskAssignUser!.map((x) => x.toJson())),
        "task_assign": task_assign,
        "task": task,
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
  final int? createdBy;
  final CreatedByUser? createdByUser;
  final int? priority;

  TasksList({
    this.taskName,
    this.taskDescription,
    this.startDate,
    this.endDate,
    this.fromTime,
    this.toTime,
    this.intervals,
    this.intervalCustom,
    this.createdBy,
    this.createdByUser,
    this.priority,
  });

  factory TasksList.fromJson(Map<String, dynamic> json) => TasksList(
        taskName: json["task_name"],
        taskDescription: json["task_description"],
        startDate: json["start_date"] == null
            ? null
            : DateTime.parse(json["start_date"]),
        endDate:
            json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
        fromTime: json["from_time"],
        toTime: json["to_time"],
        intervals: json["intervals"],
        intervalCustom: json["interval_custom"],
        createdBy: json["created_by"],
        createdByUser: json["created_by_user"] == null
            ? null
            : CreatedByUser.fromJson(json["created_by_user"]),
        priority: json["priority"] is String
            ? int.tryParse(json["priority"])
            : json["priority"],
      );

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
        "interval_custom": intervalCustom,
        "created_by": createdBy,
        "created_by_user": createdByUser?.toJson(),
        "priority": priority,
      };
}

class CreatedByUser {
  final String? name;
  final String? userType;
  final String? username;
  final String? role;

  CreatedByUser({
    this.name,
    this.userType,
    this.username,
    this.role,
  });

  factory CreatedByUser.fromJson(Map<String, dynamic> json) => CreatedByUser(
        name: json["name"],
        userType: json["user_type"]?.toString(),
        username: json["username"],
        role: json["role"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "user_type": userType,
        "username": username,
        "role": role,
      };
}

class User {
  final String? name;
  final int? userType;

  User({
    this.name,
    this.userType,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        name: json["name"],
        userType: json["user_type"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "user_type": userType,
      };
}
