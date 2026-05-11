class GroupListModel {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  final GroupListData? data;

  GroupListModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
  });

  factory GroupListModel.fromJson(Map<String, dynamic> json) => GroupListModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data:
            json["data"] == null ? null : GroupListData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "responseCode": responseCode,
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class GroupListData {
  final List<GroupItem>? groups;
  final Pagination? pagination;

  GroupListData({
    this.groups,
    this.pagination,
  });

  factory GroupListData.fromJson(Map<String, dynamic> json) => GroupListData(
        groups: json["groups"] == null
            ? []
            : List<GroupItem>.from(
                json["groups"]!.map((x) => GroupItem.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "groups": groups == null
            ? []
            : List<dynamic>.from(groups!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class GroupItem {
  final int? id;
  final String? groupName;
  final String? description;
  final List<int>? storeIds;
  final List<GroupStore>? stores;
  bool? isSelected;

  GroupItem({
    this.id,
    this.groupName,
    this.description,
    this.storeIds,
    this.stores,
    this.isSelected = false,
  });

  factory GroupItem.fromJson(Map<String, dynamic> json) => GroupItem(
        id: json["group_id"] ?? json["id"],
        groupName: json["name"] ?? json["group_name"],
        description: json["description"],
        storeIds: json["store_ids"] == null
            ? []
            : List<int>.from(json["store_ids"]!.map((x) => x)),
        stores: json["stores"] == null
            ? []
            : List<GroupStore>.from(
                json["stores"]!.map((x) => GroupStore.fromJson(x))),
        isSelected: false,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "group_name": groupName,
        "description": description,
        "store_ids":
            storeIds == null ? [] : List<dynamic>.from(storeIds!.map((x) => x)),
        "stores": stores == null
            ? []
            : List<dynamic>.from(stores!.map((x) => x.toJson())),
      };
}

class GroupStore {
  final int? id;
  final String? storeId;
  final String? storeName;
  final String? address;

  GroupStore({
    this.id,
    this.storeId,
    this.storeName,
    this.address,
  });

  factory GroupStore.fromJson(Map<String, dynamic> json) => GroupStore(
        id: json["id"],
        storeId: json["store_id"]?.toString(),
        storeName: json["store_name"],
        address: json["address"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "store_id": storeId,
        "store_name": storeName,
        "address": address,
      };
}

class Pagination {
  final int? total;
  final String? page;
  final int? pageSize;
  final int? totalPages;

  Pagination({
    this.total,
    this.page,
    this.pageSize,
    this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"]?.toString(),
        pageSize: json["pageSize"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "pageSize": pageSize,
        "totalPages": totalPages,
      };
}
