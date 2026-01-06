import 'dart:convert';

EventListModel eventListModelFromJson(String str) => EventListModel.fromJson(json.decode(str));

String eventListModelToJson(EventListModel data) => json.encode(data.toJson());

class EventListModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  List<Datum>? data;
  dynamic err;

  EventListModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory EventListModel.fromJson(Map<String, dynamic> json) => EventListModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        err: json["err"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "responseCode": responseCode,
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "err": err,
      };
}

class Datum {
  List<EventFile>? eventFile;
  int? id;
  String? eventName;
  String? eventDescription;
  DateTime? eventStartDate;
  DateTime? eventEndDate;
  Authority? authority;
  String? event_status;

  Datum({
    this.eventFile,
    this.id,
    this.eventName,
    this.eventDescription,
    this.eventStartDate,
    this.eventEndDate,
    this.authority,
    this.event_status
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        eventFile: json["event_file"] == null ? [] : List<EventFile>.from(json["event_file"]!.map((x) => EventFile.fromJson(x))),
        id: json["id"],
        eventName: json["event_name"],
        event_status:json["event_status"],
        eventDescription: json["event_description"],
        eventStartDate: json["event_start_date"] == null ? null : DateTime.parse(json["event_start_date"]),
        eventEndDate: json["event_end_date"] == null ? null : DateTime.parse(json["event_end_date"]),
        authority: json["authority"] == null ? null : Authority.fromJson(json["authority"]),
      );

  Map<String, dynamic> toJson() => {
        "event_file": eventFile == null ? [] : List<dynamic>.from(eventFile!.map((x) => x.toJson())),
        "id": id,
        "event_name": eventName,
        "event_status":event_status,
        "event_description": eventDescription,
        "event_start_date": eventStartDate?.toIso8601String(),
        "event_end_date": eventEndDate?.toIso8601String(),
        "authority": authority?.toJson(),
      };
}

class Authority {
  int? userId;
  String? eventAuthority;

  Authority({
    this.userId,
    this.eventAuthority,
  });

  factory Authority.fromJson(Map<String, dynamic> json) => Authority(
        userId: json["user_id"],
        eventAuthority: json["event_authority"],
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "event_authority": eventAuthority,
      };
}

class EventFile {
  String? eventFile;

  EventFile({
    this.eventFile,
  });

  factory EventFile.fromJson(Map<String, dynamic> json) => EventFile(
        eventFile: json["event_file"],
      );

  Map<String, dynamic> toJson() => {
        "event_file": eventFile,
      };
}
