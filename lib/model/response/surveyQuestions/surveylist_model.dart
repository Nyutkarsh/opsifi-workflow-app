import 'dart:convert';

SurveyListModel surveyListModelFromJson(String str) =>
    SurveyListModel.fromJson(json.decode(str));

String surveyListModelToJson(SurveyListModel data) =>
    json.encode(data.toJson());

class SurveyListModel {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  List<Survey>? data;
  final dynamic err;

  SurveyListModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory SurveyListModel.fromJson(Map<String, dynamic> json) =>
      SurveyListModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json['data']["survey"] == null
            ? []
            : List<Survey>.from(
                json['data']["survey"]!.map((x) => Survey.fromJson(x))),
        err: json["err"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "responseCode": responseCode,
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "err": err,
      };
}

class Survey {
  String? id;
  int? store_id;
  DateTime? created_at;
  String? title;
  String? description;
  bool? userSubmited;
  int? createdBy;
  Survey(
      {this.id, this.created_at, this.title, this.createdBy, this.description});

  Survey.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    store_id = json['store_id'];
    description = json["description"] ??
        "This is a default description of this form, please add instruction or description at the time of form creation.";
    created_at =
        json["created_at"] == null ? null : DateTime.parse(json["created_at"]);
    title = json['title'];
    userSubmited = json['isSubmited'];
    createdBy = json['created_by'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['store_id'] = store_id;
    data['created_at'] = created_at;
    data['title'] = title;
    data["description"] = description;
    data['userSubmited'] = userSubmited;
    data['created_by'] = createdBy;

    return data;
  }
}
