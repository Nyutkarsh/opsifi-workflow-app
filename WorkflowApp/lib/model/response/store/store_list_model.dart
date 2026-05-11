class StoreListModel {
  final bool? success;
  final String? msg;
  final List<StoreItem>? data;

  StoreListModel({
    this.success,
    this.msg,
    this.data,
  });

  factory StoreListModel.fromJson(Map<String, dynamic> json) => StoreListModel(
        success: json["success"],
        msg: json["msg"],
        data: json["data"] == null || json["data"]["data"] == null
            ? []
            : List<StoreItem>.from(
                json["data"]["data"]!.map((x) => StoreItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "msg": msg,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class StoreItem {
  final int? id;
  final String? storeId;
  final int? zoneId;
  final String? storeName;
  final String? address;
  final String? latitude;
  final String? longitude;
  final String? landmark;
  bool? isSelected;

  StoreItem({
    this.id,
    this.storeId,
    this.zoneId,
    this.storeName,
    this.address,
    this.latitude,
    this.longitude,
    this.landmark,
    this.isSelected = false,
  });

  factory StoreItem.fromJson(Map<String, dynamic> json) => StoreItem(
        id: json["id"],
        storeId: json["store_id"]?.toString(),
        zoneId: json["zone_id"],
        storeName: json["store_name"],
        address: json["address"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        landmark: json["landmark"],
        isSelected: false,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "store_id": storeId,
        "zone_id": zoneId,
        "store_name": storeName,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
        "landmark": landmark,
      };
}
