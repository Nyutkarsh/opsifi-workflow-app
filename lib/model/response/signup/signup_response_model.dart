class SignupResponseModel {
  bool? success;
  String? message;
  SignupData? data;

  SignupResponseModel({
    this.success,
    this.message,
    this.data,
  });

  SignupResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? SignupData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class SignupData {
  String? userId;
  String? username;
  String? businessName;
  String? businessId;

  SignupData({
    this.userId,
    this.username,
    this.businessName,
    this.businessId,
  });

  SignupData.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    username = json['username'];
    businessName = json['businessName'];
    businessId = json['businessId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    data['username'] = username;
    data['businessName'] = businessName;
    data['businessId'] = businessId;
    return data;
  }
}
