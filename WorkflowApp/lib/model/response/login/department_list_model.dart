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
  final DepartmentDataWrapper? data;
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
            ? null
            : DepartmentDataWrapper.fromJson(json["data"]),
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

class DepartmentDataWrapper {
  final List<DepartmentData>? data;
  final MetaData? meta;

  DepartmentDataWrapper({
    this.data,
    this.meta,
  });

  factory DepartmentDataWrapper.fromJson(Map<String, dynamic> json) =>
      DepartmentDataWrapper(
        data: json["data"] == null
            ? []
            : List<DepartmentData>.from(
                json["data"].map((x) => DepartmentData.fromJson(x))),
        meta: json["meta"] == null ? null : MetaData.fromJson(json["meta"]),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "meta": meta?.toJson(),
      };
}

class MetaData {
  final int? page;
  final int? pageSize;
  final int? total;
  final int? totalPages;

  MetaData({
    this.page,
    this.pageSize,
    this.total,
    this.totalPages,
  });

  factory MetaData.fromJson(Map<String, dynamic> json) => MetaData(
        page: json["page"],
        pageSize: json["pageSize"],
        total: json["total"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "pageSize": pageSize,
        "total": total,
        "totalPages": totalPages,
      };
}

class DepartmentData {
  final int? departmentId;
  final String? name;
  final String? uniqueId;
  final int? activeFlag;
  final int? isHeadOffice;
  final int? deleteFlag;
  final String? createtime;
  final String? updatetime;
  final String? mysqltime;

  DepartmentData({
    this.departmentId,
    this.name,
    this.uniqueId,
    this.activeFlag,
    this.isHeadOffice,
    this.deleteFlag,
    this.createtime,
    this.updatetime,
    this.mysqltime,
  });

  factory DepartmentData.fromJson(Map<String, dynamic> json) => DepartmentData(
        departmentId: json["department_id"],
        name: json["name"],
        uniqueId: json["unique_id"],
        activeFlag: json["active_flag"] is bool
            ? (json["active_flag"] == true ? 1 : 0)
            : json["active_flag"],
        isHeadOffice: json["is_head_office"] is bool
            ? (json["is_head_office"] == true ? 1 : 0)
            : json["is_head_office"],
        deleteFlag: json["delete_flag"],
        createtime: json["createtime"],
        updatetime: json["updatetime"],
        mysqltime: json["mysqltime"],
      );

  Map<String, dynamic> toJson() => {
        "department_id": departmentId,
        "name": name,
        "unique_id": uniqueId,
        "active_flag": activeFlag,
        "is_head_office": isHeadOffice,
        "delete_flag": deleteFlag,
        "createtime": createtime,
        "updatetime": updatetime,
        "mysqltime": mysqltime,
      };
}
