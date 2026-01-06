import 'dart:convert';

LogsModel logsModelFromJson(String str) => LogsModel.fromJson(json.decode(str));

String logsModelToJson(LogsModel data) => json.encode(data.toJson());

class LogsModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  List<LogsItem>? data;
  dynamic err;

  LogsModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory LogsModel.fromJson(Map<String, dynamic> json) => LogsModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"]["data"] == null ? [] : List<LogsItem>.from(json["data"]["data"]!.map((x) => LogsItem.fromJson(x))),
        err: json["err"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "responseCode": responseCode,
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "err": err,
      };
}


class Userm {
  int? user_id;
  String? username;

  Userm({
    this.user_id,
    this.username,
  });

  factory Userm.fromJson(Map<String, dynamic> json) => Userm(
    user_id: json["user_id"],
    username: json["username"],
  );

  Map<String, dynamic> toJson() => {
    "user_id": user_id,
    "username": username,
  };
}

class LogsItem {
  String? uuid;
  String? productName;
  String? productBarcodeId;
  String? mrp;
  String? salePrice;
  String? round;
  int? currentCount;
  int? count;
  int? storeId;
  int? eventId;
  DateTime? dateTime;
  Userm? user;

  LogsItem({
    this.uuid,
    this.productName,
    this.productBarcodeId,
    this.mrp,
    this.salePrice,
    this.round,
    this.currentCount,
    this.count,
    this.storeId,
    this.eventId,
    this.user,
    this.dateTime,
  });

  factory LogsItem.fromJson(Map<String, dynamic> json) => LogsItem(
    uuid: json["uuid"],
    productName: json["product_name"],
    productBarcodeId: json["product_barcode_id"],
    mrp: json["mrp"],
    salePrice: json["sale_price"],
    round: json["round"],
    currentCount: json["current_count"],
    count: json["count"],
    storeId: json["store_id"],
    eventId: json["event_id"],
    user: Userm.fromJson(json["user"]),
    dateTime: json["date_time"] == null ? null : DateTime.parse(json["date_time"]),
  );

  Map<String, dynamic> toJson() => {
    "uuid": uuid,
    "product_name": productName,
    "product_barcode_id": productBarcodeId,
    "mrp": mrp,
    "sale_price": salePrice,
    "round": round,
    "current_count": currentCount,
    "count": count,
    "store_id": storeId,
    "event_id": eventId,
    "user":user,
    "date_time": dateTime?.toIso8601String(),
  };
}
