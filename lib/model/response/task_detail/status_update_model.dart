import 'dart:convert';

StatusUpdateModel statusUpdateModelFromJson(String str) => StatusUpdateModel.fromJson(json.decode(str));

String statusUpdateModelToJson(StatusUpdateModel data) => json.encode(data.toJson());

class StatusUpdateModel {
  final String? taskId;
  final String? userId;
  final String? userType;
  final String? status;

  StatusUpdateModel({
    this.taskId,
    this.userId,
    this.userType,
    this.status,
  });

  factory StatusUpdateModel.fromJson(Map<String, dynamic> json) => StatusUpdateModel(
        taskId: json["taskId"],
        userId: json["user_id"],
        userType: json["userType"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "taskId": taskId,
        "user_id": userId,
        "userType": userType,
        "status": status,
      };
}
