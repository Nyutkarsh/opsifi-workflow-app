class UserListResponseModel {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  final UserListData? data;

  UserListResponseModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
  });

  factory UserListResponseModel.fromJson(Map<String, dynamic> json) =>
      UserListResponseModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : UserListData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "responseCode": responseCode,
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class UserListData {
  final List<UserItem>? data;

  UserListData({this.data});

  factory UserListData.fromJson(Map<String, dynamic> json) => UserListData(
        data: json["data"] == null
            ? []
            : List<UserItem>.from(
                json["data"]!.map((x) => UserItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class UserItem {
  final String? image;
  final String? userId;
  final String? email;
  final String? username;
  final String? name;
  final String? mobile;
  final String? userType;
  final String? address;
  final String? role;
  bool? isSelected;

  UserItem({
    this.image,
    this.userId,
    this.email,
    this.username,
    this.name,
    this.mobile,
    this.userType,
    this.address,
    this.role,
    this.isSelected = false,
  });

  factory UserItem.fromJson(Map<String, dynamic> json) => UserItem(
        image: json["image"],
        userId: json["user_id"]?.toString(),
        email: json["email"],
        username: json["username"],
        name: json["name"],
        mobile: json["mobile"]?.toString(),
        userType: json["user_type"]?.toString(),
        address: json["address"],
        role: json["role"],
        isSelected: false,
      );

  Map<String, dynamic> toJson() => {
        "image": image,
        "user_id": userId,
        "email": email,
        "username": username,
        "name": name,
        "mobile": mobile,
        "user_type": userType,
        "address": address,
        "role": role,
      };
}
