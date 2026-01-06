import 'dart:convert';

VersionDetailModel issueDetailModelFromJson(String str) =>
    VersionDetailModel.fromJson(json.decode(str));

String issueDetailModelToJson(VersionDetailModel data) =>
    json.encode(data.toJson());

class VersionDetailModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  VersionDetailModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory VersionDetailModel.fromJson(Map<String, dynamic> json) =>
      VersionDetailModel(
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
  String? file_path;
  String? version_number;
  String? description;
  bool? is_force_update;
  String? created_at;
  Data(
      {this.id,
      this.description,
      this.file_path,
      this.version_number,
      this.is_force_update,
      this.created_at});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
      id: json["id"],
      file_path: json["file_path"],
      description: json["description"],
      version_number: json["version_number"],
      is_force_update: json["is_force_update"],
      created_at: json["created_at"]);

  Map<String, dynamic> toJson() => {
    "id": id,
    "file_path": file_path,
    "description": description,
    "version_number": version_number,
    "is_force_update": is_force_update,
    "created_at": created_at
  };

}
