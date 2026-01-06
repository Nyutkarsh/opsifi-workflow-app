import 'dart:convert';

ProductDB productDBFromJson(String str) => ProductDB.fromJson(json.decode(str));

String productDBToJson(ProductDB data) => json.encode(data.toJson());

class ProductDB {
  String productId;
  String eventId;
  String userId;
  String productName;
  int salePrice;
  int count;
  int mrp;
  String date;

  ProductDB({
    required this.productId,
    required this.eventId,
    required this.userId,
    required this.productName,
    required this.salePrice,
    required this.count,
    required this.mrp,
    required this.date,
  });

  factory ProductDB.fromJson(Map<String, dynamic> json) => ProductDB(
        productId: json["product_id"],
        eventId: json["event_id"],
        userId: json["user_id"],
        productName: json["product_name"],
        salePrice: json["sale_price"],
        count: json["count"],
        mrp: json["mrp"],
        date: json["date"],
      );

  Map<String, dynamic> toJson() => {
        "product_id": productId,
        "event_id": eventId,
        "user_id": userId,
        "product_name": productName,
        "sale_price": salePrice,
        "count": count,
        "mrp": mrp,
        "date": date,
      };
}
