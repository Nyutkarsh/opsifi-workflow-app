class SignupRequestModel {
  String? businessName;
  String? businessAddress;
  String? businessType;
  String? businessSubType;
  String? businessCountry;
  String? username;
  String? password;
  String? userEmail;
  String? userMobile;
  String? userType;

  SignupRequestModel({
    this.businessName,
    this.businessAddress,
    this.businessType,
    this.businessSubType,
    this.businessCountry,
    this.username,
    this.password,
    this.userEmail,
    this.userMobile,
    this.userType,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['businessName'] = businessName;
    data['businessAddress'] = businessAddress;
    data['businessType'] = businessType;
    data['businessSubType'] = businessSubType;
    data['businessCountry'] = businessCountry;
    data['username'] = username;
    data['password'] = password;
    data['userEmail'] = userEmail;
    data['userMobile'] = userMobile;
    data['userType'] = userType;
    return data;
  }

  factory SignupRequestModel.fromJson(Map<String, dynamic> json) {
    return SignupRequestModel(
      businessName: json['businessName'],
      businessAddress: json['businessAddress'],
      businessType: json['businessType'],
      businessSubType: json['businessSubType'],
      businessCountry: json['businessCountry'],
      username: json['username'],
      password: json['password'],
      userEmail: json['userEmail'],
      userMobile: json['userMobile'],
      userType: json['userType'],
    );
  }
}
