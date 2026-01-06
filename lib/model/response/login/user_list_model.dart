import 'dart:convert';

UserListModel userListModelFromJson(String str) => UserListModel.fromJson(json.decode(str));

String userListModelToJson(UserListModel data) => json.encode(data.toJson());

class UserListModel {
    int? status;
    int? responseCode;
    bool? success;
    String? message;
    Data? data;
    dynamic err;

    UserListModel({
        this.status,
        this.responseCode,
        this.success,
        this.message,
        this.data,
        this.err,
    });

    factory UserListModel.fromJson(Map<String, dynamic> json) => UserListModel(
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
    List<Ist>? supervisorList;
    List<Ist>? workerLIst;

    Data({
        this.supervisorList,
        this.workerLIst,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        supervisorList: json["supervisorList"] == null ? [] : List<Ist>.from(json["supervisorList"]!.map((x) => Ist.fromJson(x))),
        workerLIst: json["workerLIst"] == null ? [] : List<Ist>.from(json["workerLIst"]!.map((x) => Ist.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "supervisorList": supervisorList == null ? [] : List<dynamic>.from(supervisorList!.map((x) => x.toJson())),
        "workerLIst": workerLIst == null ? [] : List<dynamic>.from(workerLIst!.map((x) => x.toJson())),
    };
}

class Ist {
    int? userId;
    String? name;
    String? userName;
    bool? assigned;

    Ist({
        this.userId,
        this.name,
        this.userName,
        this.assigned
    });

    factory Ist.fromJson(Map<String, dynamic> json) => Ist(
        userId: json["user_id"],
        name: json["name"],
        userName: json["username"],
        assigned:false
    );

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "name": name,
        "userName": userName,
        "assigned":assigned
    };
}
