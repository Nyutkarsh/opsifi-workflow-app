import 'dart:convert';

List<LogsDB> logsDBFromJson(String str) => List<LogsDB>.from(json.decode(str).map((x) => LogsDB.fromJson(x)));

String logsDBToJson(List<LogsDB> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class LogsDB {
  String? uuid;
  String? productName;
  String? productBarcodeId;
  num? mrp;
  num? salePrice;
  int? currentCount;
  int? count;
  String? storeId;
  String? eventId;
  String? user_id;
  String? username;
  String? dateTime;
  String? round;
  int? flag;

  LogsDB({
    this.uuid,
    this.productName,
    this.productBarcodeId,
    this.mrp,
    this.salePrice,
    this.currentCount,
    this.count,
    this.storeId,
    this.user_id,
    this.username,
    this.eventId,
    this.dateTime,
    this.flag,
    this.round,
  });

  factory LogsDB.fromJson(Map<String, dynamic> json) => LogsDB(
      uuid: json["uuid"],
      productName: json["product_name"],
      productBarcodeId: json["product_barcode_id"],
      mrp: json["mrp"],
      salePrice: json["sale_price"],
      currentCount: json["current_count"],
      count: json["count"],
      storeId: json["store_id"],
      eventId: json["event_id"],
      dateTime: json["date_time"],
      user_id: json["user_id"],
      username: json["username"],
      round: json["round"]??"",
      flag: json["flag"]);

  Map<String, dynamic> toJson() => {
        "uuid": uuid,
        "product_name": productName,
        "product_barcode_id": productBarcodeId,
        "mrp": mrp,
        "sale_price": salePrice,
        "current_count": currentCount,
        "count": count,
        "store_id": storeId,
        "event_id": eventId,
        "date_time": dateTime,
        "username":username,
      "user_id":user_id,
        "round": round,
        "flag": flag,
      };
}
