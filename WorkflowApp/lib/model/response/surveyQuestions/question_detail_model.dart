import 'dart:convert';

QuestionDetailModelModel questionDetailModelFromJson(String str) =>
    QuestionDetailModelModel.fromJson(json.decode(str));

String questionDetailModelToJson(QuestionDetailModelModel data) =>
    json.encode(data.toJson());

class QuestionDetailModelModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  QuestionDetailModelModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory QuestionDetailModelModel.fromJson(Map<String, dynamic> json) =>
      QuestionDetailModelModel(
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
  final String? id;
  final int? survey_id;
  final int? store_id;
  final String? title;
  final String? description;
  bool? userSubmited;
  final List<Questions>? questions;
  DateTime? createdAt;
  final int? createdBy;

  Data(
      {this.id,
      this.survey_id,
      this.store_id,
      this.title,
      this.questions,
      this.createdAt,
      this.createdBy,
      this.description,
      this.userSubmited});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
    survey_id: json["survey_id"],
        store_id: json["store_id"],
        title: json["title"],
        description: json["description"] ??
            "This is a default description of this form, please add instruction or description at the time of form creation.",
        questions: json["questions"] == null
            ? []
            : List<Questions>.from(
                json["questions"]!.map((x) => Questions.fromJson(x))),
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        userSubmited: json['isSubmited'],
        createdBy: json["created_by"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "survey_id": survey_id,
        "store_id": store_id,
        "title": title,
        "description": description,
        "userSubmited": userSubmited,
        "questions": questions == null
            ? []
            : List<dynamic>.from(questions!.map((x) => x.toJson())),
        "created_at": createdAt?.toIso8601String(),
        "created_by": createdBy,
      };
}

class Questions {
  final int? id;
  final String? question_title;
  final String? quetion_type;
  String? answers;
  String? questionImage;
  bool? isRequired;
  final List<String?> values;
  final List<String?> questionValueImage;

  Questions(
      {this.id,
      this.question_title,
      this.quetion_type,
      this.answers,
      this.questionImage,
      required this.values,
      required this.questionValueImage,
      this.isRequired});

  factory Questions.fromJson(Map<String, dynamic> json) => Questions(
        id: json["id"],
        question_title: json["questionTitle"],
        quetion_type: json["questionType"],
        answers: json["answer"],
        values: json["values"]==null?[]:List<String?>.from(
            json["values"]!.map((x) =>x)),
        questionValueImage: json["questionValueImage"]==null?[]:List<String?>.from(
            json["questionValueImage"]!.map((x) =>x)),
        questionImage: json["questionImage"],
        isRequired: json["isRequired"] == 0 ? false : true,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "questionTitle": question_title,
        "questionType": quetion_type,
        "answer": answers,
        "values": values,
        "questionValueImage": questionValueImage,
        "questionImage": questionImage,
        "isRequired": isRequired,
      };
}
