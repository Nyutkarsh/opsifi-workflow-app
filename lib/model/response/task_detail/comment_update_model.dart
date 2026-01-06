import 'dart:convert';

CommentUpdateModel commentUpdateModelFromJson(String str) => CommentUpdateModel.fromJson(json.decode(str));

String commentUpdateModelToJson(CommentUpdateModel data) => json.encode(data.toJson());

class CommentUpdateModel {
  final String? uuid;
  final String? commentTitle;
  final String? date;
  final String? commentId;
  final String? commnet;

  CommentUpdateModel({
    this.uuid,
    this.commentTitle,
    this.date,
    this.commentId,
    this.commnet,
  });

  factory CommentUpdateModel.fromJson(Map<String, dynamic> json) => CommentUpdateModel(
        uuid: json["uuid"],
        commentTitle: json["comment_title"],
        date: json["date"],
        commentId: json["comment_id"],
        commnet: json["commnet"],
      );

  Map<String, dynamic> toJson() => {
        "uuid": uuid,
        "comment_title": commentTitle,
        "date": date,
        "comment_id": commentId,
        "commnet": commnet,
      };
}
