import 'dart:convert';

BroadcastListModelResponse broadcastListModelResponseFromJson(String str) =>
    BroadcastListModelResponse.fromJson(json.decode(str));

String broadcastListModelResponseToJson(BroadcastListModelResponse data) =>
    json.encode(data.toJson());

class BroadcastListModelResponse {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  Data? data;
  final dynamic err;

  BroadcastListModelResponse({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory BroadcastListModelResponse.fromJson(Map<String, dynamic> json) =>
      BroadcastListModelResponse(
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
  List<Brodcasts>? brodcasts;
  int? unreadCount;
  Pagination? pagination;

  Data({this.brodcasts, this.unreadCount, this.pagination});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['brodcasts'] != null) {
      brodcasts = <Brodcasts>[];
      json['brodcasts'].forEach((v) {
        brodcasts!.add(Brodcasts.fromJson(v));
      });
    }
    unreadCount = json['unreadCount'];
    pagination = json['pagination'] != null
        ? Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (brodcasts != null) {
      data['brodcasts'] = brodcasts!.map((v) => v.toJson()).toList();
    }
    data['unreadCount'] = unreadCount;
    if (pagination != null) {
      data['pagination'] = pagination!.toJson();
    }
    return data;
  }
}

class Brodcasts {
  List<Image>? image;
  String? uuid;
  String? title;
  String? message;
  List<UserId>? userId;
  String? selectedOption;
  String? brodcastType;
  String? scheduleDateTime;
  String? tags;
  int? createdBy;
  String? status;
  String? createdAt;
  String? updatedAt;
  List<Notification>? notification;

  Brodcasts(
      {this.image,
      this.uuid,
      this.title,
      this.message,
      this.userId,
      this.selectedOption,
      this.brodcastType,
      this.scheduleDateTime,
      this.tags,
      this.createdBy,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.notification});

  Brodcasts.fromJson(Map<String, dynamic> json) {
    if (json['image'] != null && json['image'] is List) {
      image = <Image>[];
      json['image'].forEach((v) {
        image!.add(new Image.fromJson(v));
      });
    }
    uuid = json['uuid'];
    title = json['title'];
    message = json['message'];
    if (json['user_id'] != null && json['user_id'] is List) {
      userId = <UserId>[];
      json['user_id'].forEach((v) {
        userId!.add(new UserId.fromJson(v));
      });
    }
    selectedOption = json['selected_option'];
    brodcastType = json['brodcast_type'];
    scheduleDateTime = json['schedule_date_time'];
    tags = json['tags'];
    createdBy = json['created_by'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    // Handle both 'notification' and 'notifications' field names
    var notificationData = json['notification'] ?? json['notifications'];
    if (notificationData != null && notificationData is List) {
      notification = <Notification>[];
      notificationData.forEach((v) {
        notification!.add(new Notification.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.image != null) {
      data['image'] = this.image!.map((v) => v.toJson()).toList();
    }
    data['uuid'] = this.uuid;
    data['title'] = this.title;
    data['message'] = this.message;
    if (this.userId != null) {
      data['user_id'] = this.userId!.map((v) => v.toJson()).toList();
    }
    data['selected_option'] = this.selectedOption;
    data['brodcast_type'] = this.brodcastType;
    data['schedule_date_time'] = this.scheduleDateTime;
    data['tags'] = this.tags;
    data['created_by'] = this.createdBy;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.notification != null) {
      data['notification'] = this.notification!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Image {
  String? image;

  Image({this.image});

  Image.fromJson(Map<String, dynamic> json) {
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['image'] = this.image;
    return data;
  }
}

class UserId {
  int? userId;

  UserId({this.userId});

  UserId.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'] is String
        ? int.tryParse(json['user_id'])
        : json['user_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user_id'] = this.userId;
    return data;
  }
}

class Notification {
  int? id;
  int? userId;
  String? message;
  String? userType;
  bool? isRead;
  String? brodcastId;
  int? storeId;
  int? createdBy;
  String? createdAt;
  String? updatedAt;

  Notification(
      {this.id,
      this.userId,
      this.message,
      this.userType,
      this.isRead,
      this.brodcastId,
      this.storeId,
      this.createdBy,
      this.createdAt,
      this.updatedAt});

  Notification.fromJson(Map<String, dynamic> json) {
    id = json['id'] is String ? int.tryParse(json['id']) : json['id'];
    userId = json['user_id'] is String
        ? int.tryParse(json['user_id'])
        : json['user_id'];
    message = json['message'];
    userType = json['user_type'];
    isRead = json['is_read'] == null
        ? null
        : (json['is_read'] is bool ? json['is_read'] : json['is_read'] == 1);
    brodcastId = json['brodcast_id'];
    storeId = json['store_id'] is String
        ? int.tryParse(json['store_id'])
        : json['store_id'];
    createdBy = json['created_by'] is String
        ? int.tryParse(json['created_by'])
        : json['created_by'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['message'] = this.message;
    data['user_type'] = this.userType;
    data['is_read'] = this.isRead;
    data['brodcast_id'] = this.brodcastId;
    data['store_id'] = this.storeId;
    data['created_by'] = this.createdBy;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Pagination {
  int? total;
  String? page;
  int? pageSize;
  int? totalPages;

  Pagination({this.total, this.page, this.pageSize, this.totalPages});

  Pagination.fromJson(Map<String, dynamic> json) {
    total = json['total'];
    page = json['page'];
    pageSize = json['pageSize'];
    totalPages = json['totalPages'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total'] = this.total;
    data['page'] = this.page;
    data['pageSize'] = this.pageSize;
    data['totalPages'] = this.totalPages;
    return data;
  }
}
