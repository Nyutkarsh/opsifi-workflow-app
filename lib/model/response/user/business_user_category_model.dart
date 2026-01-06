import 'dart:convert';

BusinessUserCategoryModel businessUserCategoryModelFromJson(String str) =>
    BusinessUserCategoryModel.fromJson(json.decode(str));

String businessUserCategoryModelToJson(BusinessUserCategoryModel data) =>
    json.encode(data.toJson());

class BusinessUserCategoryModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  BusinessUserCategoryModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory BusinessUserCategoryModel.fromJson(Map<String, dynamic> json) =>
      BusinessUserCategoryModel(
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
  List<BusinessUserCategory>? data;
  Meta? meta;

  Data({
    this.data,
    this.meta,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        data: json["data"] == null
            ? []
            : List<BusinessUserCategory>.from(
                json["data"]!.map((x) => BusinessUserCategory.fromJson(x))),
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "meta": meta?.toJson(),
      };
}

class BusinessUserCategory {
  String? id;
  String? typeName;
  bool? isActive;
  bool? isHeadoffice;

  BusinessUserCategory({
    this.id,
    this.typeName,
    this.isActive,
    this.isHeadoffice,
  });

  factory BusinessUserCategory.fromJson(Map<String, dynamic> json) =>
      BusinessUserCategory(
        id: json["id"],
        typeName: json["type_name"],
        isActive: json["is_active"],
        isHeadoffice: json["is_headoffice"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type_name": typeName,
        "is_active": isActive,
        "is_headoffice": isHeadoffice,
      };
}

class Meta {
  int? page;
  int? pageSize;
  int? total;
  int? totalPages;

  Meta({
    this.page,
    this.pageSize,
    this.total,
    this.totalPages,
  });

  factory Meta.fromJson(Map<String, dynamic> json) => Meta(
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
