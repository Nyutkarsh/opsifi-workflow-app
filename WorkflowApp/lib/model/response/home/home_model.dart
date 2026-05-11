import 'dart:convert';

HomeResponseModel homeResponseModelFromJson(String str) =>
    HomeResponseModel.fromJson(json.decode(str));

String homeResponseModelToJson(HomeResponseModel data) =>
    json.encode(data.toJson());

class HomeResponseModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  HomeResponseModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory HomeResponseModel.fromJson(Map<String, dynamic> json) =>
      HomeResponseModel(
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
  List<Grid>? grid;
  String? date;
  int? regularTasksCounr;
  int? irregularTasksCounr;
  List<TasksItem>? irregularTasksList;
  List<TasksItem>? regularTasksList;

  Data(
      {this.grid,
      this.date,
      this.irregularTasksList,
      this.regularTasksList,
      this.irregularTasksCounr,
      this.regularTasksCounr});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        grid: json["grid"] == null
            ? []
            : List<Grid>.from(json["grid"]!.map((x) => Grid.fromJson(x))),
        date: json["date"],
        irregularTasksList: json["irregularTasksList"] == null
            ? []
            : List<TasksItem>.from(
                json["irregularTasksList"]!.map((x) => TasksItem.fromJson(x))),
        regularTasksList: json["regularTasksList"] == null
            ? []
            : List<TasksItem>.from(
                json["regularTasksList"]!.map((x) => TasksItem.fromJson(x))),
        irregularTasksCounr: json["irregularTasksCounr"] ?? 0,
        regularTasksCounr: json["regularTasksCounr"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "grid": grid == null
            ? []
            : List<dynamic>.from(grid!.map((x) => x.toJson())),
        "date": date,
        "irregularTasksList": irregularTasksList == null
            ? []
            : List<dynamic>.from(irregularTasksList!.map((x) => x.toJson())),
        "regularTasksList": regularTasksList == null
            ? []
            : List<dynamic>.from(regularTasksList!.map((x) => x.toJson())),
      };
}

class Grid {
  String? key;
  int? value;
  String? imageLink;

  Grid({
    this.key,
    this.value,
    this.imageLink,
  });

  factory Grid.fromJson(Map<String, dynamic> json) => Grid(
        key: json["key"],
        value: json["value"],
        imageLink: json["imageLink"],
      );

  Map<String, dynamic> toJson() => {
        "key": key,
        "value": value,
        "imageLink": imageLink,
      };
}

class HomeTasksList {
  int? taskId;
  String? taskName;
  String? taskDiscription;
  DateTime? date;
  DateTime? endDate;
  String? fromTime;
  String? toTime;
  bool? locationStatus;

  HomeTasksList({
    this.taskId,
    this.taskName,
    this.taskDiscription,
    this.date,
    this.endDate,
    this.fromTime,
    this.toTime,
    this.locationStatus,
  });

  factory HomeTasksList.fromJson(Map<String, dynamic> json) => HomeTasksList(
        taskId: json["id"],
        taskName: json["task_name"],
        taskDiscription: json["task_description"],
        date: json["start_date"] == null
            ? null
            : DateTime.parse(json["start_date"]),
        endDate:
            json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
        fromTime: json["from_time"],
        toTime: json["to_time"],
        locationStatus: json["location_status"],
      );

  Map<String, dynamic> toJson() => {
        "id": taskId,
        "task_name": taskName,
        "taskDiscription": taskDiscription,
        "start_date":
            "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "end_date":
            "${endDate!.year.toString().padLeft(4, '0')}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}",
        "from_time": fromTime,
        "to_time": toTime,
        "location_status": locationStatus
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
  List<TaskAssign>? taskAssign;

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
      this.taskAssign,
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
      taskAssign: json["taskAssignUser"] == null
          ? []
          : List<TaskAssign>.from(
              json["taskAssignUser"]!.map((x) => TaskAssign.fromJson(x))),
      task: json["task"] == null ? null : TasksList.fromJson(json["task"]));

  Map<String, dynamic> toJson() => {
        "id": id,
        "task_id": task_id,
        "task_schedule_id": task_schedule_id,
        "task_date": task_date,
        "end_time": end_time,
        "task_type": task_type,
        "status": status,
        "sub_status": sub_status,
        "taskAssign": taskAssign == null
            ? []
            : List<dynamic>.from(taskAssign!.map((x) => x.toJson())),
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

  TasksList({
    this.taskName,
    this.taskDescription,
    this.startDate,
    this.endDate,
    this.fromTime,
    this.toTime,
    this.intervals,
    this.intervalCustom,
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
      };
}

class TaskAssign {
  final int? id;
  final int? taskId;
  final int? userId;
  final String? userType;
  final dynamic groupId;
  final dynamic status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final User? user;

  TaskAssign(
      {this.id,
      this.taskId,
      this.userId,
      this.groupId,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.user,
      this.userType});

  factory TaskAssign.fromJson(Map<String, dynamic> json) => TaskAssign(
        id: json["id"],
        taskId: json["task_id"],
        userId: json["user_id"],
        groupId: json["group_id"],
        status: json["status"],
        userType: json["user_type"],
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
        "group_id": groupId,
        "status": status,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "userType": userType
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
