import 'dart:convert';

DeparmentListResponse deparmentListResponseFromJson(String str) =>
    DeparmentListResponse.fromJson(json.decode(str));

String deparmentListResponseToJson(DeparmentListResponse data) =>
    json.encode(data.toJson());

class DeparmentListResponse {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  List<DepartmentData>? data;
  final dynamic err;

  DeparmentListResponse({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory DeparmentListResponse.fromJson(Map<String, dynamic> json) =>
      DeparmentListResponse(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<DepartmentData>.from(
                json["data"]!.map((x) => DepartmentData.fromJson(x))),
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

class DepartmentData {
  final int? departmentId;
  final String? name;

  DepartmentData({
    this.departmentId,
    this.name,
  });

  factory DepartmentData.fromJson(Map<String, dynamic> json) => DepartmentData(
        departmentId: json["department_id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "department_id": departmentId,
        "name": name,
      };
}
